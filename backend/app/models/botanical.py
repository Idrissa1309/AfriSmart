import uuid
from datetime import date, datetime

from sqlalchemy import JSON, Boolean, Date, DateTime, ForeignKey, String, Text, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

from app.core.database import Base

# Les 4 niveaux de preuve obligatoires (cahier des charges, maquette botanique)
BENEFIT_LEVELS = ("alimentaire", "traditionnelle", "etudes_scientifiques", "preuve_clinique")
PLANT_CATEGORIES = ("alimentaire", "medicinale", "aromatique", "condimentaire", "ornementale", "autre")
PREPARATION_KINDS = ("boisson", "jus", "infusion", "sirop", "plat", "autre")

JsonList = JSON().with_variant(JSONB(), "postgresql")


class BotanicalPlant(Base):
    __tablename__ = "botanical_plants"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    slug: Mapped[str] = mapped_column(String(180), unique=True, index=True)
    scientific_name: Mapped[str] = mapped_column(String(160))
    common_name: Mapped[str | None] = mapped_column(String(120))
    family: Mapped[str | None] = mapped_column(String(80))
    name_wolof: Mapped[str | None] = mapped_column(String(120))
    name_pulaar: Mapped[str | None] = mapped_column(String(120))
    category: Mapped[str] = mapped_column(String(40))
    region: Mapped[str | None] = mapped_column(String(80))
    description: Mapped[str] = mapped_column(Text)
    habitat: Mapped[str | None] = mapped_column(Text)
    # Bénéfices avec niveau de preuve : [{"label": "...", "level": "..."}]
    benefits: Mapped[list | None] = mapped_column(JsonList)
    # Usages traditionnels : séparés des bénéfices évalués
    traditional_usages: Mapped[list | None] = mapped_column(JsonList)
    precautions: Mapped[list | None] = mapped_column(JsonList)
    safety_established: Mapped[bool] = mapped_column(Boolean, default=False)
    # Préparations alimentaires simples : [{"name", "kind", "ingredients", "steps"}]
    preparations: Mapped[list | None] = mapped_column(JsonList)
    source_ids: Mapped[list | None] = mapped_column(JsonList)
    status: Mapped[str] = mapped_column(String(20), default="brouillon", index=True)
    revision_note: Mapped[str | None] = mapped_column(Text)
    reviewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    reviewed_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    next_revision_date: Mapped[date | None] = mapped_column(Date)
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_by: Mapped[uuid.UUID] = mapped_column(ForeignKey("users.id", ondelete="CASCADE"))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )
