import hashlib
import logging
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any, Sequence
from uuid import UUID

from fastapi import APIRouter, Query, Request, Response, status
from fastapi.encoders import jsonable_encoder
from sqlalchemy import or_, select

from app.core.audit import write_audit
from app.core.deps import CurrentUser, SessionDep
from app.core.email import EmailDeliveryError, send_account_deletion_email
from app.core.errors import (
    conflict_error,
    forbidden_error,
    not_found_error,
    validation_error,
)
from app.models.agriculture import (
    Activity,
    Campaign,
    Expense,
    Farm,
    Harvest,
    Parcel,
    Planting,
    Revenue,
)
from app.models.ai import AiRequestLog, Conversation, Message
from app.models.audit import AuditLog
from app.models.botanical import BotanicalPlant
from app.models.health import HealthDisease, PersonalHealthNote, PersonalMeasurement
from app.models.notification import Notification
from app.models.session import (
    AccountDeletionToken,
    EmailVerificationToken,
    PasswordResetToken,
    UserSession,
)
from app.models.user import HealthConsentEvent, Role, User, UserPreference, user_roles

from .schemas import (
    AccountDeletionCancelIn,
    AccountDeletionOut,
    HealthConsentEventOut,
    PreferencesOut,
    PreferencesUpdateIn,
    RolesUpdateIn,
    SessionOut,
    UserOut,
    UserUpdateIn,
)

router = APIRouter(prefix="/users", tags=["users"])
ACCOUNT_DELETION_GRACE_PERIOD = timedelta(days=7)
# Increment when the health-tracking consent notice or its purpose changes.
HEALTH_TRACKING_CONSENT_VERSION = "health-tracking-v1"
logger = logging.getLogger(__name__)


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _export_records(records: Sequence[Any]) -> list[dict[str, Any]]:
    return [
        jsonable_encoder(
            {
                column.name: getattr(record, column.name)
                for column in record.__table__.columns
            }
        )
        for record in records
    ]


@router.get("/me", response_model=UserOut)
async def get_me(user: CurrentUser) -> UserOut:
    return UserOut.from_user(user)


@router.patch("/me", response_model=UserOut)
async def update_me(data: UserUpdateIn, user: CurrentUser, session: SessionDep) -> UserOut:
    if data.email is not None:
        email = str(data.email).strip().lower()
        if email != user.email:
            await _assert_contact_free(session, email=email)
            user.email = email
            user.email_verified_at = None
            verification_tokens = await session.execute(
                select(EmailVerificationToken).where(
                    EmailVerificationToken.user_id == user.id,
                    EmailVerificationToken.used_at.is_(None),
                )
            )
            for token in verification_tokens.scalars():
                token.used_at = _now()
            reset_tokens = await session.execute(
                select(PasswordResetToken).where(
                    PasswordResetToken.user_id == user.id,
                    PasswordResetToken.used_at.is_(None),
                )
            )
            for token in reset_tokens.scalars():
                token.used_at = _now()
    if data.phone is not None and data.phone != user.phone:
        await _assert_contact_free(session, phone=data.phone)
    if data.full_name is not None:
        user.full_name = data.full_name.strip()
    if data.locale is not None:
        user.locale = data.locale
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
    if (
        data.health_tracking_consent is not None
        and data.health_tracking_consent != prefs.health_tracking_consent
    ):
        changed_at = _now()
        prefs.health_tracking_consent = data.health_tracking_consent
        prefs.health_consent_at = changed_at if data.health_tracking_consent else None
        session.add(
            HealthConsentEvent(
                user_id=user.id,
                action="granted" if data.health_tracking_consent else "revoked",
                consent_version=HEALTH_TRACKING_CONSENT_VERSION,
                recorded_at=changed_at,
            )
        )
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


