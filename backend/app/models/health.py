import uuid
from datetime import date, datetime

from sqlalchemy import JSON, Boolean, Date, DateTime, ForeignKey, Integer, Numeric, String, Text, func
from sqlalchemy.dialects.postgresql import JSONB
from sqlalchemy.orm import Mapped, mapped_column

HEALTH_METRICS = ("poids", "tension_systolique", "tension_diastolique", "temperature", "glycemie")

from app.core.database import Base

CLINICAL_CATEGORIES = (
    "respiratoire",
    "cardiovasculaire",
    "metabolique",
    "digestive",
    "infectieuse",
    "dermatologique",
    "chronique",
)
CLINICAL_CATEGORY_LABELS = {
    "respiratoire": "Respiratoire",
    "cardiovasculaire": "Cardiovasculaire",
    "metabolique": "Métabolique",
    "digestive": "Digestive",
    "infectieuse": "Infectieuse",
    "dermatologique": "Dermatologique",
    "chronique": "Chronique",
}
DISEASE_STATUSES = (
    "brouillon",
    "en_revision",
    "valide",
    "publie",
    "suspendu",
    "archive",
)
SOURCE_KINDS = ("institution", "guide", "article", "autre")
EMERGENCY_CONTACT_CATEGORIES = ("ambulance", "police", "gendarmerie", "pompier", "hopital", "autre")

JsonList = JSON().with_variant(JSONB(), "postgresql")


class HealthSource(Base):
    """Registre des sources : toute fiche publiée doit citer une source de ce registre."""

    __tablename__ = "health_sources"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    title: Mapped[str] = mapped_column(String(200))
    publisher: Mapped[str] = mapped_column(String(160))
    url: Mapped[str | None] = mapped_column(String(500))
    kind: Mapped[str] = mapped_column(String(40), default="autre")  # institution | guide | article | autre
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )


class HealthDisease(Base):
    __tablename__ = "health_diseases"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    slug: Mapped[str] = mapped_column(String(180), unique=True, index=True)
    title: Mapped[str] = mapped_column(String(160))
    category: Mapped[str] = mapped_column(String(40))  # dans CLINICAL_CATEGORIES
    summary: Mapped[str] = mapped_column(Text)
    symptoms: Mapped[list | None] = mapped_column(JsonList)
    warning_signs: Mapped[list | None] = mapped_column(JsonList)
    prevention: Mapped[list | None] = mapped_column(JsonList)
    nutrition: Mapped[str | None] = mapped_column(Text)
    source_ids: Mapped[list | None] = mapped_column(JsonList)
    status: Mapped[str] = mapped_column(String(20), default="brouillon", index=True)
    revision_note: Mapped[str | None] = mapped_column(Text)
    reviewed_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    reviewed_by: Mapped[uuid.UUID | None] = mapped_column(
        ForeignKey("users.id", ondelete="SET NULL")
    )
    next_revision_date: Mapped[date | None] = mapped_column(Date)
    published_at: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))
    created_by: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE")
    )
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )


class EmergencyContact(Base):
    __tablename__ = "health_emergency_contacts"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    name: Mapped[str] = mapped_column(String(120))
    phone: Mapped[str] = mapped_column(String(40))
    category: Mapped[str] = mapped_column(String(30), default="autre")
    region: Mapped[str | None] = mapped_column(String(80))
    description: Mapped[str | None] = mapped_column(Text)
    is_active: Mapped[bool] = mapped_column(Boolean, default=True)
    sort_order: Mapped[int] = mapped_column(Integer, default=0)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )


class PersonalHealthNote(Base):
    """Suivi santé personnel : cloisonné, jamais indexé dans le RAG ni loggé."""

    __tablename__ = "health_personal_notes"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    recorded_at: Mapped[date] = mapped_column(Date)
    title: Mapped[str | None] = mapped_column(String(160))
    body: Mapped[str] = mapped_column(Text)
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )


class PersonalMeasurement(Base):
    __tablename__ = "health_personal_measurements"

    id: Mapped[uuid.UUID] = mapped_column(primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(
        ForeignKey("users.id", ondelete="CASCADE"), index=True
    )
    measured_at: Mapped[date] = mapped_column(Date)
    metric: Mapped[str] = mapped_column(String(40))  # dans HEALTH_METRICS
    value: Mapped[float] = mapped_column(Numeric(10, 2))
    unit: Mapped[str] = mapped_column(String(20))
    created_at: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())
