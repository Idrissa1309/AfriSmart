from typing import Annotated
from uuid import UUID

from fastapi import APIRouter, Depends, Request
from sqlalchemy import distinct, or_, select

from app.core.deps import CurrentUser, SessionDep, require_any_role
from app.core.editorial import (
    TransitionIn,
    apply_transition,
    check_transition,
    slugify,
    validate_source_ids,
)
from app.core.errors import conflict_error, forbidden_error, not_found_error, validation_error
from app.models.botanical import BotanicalPlant
from app.models.health import HealthSource
from app.models.user import User
from app.modules.notifications.service import notify_users_of_published_content
from app.core.audit import write_audit

from .schemas import (
    BotanicalPlantAdminOut,
    BotanicalPlantIn,
    BotanicalPlantPublicOut,
    BotanicalPlantUpdateIn,
    BotanyCategoriesOut,
    RegionsOut,
    validate_benefits,
    validate_plant_category,
    validate_preparations,
)

ContentUser = Annotated[User, Depends(require_any_role("contributor", "expert", "admin"))]
AdminUser = Annotated[User, Depends(require_any_role("admin"))]

router = APIRouter(prefix="/botany", tags=["botany"])


def _parse_uuid(value: str, message: str) -> UUID:
    try:
        return UUID(value)
    except ValueError:
        raise not_found_error(message)


async def _get_plant(session, plant_id: str) -> BotanicalPlant:
    result = await session.execute(
        select(BotanicalPlant).where(
            BotanicalPlant.id == _parse_uuid(plant_id, "Fiche plante introuvable")
        )
    )
    plant = result.scalar_one_or_none()
    if plant is None:
        raise not_found_error("Fiche plante introuvable")
    return plant


async def _resolve_sources(session, source_ids: list[str]) -> list[HealthSource]:
    if not source_ids:
        return []
    parsed = []
    for sid in source_ids:
        try:
            parsed.append(UUID(sid))
        except ValueError:
            continue
    result = await session.execute(select(HealthSource).where(HealthSource.id.in_(parsed)))
    by_id = {str(source.id): source for source in result.scalars()}
    return [by_id[sid] for sid in source_ids if sid in by_id]


async def _ensure_unique_slug(session, slug: str, exclude_id: UUID | None = None) -> None:
    stmt = select(BotanicalPlant).where(BotanicalPlant.slug == slug)
    if exclude_id is not None:
        stmt = stmt.where(BotanicalPlant.id != exclude_id)
    result = await session.execute(stmt)
    if result.scalar_one_or_none() is not None:
        raise conflict_error("Ce slug est déjà utilisé")


# --- Endpoints publics (utilisateurs authentifiés) ---


@router.get("/categories", response_model=BotanyCategoriesOut)
async def list_categories(_: CurrentUser) -> BotanyCategoriesOut:
    return BotanyCategoriesOut.build()


@router.get("/regions", response_model=RegionsOut)
async def list_regions(_: CurrentUser, session: SessionDep) -> RegionsOut:
    result = await session.execute(
        select(distinct(BotanicalPlant.region))
        .where(BotanicalPlant.status == "publie", BotanicalPlant.region.is_not(None))
        .order_by(BotanicalPlant.region)
    )
    return RegionsOut(regions=[row[0] for row in result.all()])


@router.get("/plants", response_model=list[BotanicalPlantPublicOut])
async def list_plants(
    _: CurrentUser,
    session: SessionDep,
    category: str | None = None,
    region: str | None = None,
    q: str | None = None,
) -> list[BotanicalPlantPublicOut]:
    stmt = select(BotanicalPlant).where(BotanicalPlant.status == "publie")
    if category:
        stmt = stmt.where(BotanicalPlant.category == category)
    if region:
        stmt = stmt.where(BotanicalPlant.region == region)
    if q:
        pattern = f"%{q}%"
        stmt = stmt.where(
            or_(
                BotanicalPlant.scientific_name.ilike(pattern),
                BotanicalPlant.common_name.ilike(pattern),
                BotanicalPlant.name_wolof.ilike(pattern),
                BotanicalPlant.name_pulaar.ilike(pattern),
                BotanicalPlant.description.ilike(pattern),
            )
        )
    stmt = stmt.order_by(BotanicalPlant.scientific_name)
    plants = (await session.execute(stmt)).scalars().all()
    out: list[BotanicalPlantPublicOut] = []
    for plant in plants:
        sources = await _resolve_sources(session, plant.source_ids or [])
        out.append(BotanicalPlantPublicOut.from_plant(plant, sources))
    return out


@router.get("/plants/{slug}", response_model=BotanicalPlantPublicOut)
async def get_plant(slug: str, _: CurrentUser, session: SessionDep) -> BotanicalPlantPublicOut:
    result = await session.execute(
        select(BotanicalPlant).where(
            BotanicalPlant.slug == slug, BotanicalPlant.status == "publie"
        )
    )
    plant = result.scalar_one_or_none()
    if plant is None:
        raise not_found_error("Fiche plante introuvable")
    sources = await _resolve_sources(session, plant.source_ids or [])
    return BotanicalPlantPublicOut.from_plant(plant, sources)


# --- Administration éditoriale (contributeurs+) ---


