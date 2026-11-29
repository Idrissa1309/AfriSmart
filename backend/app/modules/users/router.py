from datetime import datetime, timezone
from uuid import UUID

from fastapi import APIRouter, Query, Request
from sqlalchemy import func, or_, select

from app.core.deps import CurrentUser, SessionDep
from app.core.errors import (
    conflict_error,
    forbidden_error,
    not_found_error,
    validation_error,
)
from app.models.session import UserSession
from app.models.user import Role, User, UserPreference
from app.core.audit import write_audit

from .schemas import (
    PreferencesOut,
    PreferencesUpdateIn,
    RolesUpdateIn,
    SessionOut,
    UserOut,
    UserUpdateIn,
)

router = APIRouter(prefix="/users", tags=["users"])


def _now() -> datetime:
    return datetime.now(timezone.utc)


@router.get("/me", response_model=UserOut)
async def get_me(user: CurrentUser) -> UserOut:
    return UserOut.from_user(user)


@router.patch("/me", response_model=UserOut)
async def update_me(data: UserUpdateIn, user: CurrentUser, session: SessionDep) -> UserOut:
    if data.email is not None and data.email != user.email:
        await _assert_contact_free(session, email=data.email)
    if data.phone is not None and data.phone != user.phone:
        await _assert_contact_free(session, phone=data.phone)
    if data.full_name is not None:
        user.full_name = data.full_name.strip()
    if data.locale is not None:
        user.locale = data.locale
    user.email = data.email if data.email is not None else user.email
    user.phone = data.phone if data.phone is not None else user.phone
    session.add(user)
    await session.commit()
    await session.refresh(user)
    return UserOut.from_user(user)


@router.get("", response_model=list[UserOut])
async def list_users(
    caller: CurrentUser,
    session: SessionDep,
    q: str | None = Query(default=None, max_length=120),
    limit: int = Query(default=50, ge=1, le=200),
    offset: int = Query(default=0, ge=0),
) -> list[UserOut]:
    if "admin" not in caller.role_codes:
        raise forbidden_error("Rôle insuffisant")
    stmt = select(User).where(User.deleted_at.is_(None))
    if q:
        pattern = f"%{q.strip()}%"
        stmt = stmt.where(
            or_(
                User.full_name.ilike(pattern),
                User.email.ilike(pattern),
                User.phone.ilike(pattern),
            )
        )
    stmt = stmt.order_by(User.created_at.desc()).limit(limit).offset(offset)
    result = await session.execute(stmt)
    return [UserOut.from_user(u) for u in result.scalars().all()]


async def _assert_contact_free(
    session: SessionDep, email: str | None = None, phone: str | None = None
) -> None:
    stmt = select(User.id).where(User.deleted_at.is_(None))
    if email is not None:
        stmt = stmt.where(User.email == email)
    else:
        stmt = stmt.where(User.phone == phone)
    taken = (await session.execute(stmt)).scalar_one_or_none()
    if taken is not None:
        raise conflict_error("Un compte existe déjà avec cet email ou ce téléphone")


@router.patch("/{user_id}/roles", response_model=UserOut)
async def set_roles(
    user_id: str,
    data: RolesUpdateIn,
    caller: CurrentUser,
    session: SessionDep,
    request: Request,
) -> UserOut:
    if "admin" not in caller.role_codes:
        raise forbidden_error("Rôle insuffisant")
    result = await session.execute(
        select(User).where(User.id == _parse_user_id(user_id), User.deleted_at.is_(None))
    )
    target = result.scalar_one_or_none()
    if target is None:
        raise not_found_error("Utilisateur introuvable")
    if target.id == caller.id and "admin" not in data.roles:
        raise validation_error("Impossible de retirer votre propre rôle administrateur")
    result = await session.execute(select(Role).where(Role.code.in_(data.roles)))
    roles = result.scalars().all()
    if len(roles) != len(set(data.roles)):
        raise validation_error("Rôle inconnu", "roles")
    target.roles = roles
    session.add(target)
    await write_audit(
        session,
        action="user.roles_changed",
        actor_user_id=caller.id,
        entity_type="user",
        entity_id=str(target.id),
        request_id=getattr(request.state, "request_id", None),
        diff={"roles": list(data.roles)},
    )
    await session.commit()
    await session.refresh(target)
    return UserOut.from_user(target)


def _parse_user_id(value: str) -> UUID:
    try:
        return UUID(value)
    except ValueError:
        raise not_found_error("Utilisateur introuvable")


