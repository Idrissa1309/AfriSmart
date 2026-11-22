import re
import unicodedata
import uuid
from datetime import date, datetime, timezone

from pydantic import BaseModel, Field
from sqlalchemy import select

from app.core.errors import validation_error
from app.models.health import (
    CLINICAL_CATEGORY_LABELS,
    CLINICAL_CATEGORIES,
    EmergencyContact,
    HealthDisease,
    HealthSource,
    SOURCE_KINDS,
)

CONTENT_ROLES = ("contributor", "expert", "admin")


class HealthSourceIn(BaseModel):
    title: str = Field(min_length=3, max_length=200)
    publisher: str = Field(min_length=2, max_length=160)
    url: str | None = Field(default=None, max_length=500)
    kind: str = "autre"


class HealthSourceOut(BaseModel):
    id: str
    title: str
    publisher: str
    url: str | None
    kind: str

    @classmethod
    def from_source(cls, source: HealthSource) -> "HealthSourceOut":
        return cls(
            id=str(source.id),
            title=source.title,
            publisher=source.publisher,
            url=source.url,
            kind=source.kind,
        )


class HealthDiseaseIn(BaseModel):
    title: str = Field(min_length=3, max_length=160)
    category: str
    summary: str = Field(min_length=10)
    symptoms: list[str] = Field(default_factory=list)
    warning_signs: list[str] = Field(default_factory=list)
    prevention: list[str] = Field(default_factory=list)
    nutrition: str | None = None
    source_ids: list[str] = Field(default_factory=list)
    next_revision_date: date | None = None


class HealthDiseaseUpdateIn(BaseModel):
    title: str | None = Field(default=None, min_length=3, max_length=160)
    slug: str | None = Field(default=None, max_length=180)
    category: str | None = None
    summary: str | None = Field(default=None, min_length=10)
    symptoms: list[str] | None = None
    warning_signs: list[str] | None = None
    prevention: list[str] | None = None
    nutrition: str | None = None
    source_ids: list[str] | None = None
    next_revision_date: date | None = None


class HealthDiseaseAdminOut(BaseModel):
    id: str
    slug: str
    title: str
    category: str
    summary: str
    symptoms: list[str]
    warning_signs: list[str]
    prevention: list[str]
    nutrition: str | None
    source_ids: list[str]
    status: str
    revision_note: str | None
    reviewed_at: datetime | None
    next_revision_date: date | None
    published_at: datetime | None
    created_at: datetime
    updated_at: datetime

    @classmethod
    def from_disease(cls, disease: HealthDisease) -> "HealthDiseaseAdminOut":
        return cls(
            id=str(disease.id),
            slug=disease.slug,
            title=disease.title,
            category=disease.category,
            summary=disease.summary,
            symptoms=disease.symptoms or [],
            warning_signs=disease.warning_signs or [],
            prevention=disease.prevention or [],
            nutrition=disease.nutrition,
            source_ids=disease.source_ids or [],
            status=disease.status,
            revision_note=disease.revision_note,
            reviewed_at=disease.reviewed_at,
            next_revision_date=disease.next_revision_date,
            published_at=disease.published_at,
            created_at=disease.created_at,
            updated_at=disease.updated_at,
        )


class HealthDiseasePublicOut(BaseModel):
    slug: str
    title: str
    category: str
    summary: str
    symptoms: list[str]
    warning_signs: list[str]
    prevention: list[str]
    nutrition: str | None
    sources: list[HealthSourceOut]
    reviewed_at: datetime | None
    next_revision_date: date | None
    published_at: datetime | None

    @classmethod
    def from_disease(
        cls, disease: HealthDisease, sources: list[HealthSource]
    ) -> "HealthDiseasePublicOut":
        return cls(
            slug=disease.slug,
            title=disease.title,
            category=disease.category,
            summary=disease.summary,
            symptoms=disease.symptoms or [],
            warning_signs=disease.warning_signs or [],
            prevention=disease.prevention or [],
            nutrition=disease.nutrition,
            sources=[HealthSourceOut.from_source(s) for s in sources],
            reviewed_at=disease.reviewed_at,
            next_revision_date=disease.next_revision_date,
            published_at=disease.published_at,
        )