@router.get("/admin/plants", response_model=list[BotanicalPlantAdminOut])
async def list_all_plants(
    _: ContentUser,
    session: SessionDep,
    status: str | None = None,
) -> list[BotanicalPlantAdminOut]:
    stmt = select(BotanicalPlant)
    if status:
        stmt = stmt.where(BotanicalPlant.status == status)
    stmt = stmt.order_by(BotanicalPlant.updated_at.desc())
    plants = (await session.execute(stmt)).scalars().all()
    return [BotanicalPlantAdminOut.from_plant(p) for p in plants]


@router.post("/admin/plants", response_model=BotanicalPlantAdminOut, status_code=201)
async def create_plant(
    data: BotanicalPlantIn, user: ContentUser, session: SessionDep
) -> BotanicalPlantAdminOut:
    validate_plant_category(data.category)
    validate_benefits(data.benefits)
    await validate_source_ids(session, data.source_ids)
    await _ensure_unique_slug(session, slugify(data.scientific_name))
    plant = BotanicalPlant(
        slug=slugify(data.scientific_name),
        scientific_name=data.scientific_name.strip(),
        common_name=data.common_name,
        family=data.family,
        name_wolof=data.name_wolof,
        name_pulaar=data.name_pulaar,
        category=data.category,
        region=data.region,
        description=data.description,
        habitat=data.habitat,
        benefits=validate_benefits(data.benefits),
        traditional_usages=data.traditional_usages,
        precautions=data.precautions,
        safety_established=data.safety_established,
        preparations=validate_preparations(data.preparations),
        source_ids=data.source_ids,
        next_revision_date=data.next_revision_date,
        status="brouillon",
        created_by=user.id,
    )
    session.add(plant)
    await session.commit()
    await session.refresh(plant)
    return BotanicalPlantAdminOut.from_plant(plant)


@router.get("/admin/plants/{plant_id}", response_model=BotanicalPlantAdminOut)
async def get_admin_plant(
    plant_id: str, _: ContentUser, session: SessionDep
) -> BotanicalPlantAdminOut:
    return BotanicalPlantAdminOut.from_plant(await _get_plant(session, plant_id))


@router.patch("/admin/plants/{plant_id}", response_model=BotanicalPlantAdminOut)
async def update_plant(
    plant_id: str,
    data: BotanicalPlantUpdateIn,
    _: ContentUser,
    session: SessionDep,
) -> BotanicalPlantAdminOut:
    plant = await _get_plant(session, plant_id)
    if plant.status == "archive":
        raise validation_error("Une fiche archivée ne peut plus être modifiée")
    if data.category is not None:
        validate_plant_category(data.category)
    if data.benefits is not None:
        validate_benefits(data.benefits)
    if data.source_ids is not None:
        await validate_source_ids(session, data.source_ids)
    if data.slug is not None and data.slug != plant.slug:
        await _ensure_unique_slug(session, slugify(data.slug), exclude_id=plant.id)
        plant.slug = slugify(data.slug)
    if data.scientific_name is not None:
        plant.scientific_name = data.scientific_name.strip()
    if "common_name" in data.model_fields_set:
        plant.common_name = data.common_name
    if "family" in data.model_fields_set:
        plant.family = data.family
    if "name_wolof" in data.model_fields_set:
        plant.name_wolof = data.name_wolof
    if "name_pulaar" in data.model_fields_set:
        plant.name_pulaar = data.name_pulaar
    if data.category is not None:
        plant.category = data.category
    if "region" in data.model_fields_set:
        plant.region = data.region
    if data.description is not None:
        plant.description = data.description
    if "habitat" in data.model_fields_set:
        plant.habitat = data.habitat
    if data.benefits is not None:
        plant.benefits = validate_benefits(data.benefits)
    if data.traditional_usages is not None:
        plant.traditional_usages = data.traditional_usages
    if data.precautions is not None:
        plant.precautions = data.precautions
    if data.safety_established is not None:
        plant.safety_established = data.safety_established
    if data.preparations is not None:
        plant.preparations = validate_preparations(data.preparations)
    if data.source_ids is not None:
        plant.source_ids = data.source_ids
    if "next_revision_date" in data.model_fields_set:
        plant.next_revision_date = data.next_revision_date
    session.add(plant)
    await session.commit()
    await session.refresh(plant)
    return BotanicalPlantAdminOut.from_plant(plant)


@router.post("/admin/plants/{plant_id}/transition", response_model=BotanicalPlantAdminOut)
async def transition_plant(
    plant_id: str,
    data: TransitionIn,
    user: ContentUser,
    session: SessionDep,
    request: Request,
) -> BotanicalPlantAdminOut:
    plant = await _get_plant(session, plant_id)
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
    target = await check_transition(plant, data.action)
    # Recette botanique : précautions visibles avant toute préparation.
    if data.action == "publish" and (plant.preparations or []) and not (plant.precautions or []):
        raise validation_error(
            "Des précautions doivent être publiées avant toute préparation", "precautions"
        )
    apply_transition(plant, data.action, target, user)
    await write_audit(
        session,
        action=f"botany.plant.{data.action}",
        actor_user_id=user.id,
        entity_type="botanical_plant",
        entity_id=str(plant.id),
        request_id=getattr(request.state, "request_id", None),
        diff={"status": target},
    )
    if target == "publie":
        await notify_users_of_published_content(session, "botany")
    session.add(plant)
    await session.commit()
    await session.refresh(plant)
    return BotanicalPlantAdminOut.from_plant(plant)
