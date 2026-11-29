import uuid
from datetime import datetime, timezone
from typing import Annotated

from fastapi import APIRouter, Query, Response
from pydantic import BaseModel
from sqlalchemy import select, update

from app.core.deps import CurrentUser, SessionDep
from app.core.errors import not_found_error
from app.models.notification import Notification
from app.models.user import User

router = APIRouter(prefix="/notifications", tags=["notifications"])


def _utc_iso(value: datetime) -> str:
    if value.tzinfo is None:
        value = value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc).isoformat()


class NotificationOut(BaseModel):
    id: str
    kind: str
    title: str
    body: str
    created_at: str
    read_at: str | None

    @classmethod
    def from_notification(cls, notification: Notification) -> "NotificationOut":
        return cls(
            id=str(notification.id),
            kind=notification.kind,
            title=notification.title,
            body=notification.body,
            created_at=_utc_iso(notification.created_at),
            read_at=_utc_iso(notification.read_at) if notification.read_at else None,
        )


@router.get("", response_model=list[NotificationOut])
async def list_notifications(
    user: CurrentUser,
    session: SessionDep,
    limit: Annotated[int, Query(ge=1, le=100)] = 50,
) -> list[NotificationOut]:
    result = await session.execute(
        select(Notification)
        .where(Notification.user_id == user.id)
        .order_by(Notification.created_at.desc(), Notification.id.desc())
        .limit(limit)
    )
    return [NotificationOut.from_notification(row) for row in result.scalars()]


@router.patch("/{notification_id}/read", status_code=204)
async def mark_notification_read(
    notification_id: uuid.UUID,
    user: CurrentUser,
    session: SessionDep,
) -> Response:
    result = await session.execute(
        select(Notification).where(
            Notification.id == notification_id,
            Notification.user_id == user.id,
        )
    )
    notification = result.scalar_one_or_none()
    if notification is None:
        raise not_found_error("Notification introuvable")
    if notification.read_at is None:
        notification.read_at = datetime.now(timezone.utc)
        await session.commit()
    return Response(status_code=204)


@router.patch("/read-all", status_code=204)
async def mark_all_notifications_read(user: CurrentUser, session: SessionDep) -> Response:
    await session.execute(
        update(Notification)
        .where(Notification.user_id == user.id, Notification.read_at.is_(None))
        .values(read_at=datetime.now(timezone.utc))
    )
    await session.commit()
    return Response(status_code=204)
