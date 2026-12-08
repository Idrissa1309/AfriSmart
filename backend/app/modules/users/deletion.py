from datetime import datetime, timedelta, timezone

from sqlalchemy import delete
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User

ACCOUNT_DELETION_GRACE_DAYS = 7


async def purge_expired_account_deletions(
    session: AsyncSession,
    now: datetime | None = None,
) -> int:
    cutoff = (now or datetime.now(timezone.utc)) - timedelta(
        days=ACCOUNT_DELETION_GRACE_DAYS
    )
    result = await session.execute(delete(User).where(User.deleted_at <= cutoff))
    return result.rowcount or 0
