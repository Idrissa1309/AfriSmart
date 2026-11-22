from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends
from sqlalchemy import or_, select

from app.core.deps import CurrentUser, SessionDep, require_any_role
from app.core.errors import conflict_error, forbidden_error, not_found_error, validation_error
from app.models.health import (
    EMERGENCY_CONTACT_CATEGORIES,
    EmergencyContact,
    HealthDisease,
    HealthSource,
)
from app.models.user import User
from app.core.editorial import (
    TransitionIn,
    apply_transition,
    check_transition,
    slugify,
    validate_source_ids,
)
from .schemas import (
    CategoriesOut,
    EmergencyContactIn,
    EmergencyContactOut,
    EmergencyContactUpdateIn,
    HealthDiseaseAdminOut,
    HealthDiseaseIn,
    HealthDiseasePublicOut,
    HealthDiseaseUpdateIn,
    HealthSourceIn,
    HealthSourceOut,
    validate_category,
    validate_source_kind,
)

ContentUser = Annotated[User, Depends(require_any_role("contributor", "expert", "admin"))]
AdminUser = Annotated[User, Depends(require_any_role("admin"))]

router = APIRouter(prefix="/health", tags=["health"])


def _parse_uuid(value: str, message: str) -> UUID:
    try:
        return UUID(value)
    except ValueError:
        raise not_found_error(message)


async def _get_disease(session, disease_id: str) -> HealthDisease:
    result = await session.execute(
        select(HealthDisease).where(HealthDisease.id == _parse_uuid(disease_id, "Fiche introuvable"))
    )
    disease = result.scalar_one_or_none()
    if disease is None:
        raise not_found_error("Fiche introuvable")
    return disease


async def _resolve_sources(session, source_ids: list[str]):
    if not source_ids:
        return []
    parsed = []
    for sid in source_ids:
        try:
            parsed.append(UUID(sid))
        except ValueError:
            continue
    result = await session.execute(
        select(HealthSource).where(HealthSource.id.in_(parsed))
    )
    by_id = {str(source.id): source for source in result.scalars()}
    return [by_id[sid] for sid in source_ids if sid in by_id]


async def _ensure_unique_slug(session, slug: str, exclude_id: UUID | None = None) -> None:
    stmt = select(HealthDisease).where(HealthDisease.slug == slug)
    if exclude_id is not None:
        stmt = stmt.where(HealthDisease.id != exclude_id)
    result = await session.execute(stmt)
    if result.scalar_one_or_none() is not None:
        raise conflict_error("Ce slug est déjà utilisé")


# --- Endpoints publics (utilisateurs authentifiés) ---


@router.get("/categories", response_model=CategoriesOut)
async def list_categories(_: CurrentUser) -> CategoriesOut:
    return CategoriesOut.build()


@router.get("/diseases", response_model=list[HealthDiseasePublicOut])
async def list_diseases(
    _: CurrentUser,
    session: SessionDep,
    category: str | None = None,
    q: str | None = None,
) -> list[HealthDiseasePublicOut]:
    stmt = select(HealthDisease).where(HealthDisease.status == "publie")
    if category:
        stmt = stmt.where(HealthDisease.category == category)
    if q:
        pattern = f"%{q}%"
        stmt = stmt.where(
            or_(HealthDisease.title.ilike(pattern), HealthDisease.summary.ilike(pattern))
        )
    stmt = stmt.order_by(HealthDisease.title)
    diseases = (await session.execute(stmt)).scalars().all()
    out: list[HealthDiseasePublicOut] = []
    for disease in diseases:
        sources = await _resolve_sources(session, disease.source_ids or [])
        out.append(HealthDiseasePublicOut.from_disease(disease, sources))
    return out


@router.get("/diseases/{slug}", response_model=HealthDiseasePublicOut)
async def get_disease(slug: str, _: CurrentUser, session: SessionDep) -> HealthDiseasePublicOut:
    result = await session.execute(
        select(HealthDisease).where(
            HealthDisease.slug == slug, HealthDisease.status == "publie"
        )
    )
    disease = result.scalar_one_or_none()
    if disease is None:
        raise not_found_error("Fiche introuvable")
    sources = await _resolve_sources(session, disease.source_ids or [])
    return HealthDiseasePublicOut.from_disease(disease, sources)


