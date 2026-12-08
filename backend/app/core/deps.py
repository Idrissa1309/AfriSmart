from datetime import datetime, timezone
import uuid
from typing import Annotated

from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_session
from app.core.errors import auth_error, forbidden_error
from app.core.security import decode_access_token
from app.models.session import UserSession
from app.models.user import User

bearer_scheme = HTTPBearer(auto_error=False)

SessionDep = Annotated[AsyncSession, Depends(get_session)]


async def get_current_user(
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(bearer_scheme)],
    session: SessionDep,
) -> User:
    if credentials is None or not credentials.credentials:
        raise auth_error()
    try:
        payload = decode_access_token(credentials.credentials)
    except Exception:
        raise auth_error("Session invalide ou expirée")
    try:
        user_id = uuid.UUID(payload["sub"])
    except (KeyError, ValueError):
        raise auth_error("Session invalide ou expirée")
    result = await session.execute(
        select(User).where(User.id == user_id, User.deleted_at.is_(None), User.status == "active")
    )
    user = result.scalar_one_or_none()
    if user is None or payload.get("ver", 0) != user.token_version:
        raise auth_error("Compte indisponible")
    session_claim = payload.get("sid")
    if session_claim is not None:
        if not isinstance(session_claim, str):
            raise auth_error("Session invalide ou expirée")
        try:
            session_id = uuid.UUID(session_claim)
        except ValueError:
            raise auth_error("Session invalide ou expirée")
        active_session = await session.execute(
            select(UserSession).where(
                UserSession.id == session_id,
                UserSession.user_id == user.id,
                UserSession.revoked_at.is_(None),
                UserSession.expires_at > datetime.now(timezone.utc),
            )
        )
        if active_session.scalar_one_or_none() is None:
            raise auth_error("Session invalide ou expirée")
    return user


CurrentUser = Annotated[User, Depends(get_current_user)]


def require_role(code: str):
    async def checker(user: CurrentUser) -> User:
        if code not in user.role_codes:
            raise forbidden_error("Rôle insuffisant")
        return user

    return checker


def require_any_role(*codes: str):
    async def checker(user: CurrentUser) -> User:
        if not any(code in user.role_codes for code in codes):
            raise forbidden_error("Rôle insuffisant")
        return user

    return checker
