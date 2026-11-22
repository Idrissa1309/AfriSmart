"""Workflow éditorial partagé entre les modules de contenu (Santé, Botanique).

Statuts : brouillon → en_revision → valide → publie → suspendu → archive.
Publication conditionnée à : sources citées, révision validée, date de
prochaine révision. Les règles spécifiques par module s'ajoutent dans les
routeurs respectifs.
"""

import re
import unicodedata
import uuid
from datetime import datetime, timezone

from pydantic import BaseModel
from sqlalchemy import select

from app.core.errors import validation_error
from app.models.health import HealthSource

CONTENT_ROLES = ("contributor", "expert", "admin")


class TransitionIn(BaseModel):
    action: str


def slugify(text: str) -> str:
    normalized = unicodedata.normalize("NFD", text.lower())
    without_accents = "".join(c for c in normalized if not unicodedata.combining(c))
    slug = re.sub(r"[^a-z0-9]+", "-", without_accents).strip("-")
    return slug or "fiche"


def now_utc() -> datetime:
    return datetime.now(timezone.utc)


async def validate_source_ids(session, source_ids: list[str]) -> None:
    """Vérifie que chaque identifiant figure dans le registre des sources."""
    unique = {sid for sid in source_ids}
    parsed: list[uuid.UUID] = []
    for sid in unique:
        try:
            parsed.append(uuid.UUID(sid))
        except ValueError:
            raise validation_error(f"Identifiant de source invalide : {sid}")
    if not parsed:
        return
    result = await session.execute(select(HealthSource).where(HealthSource.id.in_(parsed)))
    found = {str(row.id) for row in result.scalars()}
    missing = unique - found
    if missing:
        raise validation_error("Source inconnue du registre", "source_ids")


_TRANSITIONS: dict[str, tuple[set[str], str]] = {
    "submit": ({"brouillon"}, "en_revision"),
    "validate": ({"en_revision"}, "valide"),
    "publish": ({"valide", "suspendu"}, "publie"),
    "suspend": ({"publie"}, "suspendu"),
    "archive": ({"brouillon", "en_revision", "valide", "publie", "suspendu"}, "archive"),
}


async def check_transition(item, action: str) -> str:
    """Vérifie la transition demandée (hors rôles) et renvoie le statut cible."""
    if action not in _TRANSITIONS:
        raise validation_error("Action de workflow inconnue", "action")
    allowed_from, target = _TRANSITIONS[action]
    if item.status not in allowed_from:
        raise validation_error(
            f"Transition « {action} » impossible depuis le statut « {item.status} »"
        )
    if action == "publish":
        if not (item.source_ids or []):
            raise validation_error("Aucune fiche ne peut être publiée sans source", "source_ids")
        if item.reviewed_at is None:
            raise validation_error(
                "Aucune fiche ne peut être publiée sans révision validée", "reviewed_at"
            )
        if item.next_revision_date is None:
            raise validation_error(
                "Une date de prochaine révision est requise avant publication",
                "next_revision_date",
            )
    return target


def apply_transition(item, action: str, target: str, user) -> None:
    item.status = target
    if action == "validate":
        item.reviewed_at = now_utc()
        item.reviewed_by = user.id
    if action == "publish":
        item.published_at = now_utc()
