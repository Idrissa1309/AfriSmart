from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.notification import Notification
from app.models.user import User

_PUBLISHED_CONTENT = {
    "health": (
        "content_health_published",
        "Nouvelle fiche santé",
        "Une nouvelle fiche santé validée est disponible.",
    ),
    "botany": (
        "content_botany_published",
        "Nouvelle fiche botanique",
        "Une nouvelle fiche botanique validée est disponible.",
    ),
}


async def notify_users_of_published_content(
    session: AsyncSession,
    content_kind: str,
) -> None:
    kind, title, body = _PUBLISHED_CONTENT[content_kind]
    user_ids = await session.scalars(
        select(User.id).where(User.status == "active", User.deleted_at.is_(None))
    )
    session.add_all(
        Notification(user_id=user_id, kind=kind, title=title, body=body)
        for user_id in user_ids
    )