class TransitionIn(BaseModel):
    action: str


class EmergencyContactIn(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    phone: str = Field(min_length=3, max_length=40)
    category: str = "autre"
    region: str | None = Field(default=None, max_length=80)
    description: str | None = None
    sort_order: int = 0


class EmergencyContactUpdateIn(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=120)
    phone: str | None = Field(default=None, min_length=3, max_length=40)
    category: str | None = None
    region: str | None = None
    description: str | None = None
    is_active: bool | None = None
    sort_order: int | None = None


class EmergencyContactOut(BaseModel):
    id: str
    name: str
    phone: str
    category: str
    region: str | None
    description: str | None
    sort_order: int

    @classmethod
    def from_contact(cls, contact: EmergencyContact) -> "EmergencyContactOut":
        return cls(
            id=str(contact.id),
            name=contact.name,
            phone=contact.phone,
            category=contact.category,
            region=contact.region,
            description=contact.description,
            sort_order=contact.sort_order,
        )


class CategoriesOut(BaseModel):
    categories: list[dict[str, str]]

    @classmethod
    def build(cls) -> "CategoriesOut":
        return cls(
            categories=[
                {"code": code, "label": CLINICAL_CATEGORY_LABELS[code]}
                for code in CLINICAL_CATEGORIES
            ]
        )


def validate_category(category: str) -> None:
    if category not in CLINICAL_CATEGORIES:
        raise validation_error("Catégorie clinique inconnue", "category")


def validate_source_kind(kind: str) -> None:
    if kind not in SOURCE_KINDS:
        raise validation_error("Type de source inconnu", "kind")


def slugify(text: str) -> str:
    normalized = unicodedata.normalize("NFD", text.lower())
    without_accents = "".join(c for c in normalized if not unicodedata.combining(c))
    slug = re.sub(r"[^a-z0-9]+", "-", without_accents).strip("-")
    return slug or "fiche"


async def validate_source_ids(session, source_ids: list[str]) -> None:
    unique = {sid for sid in source_ids}
    parsed: list[uuid.UUID] = []
    for sid in unique:
        try:
            parsed.append(uuid.UUID(sid))
        except ValueError:
            raise validation_error(f"Identifiant de source invalide : {sid}")
    if not parsed:
        return
    result = await session.execute(
        select(HealthSource).where(HealthSource.id.in_(parsed))
    )
    found = {str(row.id) for row in result.scalars()}
    missing = unique - found
    if missing:
        raise validation_error("Source inconnue du registre", "source_ids")


def _now() -> datetime:
    return datetime.now(timezone.utc)


async def check_transition(disease: HealthDisease, action: str) -> str:
    """Vérifie la transition demandée (hors rôles) et renvoie le statut cible."""
    allowed_from: dict[str, set[str]] = {
        "submit": {"brouillon"},
        "validate": {"en_revision"},
        "publish": {"valide", "suspendu"},
        "suspend": {"publie"},
        "archive": {"brouillon", "en_revision", "valide", "publie", "suspendu"},
    }
    if action not in allowed_from:
        raise validation_error("Action de workflow inconnue", "action")
    if disease.status not in allowed_from[action]:
        raise validation_error(
            f"Transition « {action} » impossible depuis le statut « {disease.status} »"
        )
    if action == "publish":
        if not (disease.source_ids or []):
            raise validation_error(
                "Aucune fiche ne peut être publiée sans source", "source_ids"
            )
        if disease.reviewed_at is None:
            raise validation_error(
                "Aucune fiche ne peut être publiée sans révision validée", "reviewed_at"
            )
        if disease.next_revision_date is None:
            raise validation_error(
                "Une date de prochaine révision est requise avant publication",
                "next_revision_date",
            )
    target = {
        "submit": "en_revision",
        "validate": "valide",
        "publish": "publie",
        "suspend": "suspendu",
        "archive": "archive",
    }
    return target[action]


def apply_transition(disease: HealthDisease, action: str, target: str, user) -> None:
    disease.status = target
    if action == "validate":
        disease.reviewed_at = _now()
        disease.reviewed_by = user.id
    if action == "publish":
        disease.published_at = _now()
