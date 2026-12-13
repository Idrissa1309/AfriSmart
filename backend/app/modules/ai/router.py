import json
import uuid
from datetime import datetime, timezone
from typing import Annotated

from fastapi import APIRouter, Depends
from fastapi.responses import StreamingResponse
from pydantic import BaseModel, Field
from sqlalchemy import func, select

from app.ai.orchestrator import DOMAIN_LABELS, DOMAIN_SCOPES, run_chat
from app.ai.retrieval import reindex_rag
from app.core.config import settings
from app.core.deps import CurrentUser, SessionDep, require_any_role
from app.core.errors import not_found_error, rate_limited_error, validation_error
from app.core.rate_limit import allow
from app.models.ai import AI_DOMAINS, AiRequestLog, Conversation, Message
from app.models.user import User

AdminUser = Annotated[User, Depends(require_any_role("admin"))]
router = APIRouter(prefix="/ai", tags=["ai"])


class ChatIn(BaseModel):
    content: str = Field(min_length=1, max_length=2000)
    domain: str | None = None
    conversation_id: uuid.UUID | None = None


class ChatMessageOut(BaseModel):
    id: str
    role: str
    content: str
    citations: list[dict]
    created_at: str

    @classmethod
    def from_message(cls, message: Message) -> "ChatMessageOut":
        return cls(
            id=str(message.id),
            role=message.role,
            content=message.content,
            citations=message.citations or [],
            created_at=message.created_at.isoformat(),
        )


class ConversationOut(BaseModel):
    id: str
    domain: str
    title: str
    created_at: str
    updated_at: str

    @classmethod
    def from_conversation(cls, conversation: Conversation) -> "ConversationOut":
        return cls(
            id=str(conversation.id),
            domain=conversation.domain,
            title=conversation.title,
            created_at=conversation.created_at.isoformat(),
            updated_at=conversation.updated_at.isoformat(),
        )


class AiLogOut(BaseModel):
    id: str
    domain: str
    provider: str
    model: str
    prompt_tokens: int
    completion_tokens: int
    cost_amount: float
    cost_currency: str
    latency_ms: int
    outcome: str
    flags: list[str]
    created_at: str

    @classmethod
    def from_log(cls, log: AiRequestLog) -> "AiLogOut":
        return cls(
            id=str(log.id),
            domain=log.domain,
            provider=log.provider,
            model=log.model,
            prompt_tokens=log.prompt_tokens,
            completion_tokens=log.completion_tokens,
            cost_amount=float(log.cost_amount),
            cost_currency=log.cost_currency,
            latency_ms=log.latency_ms,
            outcome=log.outcome,
            flags=log.flags or [],
            created_at=log.created_at.isoformat(),
        )


class AiBudgetStatusOut(BaseModel):
    currency: str
    period_start: str
    user_daily_budget: float
    global_daily_budget: float
    global_cost_today: float
    global_remaining: float | None


async def _daily_cost(session: SessionDep, user_id: uuid.UUID | None = None) -> float:
    period_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    stmt = select(func.coalesce(func.sum(AiRequestLog.cost_amount), 0)).where(
        AiRequestLog.created_at >= period_start
    )
    if user_id is not None:
        stmt = stmt.where(AiRequestLog.user_id == user_id)
    result = await session.execute(stmt)
    return round(float(result.scalar_one() or 0), 4)


def _sse(event: str, data: dict) -> str:
    return f"event: {event}\ndata: {json.dumps(data, ensure_ascii=False)}\n\n"


async def _get_own_conversation(session, user_id: uuid.UUID, conversation_id: str) -> Conversation:
    result = await session.execute(
        select(Conversation).where(
            Conversation.id == _parse_uuid(conversation_id, "Conversation introuvable"),
            Conversation.user_id == user_id,
            Conversation.deleted_at.is_(None),
        )
    )
    conversation = result.scalar_one_or_none()
    if conversation is None:
        raise not_found_error("Conversation introuvable")
    return conversation


def _parse_uuid(value: str, message: str) -> uuid.UUID:
    try:
        return uuid.UUID(value)
    except ValueError:
        raise not_found_error(message)


@router.get("/domains")
async def list_domains(_: CurrentUser) -> list[dict]:
    return [
        {"code": code, "label": DOMAIN_LABELS[code], "scope": DOMAIN_SCOPES[code]}
        for code in AI_DOMAINS
    ]