@router.get("/emergency-contacts", response_model=list[EmergencyContactOut])
async def list_emergency_contacts(_: CurrentUser, session: SessionDep) -> list[EmergencyContactOut]:
    result = await session.execute(
        select(EmergencyContact)
        .where(EmergencyContact.is_active.is_(True))
        .order_by(EmergencyContact.sort_order, EmergencyContact.name)
    )
    return [EmergencyContactOut.from_contact(c) for c in result.scalars()]


# --- Registre des sources (contributeurs+) ---


@router.get("/sources", response_model=list[HealthSourceOut])
async def list_sources(_: ContentUser, session: SessionDep) -> list[HealthSourceOut]:
    result = await session.execute(select(HealthSource).order_by(HealthSource.title))
    return [HealthSourceOut.from_source(s) for s in result.scalars()]


@router.post("/sources", response_model=HealthSourceOut, status_code=201)
async def create_source(data: HealthSourceIn, _: ContentUser, session: SessionDep) -> HealthSourceOut:
    validate_source_kind(data.kind)
    source = HealthSource(
        title=data.title.strip(),
        publisher=data.publisher.strip(),
        url=data.url,
        kind=data.kind,
    )
    session.add(source)
    await session.commit()
    await session.refresh(source)
    return HealthSourceOut.from_source(source)


# --- Administration éditoriale (contributeurs+) ---


@router.get("/admin/diseases", response_model=list[HealthDiseaseAdminOut])
async def list_all_diseases(
    _: ContentUser,
    session: SessionDep,
    status: str | None = None,
) -> list[HealthDiseaseAdminOut]:
    stmt = select(HealthDisease)
    if status:
        stmt = stmt.where(HealthDisease.status == status)
    stmt = stmt.order_by(HealthDisease.updated_at.desc())
    diseases = (await session.execute(stmt)).scalars().all()
    return [HealthDiseaseAdminOut.from_disease(d) for d in diseases]


@router.post("/admin/diseases", response_model=HealthDiseaseAdminOut, status_code=201)
async def create_disease(
    data: HealthDiseaseIn, user: ContentUser, session: SessionDep
) -> HealthDiseaseAdminOut:
    validate_category(data.category)
    await validate_source_ids(session, data.source_ids)
    await _ensure_unique_slug(session, slugify(data.title))
    disease = HealthDisease(
        slug=slugify(data.title),
        title=data.title.strip(),
        category=data.category,
        summary=data.summary,
        symptoms=data.symptoms,
        warning_signs=data.warning_signs,
        prevention=data.prevention,
        nutrition=data.nutrition,
        source_ids=data.source_ids,
        next_revision_date=data.next_revision_date,
        status="brouillon",
        created_by=user.id,
    )
    session.add(disease)
    await session.commit()
    await session.refresh(disease)
    return HealthDiseaseAdminOut.from_disease(disease)


@router.get("/admin/diseases/{disease_id}", response_model=HealthDiseaseAdminOut)
async def get_admin_disease(
    disease_id: str, _: ContentUser, session: SessionDep
) -> HealthDiseaseAdminOut:
    return HealthDiseaseAdminOut.from_disease(await _get_disease(session, disease_id))


@router.patch("/admin/diseases/{disease_id}", response_model=HealthDiseaseAdminOut)
async def update_disease(
    disease_id: str,
    data: HealthDiseaseUpdateIn,
    _: ContentUser,
    session: SessionDep,
) -> HealthDiseaseAdminOut:
    disease = await _get_disease(session, disease_id)
    if disease.status == "archive":
        raise validation_error("Une fiche archivée ne peut plus être modifiée")
    if data.category is not None:
        validate_category(data.category)
    if data.source_ids is not None:
        await validate_source_ids(session, data.source_ids)
    if data.slug is not None and data.slug != disease.slug:
        await _ensure_unique_slug(session, slugify(data.slug), exclude_id=disease.id)
        disease.slug = slugify(data.slug)
    if data.title is not None:
        disease.title = data.title.strip()
    if data.category is not None:
        disease.category = data.category
    if data.summary is not None:
        disease.summary = data.summary
    if data.symptoms is not None:
        disease.symptoms = data.symptoms
    if data.warning_signs is not None:
        disease.warning_signs = data.warning_signs
    if data.prevention is not None:
        disease.prevention = data.prevention
    if data.nutrition is not None:
        disease.nutrition = data.nutrition
    if data.source_ids is not None:
        disease.source_ids = data.source_ids
    if data.next_revision_date is not None:
        disease.next_revision_date = data.next_revision_date
    session.add(disease)
    await session.commit()
    await session.refresh(disease)
    return HealthDiseaseAdminOut.from_disease(disease)