@router.get(
    "/me/health-consent-history",
    response_model=list[HealthConsentEventOut],
)
async def list_health_consent_history(
    user: CurrentUser, session: SessionDep
) -> list[HealthConsentEventOut]:
    result = await session.execute(
        select(HealthConsentEvent)
        .where(HealthConsentEvent.user_id == user.id)
        .order_by(HealthConsentEvent.recorded_at, HealthConsentEvent.id)
    )
    return [
        HealthConsentEventOut(
            action=event.action,
            consent_version=event.consent_version,
            recorded_at=event.recorded_at,
        )
        for event in result.scalars()
    ]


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
    response: Response,
) -> dict[str, Any]:
    response.headers["Cache-Control"] = "no-store"
    response.headers["Pragma"] = "no-cache"
    response.headers["Content-Disposition"] = (
        'attachment; filename="afrismart-data-export.json"'
    )

    prefs_result = await session.execute(
        select(UserPreference).where(UserPreference.user_id == user.id)
    )
    prefs = prefs_result.scalar_one_or_none()
    sessions_result = await session.execute(
        select(UserSession).where(UserSession.user_id == user.id)
    )

    farms_result = await session.execute(
        select(Farm).where(Farm.owner_id == user.id)
    )
    farms = farms_result.scalars().all()
    farm_ids = [farm.id for farm in farms]

    parcels_result = await session.execute(
        select(Parcel).where(Parcel.farm_id.in_(farm_ids))
    )
    campaigns_result = await session.execute(
        select(Campaign).where(Campaign.farm_id.in_(farm_ids))
    )
    campaigns = campaigns_result.scalars().all()
    campaign_ids = [campaign.id for campaign in campaigns]
    plantings_result = await session.execute(
        select(Planting).where(Planting.campaign_id.in_(campaign_ids))
    )
    plantings = plantings_result.scalars().all()
    planting_ids = [planting.id for planting in plantings]

    activities_result = await session.execute(
        select(Activity).where(Activity.planting_id.in_(planting_ids))
    )
    expenses_result = await session.execute(
        select(Expense).where(Expense.farm_id.in_(farm_ids))
    )
    revenues_result = await session.execute(
        select(Revenue).where(Revenue.farm_id.in_(farm_ids))
    )
    harvests_result = await session.execute(
        select(Harvest).where(Harvest.planting_id.in_(planting_ids))
    )

    health_notes_result = await session.execute(
        select(PersonalHealthNote).where(PersonalHealthNote.user_id == user.id)
    )
    measurements_result = await session.execute(
        select(PersonalMeasurement).where(PersonalMeasurement.user_id == user.id)
    )
    health_contributions_result = await session.execute(
        select(HealthDisease).where(HealthDisease.created_by == user.id)
    )
    botanical_contributions_result = await session.execute(
        select(BotanicalPlant).where(BotanicalPlant.created_by == user.id)
    )
    conversations_result = await session.execute(
        select(Conversation).where(Conversation.user_id == user.id)
    )
    conversations = conversations_result.scalars().all()
    conversation_ids = [conversation.id for conversation in conversations]
    messages_result = await session.execute(
        select(Message).where(Message.conversation_id.in_(conversation_ids))
    )
    ai_logs_result = await session.execute(
        select(AiRequestLog).where(AiRequestLog.user_id == user.id)
    )
    notifications_result = await session.execute(
        select(Notification).where(Notification.user_id == user.id)
    )

    # Export action/time only; avoid exposing IP hashes, request IDs, or third-party details.
    activity_result = await session.execute(
        select(AuditLog.action, AuditLog.created_at)
        .where(AuditLog.actor_user_id == user.id)
        .order_by(AuditLog.created_at)
    )
    health_consent_result = await session.execute(
        select(
            HealthConsentEvent.action,
            HealthConsentEvent.consent_version,
            HealthConsentEvent.recorded_at,
        )
        .where(HealthConsentEvent.user_id == user.id)
        .order_by(HealthConsentEvent.recorded_at, HealthConsentEvent.id)
    )

    account = UserOut.from_user(user).model_dump()
    account["accepted_terms_at"] = user.accepted_terms_at
    account["email_verified_at"] = user.email_verified_at
    preferences = (
        PreferencesOut(
            language=prefs.language,
            currency=prefs.currency,
            units_profile=prefs.units_profile,
            date_format=prefs.date_format,
            module_flags=prefs.module_flags or {},
            notification_prefs=prefs.notification_prefs or {},
            health_tracking_consent=prefs.health_tracking_consent,
        ).model_dump()
        if prefs
        else None
    )
    if preferences is not None and prefs is not None:
        preferences["health_consent_at"] = prefs.health_consent_at

    await write_audit(
        session,
        action="user.data_exported",
        actor_user_id=user.id,
        entity_type="user",
        entity_id=str(user.id),
        request_id=getattr(request.state, "request_id", None),
    )
    await session.commit()

    return jsonable_encoder({
        "user": account,
        "preferences": preferences,
        "health_consent_history": [
            {
                "action": row.action,
                "consent_version": row.consent_version,
                "recorded_at": row.recorded_at,
            }
            for row in health_consent_result
        ],
        "sessions": [
            SessionOut.from_session(item).model_dump()
            for item in sessions_result.scalars()
        ],
        "agriculture": {
            "farms": _export_records(farms),
            "parcels": _export_records(parcels_result.scalars().all()),
            "campaigns": _export_records(campaigns),
            "plantings": _export_records(plantings),
            "activities": _export_records(activities_result.scalars().all()),
            "expenses": _export_records(expenses_result.scalars().all()),
            "revenues": _export_records(revenues_result.scalars().all()),
            "harvests": _export_records(harvests_result.scalars().all()),
        },
        "personal_health": {
            "notes": _export_records(health_notes_result.scalars().all()),
            "measurements": _export_records(measurements_result.scalars().all()),
        },
        "editorial_contributions": {
            "health_diseases": _export_records(
                health_contributions_result.scalars().all()
            ),
            "botanical_plants": _export_records(
                botanical_contributions_result.scalars().all()
            ),
        },
        "ai": {
            "conversations": _export_records(conversations),
            "messages": _export_records(messages_result.scalars().all()),
            "request_logs": _export_records(ai_logs_result.scalars().all()),
        },
        "notifications": _export_records(notifications_result.scalars().all()),
        "audit_events": [
            {"action": row.action, "created_at": row.created_at}
            for row in activity_result
        ],
        "exported_at": _now().isoformat(),
    })


