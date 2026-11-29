import hmac
import uuid
from datetime import datetime, timezone

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.security import hash_password
from app.models.audit import AuditLog
from app.models.user import Role, User, UserPreference
from app.modules.auth.schemas import RegisterIn


class AdminBootstrapError(Exception):
    pass


async def bootstrap_admin(
    session: AsyncSession,
    *,
    bootstrap_token: str,
    full_name: str,
    email: str,
    password: str,
) -> User:
    role_result = await session.execute(
        select(Role).where(Role.code == "admin").with_for_update()
    )
    admin_role = role_result.scalar_one_or_none()
    if admin_role is None:
        raise AdminBootstrapError("Rôle administrateur absent : appliquer les migrations")

    existing_admin = await session.execute(
        select(User.id).join(User.roles).where(Role.code == "admin").limit(1)
    )
    if existing_admin.scalar_one_or_none() is not None:
        raise AdminBootstrapError("Un compte administrateur existe déjà")

    if not settings.admin_bootstrap_token or not hmac.compare_digest(
        bootstrap_token, settings.admin_bootstrap_token
    ):
        raise AdminBootstrapError("Jeton d'amorçage absent ou invalide")

    data = RegisterIn(
        full_name=full_name,
        email=email,
        password=password,
        accept_terms=True,
    )
    normalized_email = data.email.lower()
    existing_user = await session.execute(select(User.id).where(User.email == normalized_email))
    if existing_user.scalar_one_or_none() is not None:
        raise AdminBootstrapError("Un compte existe déjà avec cet email")

    user = User(
        full_name=data.full_name.strip(),
        email=normalized_email,
        password_hash=hash_password(data.password),
        status="active",
        accepted_terms_at=datetime.now(timezone.utc),
        roles=[admin_role],
    )
    session.add(user)
    await session.flush()
    session.add(UserPreference(user_id=user.id))
    session.add(
        AuditLog(
            action="admin.bootstrap",
            entity_type="user",
            entity_id=str(user.id),
        )
    )
    await session.commit()
    await session.refresh(user)
    return user