@router.post("/admin/diseases/{disease_id}/transition", response_model=HealthDiseaseAdminOut)
async def transition_disease(
    disease_id: str,
    data: TransitionIn,
    user: ContentUser,
    session: SessionDep,
) -> HealthDiseaseAdminOut:
    disease = await _get_disease(session, disease_id)
    action_roles = {
        "submit": ("contributor", "expert", "admin"),
        "validate": ("expert", "admin"),
        "publish": ("admin",),
        "suspend": ("admin",),
        "archive": ("admin",),
    }
    roles = action_roles.get(data.action)
    if roles is None:
        raise validation_error("Action de workflow inconnue", "action")
    if not any(role in user.role_codes for role in roles):
        raise forbidden_error("Rôle insuffisant pour cette action")
    target = await check_transition(disease, data.action)
    apply_transition(disease, data.action, target, user)
    session.add(disease)
    await session.commit()
    await session.refresh(disease)
    return HealthDiseaseAdminOut.from_disease(disease)


# --- Contacts d'urgence (administration) ---


def _validate_contact_category(category: str) -> None:
    if category not in EMERGENCY_CONTACT_CATEGORIES:
        raise validation_error("Catégorie de contact inconnue", "category")


@router.post("/admin/emergency-contacts", response_model=EmergencyContactOut, status_code=201)
async def create_contact(
    data: EmergencyContactIn, _: AdminUser, session: SessionDep
) -> EmergencyContactOut:
    _validate_contact_category(data.category)
    contact = EmergencyContact(
        name=data.name.strip(),
        phone=data.phone.strip(),
        category=data.category,
        region=data.region,
        description=data.description,
        sort_order=data.sort_order,
    )
    session.add(contact)
    await session.commit()
    await session.refresh(contact)
    return EmergencyContactOut.from_contact(contact)


@router.patch("/admin/emergency-contacts/{contact_id}", response_model=EmergencyContactOut)
async def update_contact(
    contact_id: str,
    data: EmergencyContactUpdateIn,
    _: AdminUser,
    session: SessionDep,
) -> EmergencyContactOut:
    result = await session.execute(
        select(EmergencyContact).where(
            EmergencyContact.id == _parse_uuid(contact_id, "Contact introuvable")
        )
    )
    contact = result.scalar_one_or_none()
    if contact is None:
        raise not_found_error("Contact introuvable")
    if data.category is not None:
        _validate_contact_category(data.category)
        contact.category = data.category
    if data.name is not None:
        contact.name = data.name.strip()
    if data.phone is not None:
        contact.phone = data.phone.strip()
    if data.region is not None:
        contact.region = data.region
    if data.description is not None:
        contact.description = data.description
    if data.is_active is not None:
        contact.is_active = data.is_active
    if data.sort_order is not None:
        contact.sort_order = data.sort_order
    session.add(contact)
    await session.commit()
    await session.refresh(contact)
    return EmergencyContactOut.from_contact(contact)


@router.delete("/admin/emergency-contacts/{contact_id}", status_code=204)
async def delete_contact(contact_id: str, _: AdminUser, session: SessionDep) -> None:
    result = await session.execute(
        select(EmergencyContact).where(
            EmergencyContact.id == _parse_uuid(contact_id, "Contact introuvable")
        )
    )
    contact = result.scalar_one_or_none()
    if contact is None:
        raise not_found_error("Contact introuvable")
    await session.delete(contact)
    await session.commit()