@router.get("/me/preferences", response_model=PreferencesOut)
async def get_preferences(user: CurrentUser, session: SessionDep) -> PreferencesOut:
    prefs = await _get_or_create_preferences(user, session)
    return PreferencesOut(
        language=prefs.language,
        currency=prefs.currency,
        units_profile=prefs.units_profile,
        date_format=prefs.date_format,
        module_flags=prefs.module_flags or {},
        notification_prefs=prefs.notification_prefs or {},
        health_tracking_consent=prefs.health_tracking_consent,
    )


@router.patch("/me/preferences", response_model=PreferencesOut)
async def update_preferences(
    data: PreferencesUpdateIn, user: CurrentUser, session: SessionDep
) -> PreferencesOut:
    prefs = await _get_or_create_preferences(user, session)
    if data.language is not None:
        prefs.language = data.language
    if data.currency is not None:
        prefs.currency = data.currency
    if data.units_profile is not None:
        prefs.units_profile = data.units_profile
    if data.date_format is not None:
        prefs.date_format = data.date_format
    if data.module_flags is not None:
        prefs.module_flags = data.module_flags
    if data.notification_prefs is not None:
        prefs.notification_prefs = data.notification_prefs
    if data.health_tracking_consent is not None:
        prefs.health_tracking_consent = data.health_tracking_consent
        prefs.health_consent_at = _now() if data.health_tracking_consent else None
    session.add(prefs)
    await session.commit()
    return PreferencesOut(
        language=prefs.language,
        currency=prefs.currency,
        units_profile=prefs.units_profile,
        date_format=prefs.date_format,
        module_flags=prefs.module_flags or {},
        notification_prefs=prefs.notification_prefs or {},
        health_tracking_consent=prefs.health_tracking_consent,
    )


@router.get("/me/sessions", response_model=list[SessionOut])
async def list_sessions(user: CurrentUser, session: SessionDep) -> list[SessionOut]:
    result = await session.execute(
        select(UserSession)
        .where(UserSession.user_id == user.id)
        .order_by(UserSession.created_at.desc())
    )
    return [SessionOut.from_session(s) for s in result.scalars()]


@router.delete("/me/sessions/{session_id}", status_code=204)
async def revoke_session(session_id: str, user: CurrentUser, session: SessionDep) -> None:
    from uuid import UUID

    try:
        target_id = UUID(session_id)
    except ValueError:
        raise not_found_error("Session introuvable")
    result = await session.execute(
        select(UserSession).where(UserSession.id == target_id, UserSession.user_id == user.id)
    )
    user_session = result.scalar_one_or_none()
    if user_session is None:
        raise not_found_error("Session introuvable")
    if user_session.revoked_at is None:
        user_session.revoked_at = _now()
        await session.commit()


@router.get("/me/export")
async def export_data(
    user: CurrentUser,
    session: SessionDep,
    request: Request,
) -> dict:
    prefs_result = await session.execute(
        select(UserPreference).where(UserPreference.user_id == user.id)
    )
    prefs = prefs_result.scalar_one_or_none()
    sessions_result = await session.execute(
        select(UserSession).where(UserSession.user_id == user.id)
    )
    await write_audit(
        session,
        action="user.data_exported",
        actor_user_id=user.id,
        entity_type="user",
        entity_id=str(user.id),
        request_id=getattr(request.state, "request_id", None),
    )
    await session.commit()
    return {
        "user": UserOut.from_user(user).model_dump(),
        "preferences": PreferencesOut(
            language=prefs.language,
            currency=prefs.currency,
            units_profile=prefs.units_profile,
            date_format=prefs.date_format,
            module_flags=prefs.module_flags or {},
            notification_prefs=prefs.notification_prefs or {},
            health_tracking_consent=prefs.health_tracking_consent,
        ).model_dump()
        if prefs
        else None,
        "sessions": [SessionOut.from_session(s).model_dump() for s in sessions_result.scalars()],
        "exported_at": _now().isoformat(),
    }


@router.delete("/me", status_code=204)
async def delete_me(
    user: CurrentUser,
    session: SessionDep,
    request: Request,
) -> None:
    user.deleted_at = _now()
    result = await session.execute(
        select(UserSession).where(UserSession.user_id == user.id, UserSession.revoked_at.is_(None))
    )
    for user_session in result.scalars():
        user_session.revoked_at = _now()
    session.add(user)
    await write_audit(
        session,
        action="user.deleted",
        actor_user_id=user.id,
        entity_type="user",
        entity_id=str(user.id),
        request_id=getattr(request.state, "request_id", None),
    )
    await session.commit()


async def _get_or_create_preferences(user: User, session: SessionDep) -> UserPreference:
    result = await session.execute(
        select(UserPreference).where(UserPreference.user_id == user.id)
    )
    prefs = result.scalar_one_or_none()
    if prefs is None:
        prefs = UserPreference(user_id=user.id)
        session.add(prefs)
        await session.commit()
        await session.refresh(prefs)
    return prefs
