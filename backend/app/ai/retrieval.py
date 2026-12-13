from __future__ import annotations

import uuid
import unicodedata
from datetime import datetime, timezone

from sqlalchemy import delete, select
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.ai import RagChunk
from app.models.botanical import BotanicalPlant
from app.models.health import HealthDisease, HealthSource

from .corpus import AGRI_CORPUS

STOP_WORDS = {
    "le", "la", "les", "un", "une", "des", "de", "du", "et", "ou", "a", "au", "aux",
    "en", "pour", "avec", "sur", "dans", "que", "qui", "quoi", "comment", "quel",
    "quelle", "quels", "quelles", "est", "sont", "ce", "cette", "mon", "ma", "mes",
    "je", "tu", "il", "elle", "nous", "vous", "ils", "elles", "par", "plus", "ne",
    "pas", "son", "sa", "ses", "leur", "leurs", "y", "se",
}

VECTOR_SEARCH_MIN_CHUNKS = 5_000


def vector_search_recommended(chunk_count: int) -> bool:
    """Indique si le seuil technique proposé pour basculer vers pgvector est atteint.

    Seuil provisoire : 5 000 chunks pour un domaine. Il reste à mesurer la
    latence/qualité en recette PostgreSQL avant tout choix définitif.
    """
    return chunk_count >= VECTOR_SEARCH_MIN_CHUNKS


async def _try_reindex_lock(session: AsyncSession, acquire_lock: bool) -> bool:
    if not acquire_lock:
        return True
    bind = session.get_bind()
    if getattr(bind.dialect, "name", "") != "postgresql":
        return True
    key = "afrismart-rag-reindex"
    acquired = await session.scalar(
        text("SELECT pg_try_advisory_xact_lock(hashtext(:key))"),
        {"key": key},
    )
    return bool(acquired)


async def _resolve_sources(session: AsyncSession, source_ids: list | None) -> list[HealthSource]:
    ids = [uuid.UUID(str(source_id)) for source_id in (source_ids or [])]
    if not ids:
        return []
    result = await session.execute(select(HealthSource).where(HealthSource.id.in_(ids)))
    sources_by_id = {str(source.id): source for source in result.scalars().all()}
    return [sources_by_id[str(source_id)] for source_id in ids if str(source_id) in sources_by_id]


def _normalize(text: str) -> str:
    lowered = unicodedata.normalize("NFD", text.lower())
    return "".join(c for c in lowered if not unicodedata.combining(c))


def tokenize(text: str) -> set[str]:
    words = _normalize(text).split()
    return {w.strip(".,;:!?()«»'\"-") for w in words if len(w) > 2 and w not in STOP_WORDS}


def _score(chunk: RagChunk, query_tokens: set[str]) -> int:
    chunk_tokens = tokenize(f"{chunk.title} {chunk.section} {chunk.content}")
    return len(chunk_tokens & query_tokens)


async def reindex_rag(session: AsyncSession, acquire_lock: bool = True) -> dict:
    """Réindexe le corpus : contenus publiés (santé, botanique) + corpus agricole.

    Le cloisonnement est structurel : chaque chunk porte son domaine, et toutes
    les recherches filtrent par domaine en SQL.
    """
    if not await _try_reindex_lock(session, acquire_lock):
        return {"chunks": 0, "skipped": "lock_unavailable"}

    await session.execute(delete(RagChunk))

    count = 0

    diseases = (
        await session.execute(select(HealthDisease).where(HealthDisease.status == "publie"))
    ).scalars().all()
    for disease in diseases:
        published_at = disease.published_at or datetime(2026, 1, 1, tzinfo=timezone.utc)
        sources = await _resolve_sources(session, disease.source_ids)
        source_ids = [str(source.id) for source in sources]
        source = sources[0] if sources else None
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
                    source_title=source.title if source else "Fiche santé validée",
                    source_publisher=source.publisher if source else "Sources du registre AfriSmart",
                    source_url=source.url if source else None,
                    source_ids=source_ids or None,
                    document_id=disease.id,
                    published_at=published_at,
                )
            )
            count += 1

    plants = (
        await session.execute(select(BotanicalPlant).where(BotanicalPlant.status == "publie"))
    ).scalars().all()
    for plant in plants:
        published_at = plant.published_at or datetime(2026, 1, 1, tzinfo=timezone.utc)
        sources = await _resolve_sources(session, plant.source_ids)
        source_ids = [str(source.id) for source in sources]
        source = sources[0] if sources else None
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
                    source_title=source.title if source else "Fiche botanique validée",
                    source_publisher=source.publisher if source else "Sources du registre AfriSmart",
                    source_url=source.url if source else None,
                    source_ids=source_ids or None,
                    document_id=plant.id,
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
