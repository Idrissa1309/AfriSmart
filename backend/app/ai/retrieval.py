from __future__ import annotations

import uuid
import unicodedata
from datetime import datetime, timezone

from sqlalchemy import delete, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ai import RagChunk
from app.models.botanical import BotanicalPlant
from app.models.health import HealthDisease

from .corpus import AGRI_CORPUS

STOP_WORDS = {
    "le", "la", "les", "un", "une", "des", "de", "du", "et", "ou", "a", "au", "aux",
    "en", "pour", "avec", "sur", "dans", "que", "qui", "quoi", "comment", "quel",
    "quelle", "quels", "quelles", "est", "sont", "ce", "cette", "mon", "ma", "mes",
    "je", "tu", "il", "elle", "nous", "vous", "ils", "elles", "par", "plus", "ne",
    "pas", "son", "sa", "ses", "leur", "leurs", "y", "se",
}


def _normalize(text: str) -> str:
    lowered = unicodedata.normalize("NFD", text.lower())
    return "".join(c for c in lowered if not unicodedata.combining(c))


def tokenize(text: str) -> set[str]:
    words = _normalize(text).split()
    return {w.strip(".,;:!?()«»'\"-") for w in words if len(w) > 2 and w not in STOP_WORDS}


def _score(chunk: RagChunk, query_tokens: set[str]) -> int:
    chunk_tokens = tokenize(f"{chunk.title} {chunk.section} {chunk.content}")
    return len(chunk_tokens & query_tokens)


async def reindex_rag(session: AsyncSession) -> dict:
    """Réindexe le corpus : contenus publiés (santé, botanique) + corpus agricole.

    Le cloisonnement est structurel : chaque chunk porte son domaine, et toutes
    les recherches filtrent par domaine en SQL.
    """
    await session.execute(delete(RagChunk))

    count = 0

    diseases = (
        await session.execute(select(HealthDisease).where(HealthDisease.status == "publie"))
    ).scalars().all()
    for disease in diseases:
        published_at = disease.published_at or datetime(2026, 1, 1, tzinfo=timezone.utc)
        sections = [
            ("Résumé", disease.summary),
            ("Symptômes", ". ".join(disease.symptoms or [])),
            ("Prévention", ". ".join(disease.prevention or [])),
            ("Signes d'alerte", ". ".join(disease.warning_signs or [])),
        ]
        for section, content in sections:
            if not content:
                continue
            session.add(
                RagChunk(
                    domain="health",
                    title=disease.title,
                    section=section,
                    content=content,
                    source_title="Fiche santé validée",
                    source_publisher="Sources du registre AfriSmart",
                    published_at=published_at,
                )
            )
            count += 1

    plants = (
        await session.execute(select(BotanicalPlant).where(BotanicalPlant.status == "publie"))
    ).scalars().all()
    for plant in plants:
        published_at = plant.published_at or datetime(2026, 1, 1, tzinfo=timezone.utc)
        sections = [
            ("Description", plant.description),
            ("Bénéfices", ". ".join(b.get("label", "") for b in (plant.benefits or []) if isinstance(b, dict))),
            ("Usages traditionnels", ". ".join(plant.traditional_usages or [])),
            ("Précautions", ". ".join(plant.precautions or [])),
            ("Préparations", ". ".join(p.get("name", "") for p in (plant.preparations or []) if isinstance(p, dict))),
        ]
        for section, content in sections:
            if not content:
                continue
            session.add(
                RagChunk(
                    domain="botanique",
                    title=plant.scientific_name,
                    section=section,
                    content=content,
                    source_title="Fiche botanique validée",
                    source_publisher="Sources du registre AfriSmart",
                    published_at=published_at,
                )
            )
            count += 1

    for doc in AGRI_CORPUS:
        session.add(
            RagChunk(
                domain="agriculture",
                title=doc["title"],
                section=doc["section"],
                content=doc["content"],
                source_title=doc["source_title"],
                source_publisher=doc["source_publisher"],
            )
        )
        count += 1

    await session.commit()
    return {"chunks": count}


async def search_chunks(
    session: AsyncSession, domain: str, query: str, limit: int = 5
) -> list[RagChunk]:
    """Recherche limitée au domaine : filtre SQL obligatoire (cloisonnement),
    puis scoring lexical en Python (hybride léger, sans embeddings au MVP)."""
    stmt = select(RagChunk).where(RagChunk.domain == domain)
    chunks = (await session.execute(stmt)).scalars().all()
    query_tokens = tokenize(query)
    if not query_tokens:
        return []
    scored = [(chunk, _score(chunk, query_tokens)) for chunk in chunks]
    scored = [(c, s) for c, s in scored if s > 0]
    scored.sort(key=lambda pair: pair[1], reverse=True)
    return [chunk for chunk, _ in scored[:limit]]