@router.post("/chat")
async def chat(data: ChatIn, user: CurrentUser, session: SessionDep) -> StreamingResponse:
    if data.domain is not None and data.domain not in AI_DOMAINS:
        raise validation_error("Domaine IA inconnu", "domain")
    if not await allow(
        f"ai:{user.id}",
        settings.ai_rate_limit_attempts,
        settings.ai_rate_limit_window_seconds,
    ):
        raise rate_limited_error("Quota de requêtes IA dépassé, réessayez plus tard")

    if settings.ai_user_daily_budget > 0:
        user_cost = await _daily_cost(session, user.id)
        if user_cost >= settings.ai_user_daily_budget:
            raise rate_limited_error("Budget IA quotidien dépassé pour ce compte")
    if settings.ai_global_daily_budget > 0:
        global_cost = await _daily_cost(session)
        if global_cost >= settings.ai_global_daily_budget:
            raise rate_limited_error("Budget IA global quotidien dépassé")

    # Le pipeline complet (RAG, garde-fous, provider, journalisation) est exécuté
    # avant le streaming ; les événements rejouent ensuite le résultat en SSE.
    # conversation_id permet de poursuivre une conversation existante : la
    # propriété et la suppression douce sont vérifiées avant l'appel.
    conversation = None
    if data.conversation_id is not None:
        conversation = await _get_own_conversation(session, user.id, str(data.conversation_id))
    outcome, conversation = await run_chat(session, user.id, data.content, data.domain, conversation)

    async def event_stream():
        yield _sse(
            "meta",
            {
                "conversation_id": str(conversation.id),
                "domain": outcome.domain,
                "outcome": outcome.outcome,
            },
        )
        if outcome.outcome == "escalated":
            yield _sse("safety", {"kind": "health_emergency"})
        if outcome.outcome == "abstained":
            yield _sse("abstain", {"reason": "references_insuffisantes"})
        for citation in outcome.citations:
            yield _sse("citation", citation)
        step = 160
        for index in range(0, len(outcome.answer), step):
            yield _sse("token", {"text": outcome.answer[index : index + step]})
        yield _sse(
            "done",
            {
                "conversation_id": str(conversation.id),
                "message_id": outcome.message_id,
                "log_id": outcome.log_id,
                "outcome": outcome.outcome,
                "domain": outcome.domain,
            },
        )

    return StreamingResponse(
        event_stream(),
        media_type="text/event-stream",
        headers={"Cache-Control": "no-cache", "X-Accel-Buffering": "no"},
    )


@router.get("/conversations", response_model=list[ConversationOut])
async def list_conversations(user: CurrentUser, session: SessionDep) -> list[ConversationOut]:
    result = await session.execute(
        select(Conversation)
        .where(Conversation.user_id == user.id, Conversation.deleted_at.is_(None))
        .order_by(Conversation.updated_at.desc())
    )
    return [ConversationOut.from_conversation(c) for c in result.scalars()]


@router.get("/conversations/{conversation_id}")
async def get_conversation(
    conversation_id: str, user: CurrentUser, session: SessionDep
) -> dict:
    conversation = await _get_own_conversation(session, user.id, conversation_id)
    result = await session.execute(
        select(Message)
        .where(Message.conversation_id == conversation.id)
        .order_by(Message.created_at)
    )
    return {
        "conversation": ConversationOut.from_conversation(conversation),
        "messages": [ChatMessageOut.from_message(m) for m in result.scalars()],
    }


@router.delete("/conversations/{conversation_id}", status_code=204)
async def delete_conversation(
    conversation_id: str, user: CurrentUser, session: SessionDep
) -> None:
    conversation = await _get_own_conversation(session, user.id, conversation_id)
    conversation.deleted_at = datetime.now(timezone.utc)
    session.add(conversation)
    await session.commit()


@router.get("/admin/logs", response_model=list[AiLogOut])
async def list_logs(
    _: AdminUser,
    session: SessionDep,
    limit: int = 100,
) -> list[AiLogOut]:
    result = await session.execute(
        select(AiRequestLog).order_by(AiRequestLog.created_at.desc()).limit(limit)
    )
    return [AiLogOut.from_log(log) for log in result.scalars()]


@router.get("/admin/budget", response_model=AiBudgetStatusOut)
async def budget_status(_: AdminUser, session: SessionDep) -> AiBudgetStatusOut:
    period_start = datetime.now(timezone.utc).replace(hour=0, minute=0, second=0, microsecond=0)
    global_cost = await _daily_cost(session)
    remaining = (
        max(0.0, round(settings.ai_global_daily_budget - global_cost, 4))
        if settings.ai_global_daily_budget > 0
        else None
    )
    return AiBudgetStatusOut(
        currency="XOF",
        period_start=period_start.isoformat(),
        user_daily_budget=settings.ai_user_daily_budget,
        global_daily_budget=settings.ai_global_daily_budget,
        global_cost_today=global_cost,
        global_remaining=remaining,
    )


@router.post("/admin/reindex", status_code=200)
async def admin_reindex(_: AdminUser, session: SessionDep) -> dict:
    return await reindex_rag(session)
