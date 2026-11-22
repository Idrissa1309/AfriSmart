from datetime import date, datetime

from pydantic import BaseModel, Field

from app.core.errors import validation_error
from app.models.botanical import (
    BENEFIT_LEVELS,
    BotanicalPlant,
    PLANT_CATEGORIES,
)
from app.models.health import HealthSource


class BenefitIn(BaseModel):
    label: str = Field(min_length=2, max_length=200)
    level: str

    def validated(self) -> "BenefitIn":
        if self.level not in BENEFIT_LEVELS:
            raise validation_error("Niveau de preuve inconnu", "level")
        return self


class PreparationIn(BaseModel):
    name: str = Field(min_length=2, max_length=160)
    kind: str = "autre"
    ingredients: list[str] = Field(default_factory=list)
    steps: list[str] = Field(default_factory=list)


class BotanicalPlantIn(BaseModel):
    scientific_name: str = Field(min_length=3, max_length=160)
    common_name: str | None = Field(default=None, max_length=120)
    family: str | None = Field(default=None, max_length=80)
    name_wolof: str | None = Field(default=None, max_length=120)
    name_pulaar: str | None = Field(default=None, max_length=120)
    category: str
    region: str | None = Field(default=None, max_length=80)
    description: str = Field(min_length=10)
    habitat: str | None = None
    benefits: list[BenefitIn] = Field(default_factory=list)
    traditional_usages: list[str] = Field(default_factory=list)
    precautions: list[str] = Field(default_factory=list)
    safety_established: bool = False
    preparations: list[PreparationIn] = Field(default_factory=list)
    source_ids: list[str] = Field(default_factory=list)
    next_revision_date: date | None = None


class BotanicalPlantUpdateIn(BaseModel):
    slug: str | None = Field(default=None, max_length=180)
    scientific_name: str | None = Field(default=None, min_length=3, max_length=160)
    common_name: str | None = None
    family: str | None = None
    name_wolof: str | None = None
    name_pulaar: str | None = None
    category: str | None = None
    region: str | None = None
    description: str | None = Field(default=None, min_length=10)
    habitat: str | None = None
    benefits: list[BenefitIn] | None = None
    traditional_usages: list[str] | None = None
    precautions: list[str] | None = None
    safety_established: bool | None = None
    preparations: list[PreparationIn] | None = None
    source_ids: list[str] | None = None
    next_revision_date: date | None = None


class BotanicalPlantAdminOut(BaseModel):
    id: str
    slug: str
    scientific_name: str
    common_name: str | None
    family: str | None
    name_wolof: str | None
    name_pulaar: str | None
    category: str
    region: str | None
    description: str
    habitat: str | None
    benefits: list[dict]
    traditional_usages: list[str]
    precautions: list[str]
    safety_established: bool
    preparations: list[dict]
    source_ids: list[str]
    status: str
    reviewed_at: datetime | None
    next_revision_date: date | None
    published_at: datetime | None
    created_at: datetime
    updated_at: datetime

    @classmethod
    def from_plant(cls, plant: BotanicalPlant) -> "BotanicalPlantAdminOut":
        return cls(
            id=str(plant.id),
            slug=plant.slug,
            scientific_name=plant.scientific_name,
            common_name=plant.common_name,
            family=plant.family,
            name_wolof=plant.name_wolof,
            name_pulaar=plant.name_pulaar,
            category=plant.category,
            region=plant.region,
            description=plant.description,
            habitat=plant.habitat,
            benefits=plant.benefits or [],
            traditional_usages=plant.traditional_usages or [],
            precautions=plant.precautions or [],
            safety_established=plant.safety_established,
            preparations=plant.preparations or [],
            source_ids=plant.source_ids or [],
            status=plant.status,
            reviewed_at=plant.reviewed_at,
            next_revision_date=plant.next_revision_date,
            published_at=plant.published_at,
            created_at=plant.created_at,
            updated_at=plant.updated_at,
        )


class BotanicalPlantPublicOut(BaseModel):
    slug: str
    scientific_name: str
    common_name: str | None
    family: str | None
    name_wolof: str | None
    name_pulaar: str | None
    category: str
    region: str | None
    description: str
    habitat: str | None
    benefits: list[dict]
    traditional_usages: list[str]
    precautions: list[str]
    safety_established: bool
    preparations: list[dict]
    sources: list[dict]
    reviewed_at: datetime | None
    next_revision_date: date | None
    published_at: datetime | None

    @classmethod
    def from_plant(
        cls, plant: BotanicalPlant, sources: list[HealthSource]
    ) -> "BotanicalPlantPublicOut":
        return cls(
            slug=plant.slug,
            scientific_name=plant.scientific_name,
            common_name=plant.common_name,
            family=plant.family,
            name_wolof=plant.name_wolof,
            name_pulaar=plant.name_pulaar,
            category=plant.category,
            region=plant.region,
            description=plant.description,
            habitat=plant.habitat,
            benefits=plant.benefits or [],
            traditional_usages=plant.traditional_usages or [],
            precautions=plant.precautions or [],
            safety_established=plant.safety_established,
            preparations=plant.preparations or [],
            sources=[
                {
                    "id": str(source.id),
                    "title": source.title,
                    "publisher": source.publisher,
                    "url": source.url,
                    "kind": source.kind,
                }
                for source in sources
            ],
            reviewed_at=plant.reviewed_at,
            next_revision_date=plant.next_revision_date,
            published_at=plant.published_at,
        )


class BotanyCategoriesOut(BaseModel):
    categories: list[dict[str, str]]

    @classmethod
    def build(cls) -> "BotanyCategoriesOut":
        labels = {
            "alimentaire": "Alimentaire",
            "medicinale": "Médicinale",
            "aromatique": "Aromatique",
            "condimentaire": "Condimentaire",
            "ornementale": "Ornementale",
            "autre": "Autre",
        }
        return cls(
            categories=[
                {"code": code, "label": labels[code]} for code in PLANT_CATEGORIES
            ]
        )


class RegionsOut(BaseModel):
    regions: list[str]


def validate_plant_category(category: str) -> None:
    if category not in PLANT_CATEGORIES:
        raise validation_error("Catégorie botanique inconnue", "category")


def validate_benefits(benefits: list[BenefitIn]) -> list[dict]:
    return [
        {"label": benefit.label, "level": benefit.validated().level}
        for benefit in benefits
    ]


def validate_preparations(preparations: list[PreparationIn]) -> list[dict]:
    return [
        {
            "name": preparation.name,
            "kind": preparation.kind,
            "ingredients": preparation.ingredients,
            "steps": preparation.steps,
        }
        for preparation in preparations
    ]

