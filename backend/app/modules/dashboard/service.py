from datetime import date, datetime, time, timezone

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.agriculture import Farm
from app.models.ai import Conversation
from app.models.botanical import BotanicalPlant
from app.models.health import PersonalHealthNote, PersonalMeasurement
from app.models.user import User, UserPreference

ACTIVITY_LIMIT = 50


def _as_utc(value: datetime | date) -> datetime:
    if isinstance(value, datetime):
        return value if value.tzinfo is not None else value.replace(tzinfo=timezone.utc)
    return datetime.combine(value, time.min, tzinfo=timezone.utc)


async def _count(session: AsyncSession, statement) -> int:
    return int(await session.scalar(statement) or 0)


async def get_dashboard_summary(session: AsyncSession, user: User) -> dict:
    now = datetime.now(timezone.utc)
    month_start = now.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    month_date = month_start.date()

    farms = await _count(
        session,
        select(func.count(Farm.id)).where(
            Farm.owner_id == user.id,
            Farm.deleted_at.is_(None),
        ),
    )
    farms_this_month = await _count(
        session,
        select(func.count(Farm.id)).where(
            Farm.owner_id == user.id,
            Farm.deleted_at.is_(None),
            Farm.created_at >= month_start,
        ),
    )
    ai_conversations = await _count(
        session,
        select(func.count(Conversation.id)).where(
            Conversation.user_id == user.id,
            Conversation.deleted_at.is_(None),
        ),
    )
    ai_conversations_this_month = await _count(
        session,
        select(func.count(Conversation.id)).where(
            Conversation.user_id == user.id,
            Conversation.deleted_at.is_(None),
            Conversation.updated_at >= month_start,
        ),
    )
    plants = await _count(
        session,
        select(func.count(BotanicalPlant.id)).where(BotanicalPlant.status == "publie"),
    )

    consent = await session.scalar(
        select(UserPreference.health_tracking_consent).where(
            UserPreference.user_id == user.id
        )
    )
    if consent:
        note_count = await _count(
            session,
            select(func.count(PersonalHealthNote.id)).where(
                PersonalHealthNote.user_id == user.id
            ),
        )
        measurement_count = await _count(
            session,
            select(func.count(PersonalMeasurement.id)).where(
                PersonalMeasurement.user_id == user.id
            ),
        )
        notes_this_month = await _count(
            session,
            select(func.count(PersonalHealthNote.id)).where(
                PersonalHealthNote.user_id == user.id,
                PersonalHealthNote.recorded_at >= month_date,
            ),
        )
        measurements_this_month = await _count(
            session,
            select(func.count(PersonalMeasurement.id)).where(
                PersonalMeasurement.user_id == user.id,
                PersonalMeasurement.measured_at >= month_date,
            ),
        )
    else:
        note_count = measurement_count = 0
        notes_this_month = measurements_this_month = 0

    activities: list[dict] = []
    farm_dates = await session.scalars(
        select(Farm.created_at)
        .where(Farm.owner_id == user.id, Farm.deleted_at.is_(None))
        .order_by(Farm.created_at.desc())
        .limit(ACTIVITY_LIMIT)
    )
    activities.extend(
        {"kind": "farm_added", "created_at": _as_utc(value)}
        for value in farm_dates
    )

    conversation_dates = await session.scalars(
        select(Conversation.updated_at)
        .where(Conversation.user_id == user.id, Conversation.deleted_at.is_(None))
        .order_by(Conversation.updated_at.desc())
        .limit(ACTIVITY_LIMIT)
    )
    activities.extend(
        {"kind": "ai_question", "created_at": _as_utc(value)}
        for value in conversation_dates
    )

    if consent:
        note_dates = await session.scalars(
            select(PersonalHealthNote.recorded_at)
            .where(PersonalHealthNote.user_id == user.id)
            .order_by(PersonalHealthNote.recorded_at.desc())
            .limit(ACTIVITY_LIMIT)
        )
        activities.extend(
            {"kind": "health_note", "created_at": _as_utc(value)}
            for value in note_dates
        )

    activities.sort(key=lambda activity: activity["created_at"], reverse=True)

    return {
        "farms": farms,
        "farms_this_month": farms_this_month,
        "consultations": note_count + measurement_count,
        "consultations_this_month": notes_this_month + measurements_this_month,
        "plants": plants,
        "ai_conversations": ai_conversations,
        "ai_conversations_this_month": ai_conversations_this_month,
        "activities": activities[:ACTIVITY_LIMIT],
    }