@router.delete(
    "/me",
    status_code=status.HTTP_202_ACCEPTED,
    response_model=AccountDeletionOut,
)
async def delete_me(
    user: CurrentUser,
    session: SessionDep,
    request: Request,
    response: Response,
) -> AccountDeletionOut:
    response.headers["Cache-Control"] = "no-store"
    response.headers["Pragma"] = "no-cache"
    now = _now()
    if "admin" in user.role_codes:
        admins = await session.execute(
            select(User.id)
            .join(user_roles, user_roles.c.user_id == User.id)
            .join(Role, Role.id == user_roles.c.role_id)
            .where(
                Role.code == "admin",
                User.status == "active",
                User.deleted_at.is_(None),
            )
            .with_for_update()
        )
        if len(admins.scalars().all()) <= 1:
            raise conflict_error("Le dernier administrateur ne peut pas supprimer son compte")

    user.deleted_at = now
    user.token_version += 1
    result = await session.execute(
        select(UserSession).where(UserSession.user_id == user.id, UserSession.revoked_at.is_(None))
    )
    for user_session in result.scalars():
        user_session.revoked_at = now
    reset_tokens = await session.execute(
        select(PasswordResetToken).where(
            PasswordResetToken.user_id == user.id,
            PasswordResetToken.used_at.is_(None),
        )
    )
    for token in reset_tokens.scalars():
        token.used_at = now

    cancellation_token = secrets.token_urlsafe(32)
    purge_at = now + ACCOUNT_DELETION_GRACE_PERIOD
    session.add(
        AccountDeletionToken(
            user_id=user.id,
            token_hash=hashlib.sha256(cancellation_token.encode()).hexdigest(),
            expires_at=purge_at,
        )
    )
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

    email_sent = False
    if user.email and user.email_verified_at is not None:
        try:
            await send_account_deletion_email(user.email, cancellation_token)
        except EmailDeliveryError as exc:
            logger.warning(
                "account_deletion_cancellation_email_failed",
                extra={
                    "user_id": str(user.id),
                    "failure_type": exc.failure_type,
                    "status_code": exc.status_code,
                },
            )
        else:
            email_sent = True

    return AccountDeletionOut(
        cancellation_token=cancellation_token,
        purge_at=purge_at,
        cancellation_email_sent=email_sent,
    )


@router.post("/deletion/cancel", status_code=status.HTTP_204_NO_CONTENT)
async def cancel_account_deletion(
    data: AccountDeletionCancelIn,
    session: SessionDep,
    request: Request,
) -> Response:
    now = _now()
    token_hash = hashlib.sha256(data.cancellation_token.encode()).hexdigest()
    result = await session.execute(
        select(AccountDeletionToken).where(
            AccountDeletionToken.token_hash == token_hash,
            AccountDeletionToken.used_at.is_(None),
            AccountDeletionToken.expires_at > now,
        )
    )
    deletion_token = result.scalar_one_or_none()
    if deletion_token is None:
        raise validation_error("Code d’annulation invalide ou expiré")

    user_result = await session.execute(
        select(User).where(User.id == deletion_token.user_id).with_for_update()
    )
    deleted_user = user_result.scalar_one_or_none()
    if deleted_user is None or deleted_user.deleted_at is None:
        raise validation_error("Code d’annulation invalide ou expiré")

    deleted_user.deleted_at = None
    deletion_token.used_at = now
    other_tokens = await session.execute(
        select(AccountDeletionToken).where(
            AccountDeletionToken.user_id == deleted_user.id,
            AccountDeletionToken.used_at.is_(None),
        )
    )
    for token in other_tokens.scalars():
        token.used_at = now
    session.add(deleted_user)
    await write_audit(
        session,
        action="user.deletion_cancelled",
        actor_user_id=deleted_user.id,
        entity_type="user",
        entity_id=str(deleted_user.id),
        request_id=getattr(request.state, "request_id", None),
    )
    await session.commit()
    return Response(status_code=status.HTTP_204_NO_CONTENT)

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
