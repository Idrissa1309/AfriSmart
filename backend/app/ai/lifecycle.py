"""Cycle de vie du corpus RAG : amorçage idempotent au démarrage.

Sur une base neuve (aucun chunk indexé), le corpus agricole intégré est
indexé automatiquement ; le contenu santé/botanique publié est repris à
chaque réindexation (endpoint admin `POST /ai/admin/reindex`). Une base
déjà amorcée n'est jamais réindexée au démarrage (un seul COUNT en SQL).
"""

from __future__ import annotations

import logging

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import engine
from app.models.ai import RagChunk
from .retrieval import reindex_rag

logger = logging.getLogger(__name__)


async def _chunk_count(session: AsyncSession) -> int:
    return int(
        await session.scalar(select(func.count()).select_from(RagChunk)) or 0
    )


async def ensure_rag_corpus() -> int | None:
    """Amorce le corpus si la table rag_chunks est vide.

    Retourne le nombre de chunks indexés si une indexation a eu lieu, sinon None.
    """
    async with AsyncSession(engine) as session:
        if await _chunk_count(session) > 0:
            return None
        result = await reindex_rag(session)
        logger.info("Amorçage du corpus RAG : %s chunks indexés", result["chunks"])
        return result["chunks"]
