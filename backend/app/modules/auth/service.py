import asyncio
import logging
import secrets
import uuid
from dataclasses import dataclass
from datetime import datetime, timedelta, timezone

from google.auth.exceptions import GoogleAuthError, TransportError
from google.auth.transport.requests import Request as GoogleRequest
from google.oauth2.id_token import verify_oauth2_token
from sqlalchemy import or_, select
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.config import settings
from app.core.email import (
    EmailDeliveryError,
    send_email_verification_email,
    send_password_reset_email,
)
from app.core.errors import (
    AppError,
    auth_error,
    conflict_error,
    not_found_error,
    rate_limited_error,
    validation_error,
)
from app.core.rate_limit import allow, reset
from app.core.security import (
    create_access_token,
    hash_ip,
    hash_password,
    hash_token,
    new_refresh_token,
    verify_password,
)
from app.models.audit import AuditLog
from app.models.session import EmailVerificationToken, PasswordResetToken, UserSession
from app.models.user import Role, User, UserPreference

from .schemas import (
    ForgotPasswordIn,
    ForgotPasswordOut,
    EmailVerificationIn,
    EmailVerificationOut,
    GoogleLoginIn,
    LoginIn,
    RefreshIn,
    RegisterIn,
    ResetPasswordIn,
    TokenPairOut,
    normalize_phone,
)

REFRESH_DAYS_REMEMBER = settings.refresh_token_expire_days_remember_me
REFRESH_DAYS = settings.refresh_token_expire_days
logger = logging.getLogger(__name__)

GOOGLE_TOKEN_VERIFICATION_TIMEOUT_SECONDS = 5


@dataclass(frozen=True)
class GoogleIdentity:
    subject: str
    email: str
    full_name: str


class _GoogleRequest(GoogleRequest):
    def __call__(
        self,
        url,
        method="GET",
        body=None,
        headers=None,
        timeout=GOOGLE_TOKEN_VERIFICATION_TIMEOUT_SECONDS,
        **kwargs,
    ):
        return super().__call__(
            url,
            method=method,
            body=body,
            headers=headers,
            timeout=timeout,
            **kwargs,
        )


def _verify_google_id_token(id_token: str) -> GoogleIdentity:
    claims = verify_oauth2_token(
        id_token,
        _GoogleRequest(),
        audience=settings.google_oauth_client_id,
    )
    if claims.get("email_verified") is not True:
        raise ValueError("Google email is not verified")

    subject = claims.get("sub")
    email = claims.get("email")
    if not isinstance(subject, str) or not subject:
        raise ValueError("Google subject is missing")
    if not isinstance(email, str) or not email:
        raise ValueError("Google email is missing")
    name = claims.get("name")
    full_name = name.strip() if isinstance(name, str) else ""
    return GoogleIdentity(
        subject=subject,
        email=email.strip().lower(),
        full_name=full_name or email.split("@", 1)[0],
    )


def _now() -> datetime:
    return datetime.now(timezone.utc)


def _as_utc(dt: datetime) -> datetime:
    """SQLite restitue des datetimes naive : on les traite comme UTC.

    Sur PostgreSQL (timestamptz), les valeurs arrivent déjà aware.
    """
    return dt if dt.tzinfo is not None else dt.replace(tzinfo=timezone.utc)


async def _audit(
    session: AsyncSession,
    action: str,
    actor_user_id: uuid.UUID | None,
    ip_hash: str | None = None,
    request_id: str | None = None,
    entity_type: str | None = None,
    entity_id: str | None = None,
) -> None:
    session.add(
        AuditLog(
            action=action,
            actor_user_id=actor_user_id,
            ip_hash=ip_hash,
            request_id=request_id,
            entity_type=entity_type,
            entity_id=entity_id,
        )
    )


async def _find_user_by_identifier(session: AsyncSession, identifier: str) -> User | None:
    ident = identifier.strip()
    email = ident.lower() if "@" in ident else None
    phone = None
    if email is None:
        phone = ident.replace(" ", "").replace("-", "")
    stmt = select(User).where(User.deleted_at.is_(None))
    if email is not None:
        stmt = stmt.where(User.email == email)
    else:
        stmt = stmt.where(User.phone == phone)
    result = await session.execute(stmt)
    return result.scalar_one_or_none()


def _refresh_expiry(remember_me: bool) -> datetime:
    days = REFRESH_DAYS_REMEMBER if remember_me else REFRESH_DAYS
    return _now() + timedelta(days=days)


async def register(
    data: RegisterIn,
    session: AsyncSession,
    ip: str | None = None,
    ip_hash: str | None = None,
    request_id: str | None = None,
) -> User:
    if not await allow(
        f"register:{ip or 'unknown'}",
        attempts=settings.registration_rate_limit_attempts,
        window_seconds=settings.registration_rate_limit_window_seconds,
    ):
        raise rate_limited_error()

    email = data.email.lower() if data.email else None
    phone = normalize_phone(data.phone) if data.phone else None

    conditions = []
    if email:
        conditions.append(User.email == email)
    if phone:
        conditions.append(User.phone == phone)
    existing = await session.execute(select(User).where(or_(*conditions)))
    if existing.scalar_one_or_none() is not None:
        raise conflict_error("Un compte existe déjà avec cet email ou ce téléphone")

    user = User(
        full_name=data.full_name.strip(),
        email=email,
        phone=phone,
        password_hash=hash_password(data.password),
        status="active",
        accepted_terms_at=_now(),
    )
    role_result = await session.execute(select(Role).where(Role.code == "user"))
    role = role_result.scalar_one_or_none()
    if role is not None:
        user.roles = [role]

    session.add(user)
    await session.flush()
    session.add(UserPreference(user_id=user.id))
    await _audit(
        session,
        "auth.register",
        user.id,
        ip_hash=ip_hash,
        request_id=request_id,
        entity_type="user",
        entity_id=str(user.id),
    )
    await session.commit()
    await session.refresh(user)
    return user


async def request_email_verification(
    user: User,
    session: AsyncSession,
    ip: str | None = None,
    request_id: str | None = None,
) -> EmailVerificationOut:
    if not user.email:
        raise validation_error("Aucune adresse email n'est associée à ce compte")
    if user.email_verified_at is not None:
        return EmailVerificationOut(message="Cette adresse email est déjà vérifiée")

    rate_limit_key = f"email-verification:request:{user.id}"
    if (
        not await allow(
            f"{rate_limit_key}:ip:{ip or 'unknown'}",
            attempts=settings.email_verification_rate_limit_attempts,
            window_seconds=settings.email_verification_rate_limit_window_seconds,
        )
        or not await allow(
            rate_limit_key,
            attempts=settings.email_verification_rate_limit_attempts,
            window_seconds=settings.email_verification_rate_limit_window_seconds,
        )
    ):
        raise rate_limited_error()

    now = _now()
    previous_tokens = await session.execute(
        select(EmailVerificationToken).where(
            EmailVerificationToken.user_id == user.id,
            EmailVerificationToken.used_at.is_(None),
        )
    )
    for previous_token in previous_tokens.scalars():
        previous_token.used_at = now

    code = f"{secrets.randbelow(1_000_000):06d}"
    token = EmailVerificationToken(
        user_id=user.id,
        email=user.email,
        token_hash=hash_token(f"{user.id}:{user.email}:{code}"),
        expires_at=now + timedelta(minutes=settings.email_verification_token_expire_minutes),
    )
    session.add(token)
    await session.commit()

    if settings.environment == "development":
        return EmailVerificationOut(
            message="Un code de vérification a été généré pour cette adresse email",
            dev_code=code,
        )

    try:
        await send_email_verification_email(user.email, code)
    except EmailDeliveryError as exc:
        token.used_at = _now()
        await session.commit()
        logger.error(
            "email_verification_delivery_failed",
            extra={
                "request_id": request_id,
                "error_type": exc.failure_type,
                "provider_status": exc.status_code,
            },
        )
        raise AppError(
            "EMAIL_DELIVERY_FAILED",
            "Le code de vérification n'a pas pu être envoyé",
            503,
        ) from exc

    return EmailVerificationOut(message="Un code de vérification a été envoyé par email")


async def confirm_email_verification(
    data: EmailVerificationIn,
    user: User,
    session: AsyncSession,
    ip: str | None = None,
    request_id: str | None = None,
) -> User:
    if not user.email:
        raise validation_error("Aucune adresse email n'est associée à ce compte")
    if user.email_verified_at is not None:
        return user
    submission_limit = settings.email_verification_submission_rate_limit_attempts
    window_seconds = settings.email_verification_rate_limit_window_seconds
    if not await allow(
        f"email-verification:confirm:user:{user.id}",
        attempts=submission_limit,
        window_seconds=window_seconds,
    ) or not await allow(
        f"email-verification:confirm:ip:{ip or 'unknown'}",
        attempts=submission_limit,
        window_seconds=window_seconds,
    ):
        raise rate_limited_error()

    now = _now()
    token_hash = hash_token(f"{user.id}:{user.email}:{data.code}")
    result = await session.execute(
        select(EmailVerificationToken).where(
            EmailVerificationToken.user_id == user.id,
            EmailVerificationToken.email == user.email,
            EmailVerificationToken.token_hash == token_hash,
            EmailVerificationToken.used_at.is_(None),
        )
    )
    token = result.scalar_one_or_none()
    if token is None or _as_utc(token.expires_at) <= now:
        raise validation_error("Code de vérification invalide ou expiré", field="code")

    user.email_verified_at = now
    other_tokens = await session.execute(
        select(EmailVerificationToken).where(
            EmailVerificationToken.user_id == user.id,
            EmailVerificationToken.email == user.email,
            EmailVerificationToken.used_at.is_(None),
        )
    )
    for verification_token in other_tokens.scalars():
        verification_token.used_at = now

    await _audit(
        session,
        "auth.email_verified",
        user.id,
        ip_hash=hash_ip(ip) if ip else None,
        request_id=request_id,
        entity_type="user",
        entity_id=str(user.id),
    )
    await session.commit()
    await session.refresh(user)
    return user


async def login(
    data: LoginIn,
    session: AsyncSession,
    ip: str | None = None,
    device_info: str | None = None,
    request_id: str | None = None,
) -> TokenPairOut:
    key = f"login:{ip or 'unknown'}:{data.identifier.strip().lower()}"
    if not await allow(key):
        raise rate_limited_error()

    user = await _find_user_by_identifier(session, data.identifier)
    if (
        user is None
        or user.password_hash is None
        or not verify_password(user.password_hash, data.password)
    ):
        await _audit(session, "auth.login_failed", user.id if user else None, ip_hash=hash_ip(ip) if ip else None, request_id=request_id)
        await session.commit()
        raise auth_error("Identifiants invalides")
    if user.status != "active":
        raise auth_error("Compte indisponible")

    await reset(key)
    refresh_token = new_refresh_token()
    user_session = UserSession(
        user_id=user.id,
        refresh_token_hash=hash_token(refresh_token),
        device_info=(device_info or "unknown")[:255],
        ip_hash=hash_ip(ip) if ip else None,
        remember_me=data.remember_me,
        expires_at=_refresh_expiry(data.remember_me),
    )
    session.add(user_session)
    await _audit(session, "auth.login", user.id, ip_hash=hash_ip(ip) if ip else None, request_id=request_id)
    await session.commit()
    await session.refresh(user_session)

    return TokenPairOut(
        access_token=create_access_token(
            str(user.id), user.token_version, str(user_session.id)
        ),
        refresh_token=refresh_token,
        session_id=str(user_session.id),
    )


async def google_login(
    data: GoogleLoginIn,
    session: AsyncSession,
    ip: str | None = None,
    device_info: str | None = None,
    request_id: str | None = None,
) -> TokenPairOut:
    if not settings.google_oauth_client_id.strip():
        raise AppError(
            "OAUTH_UNAVAILABLE",
            "La connexion Google n'est pas configurée sur le serveur",
            503,
        )

    rate_limit_key = f"google-login:{ip or 'unknown'}"
    if not await allow(
        rate_limit_key,
        attempts=settings.login_rate_limit_attempts,
        window_seconds=settings.login_rate_limit_window_seconds,
    ):
        raise rate_limited_error()

    try:
        identity = await asyncio.to_thread(_verify_google_id_token, data.id_token)
    except TransportError as exc:
        raise AppError(
            "OAUTH_UNAVAILABLE",
            "La vérification Google est temporairement indisponible",
            503,
        ) from exc
    except (GoogleAuthError, ValueError) as exc:
        raise auth_error("Jeton Google invalide ou expiré") from exc

    result = await session.execute(
        select(User).where(
            User.google_subject == identity.subject,
        )
    )
    user = result.scalar_one_or_none()
    if user is not None and user.deleted_at is not None:
        raise auth_error("Compte indisponible")
    if user is None:
        email_result = await session.execute(
            select(User).where(User.email == identity.email)
        )
        if email_result.scalar_one_or_none() is not None:
            raise conflict_error(
                "Un compte existe déjà avec cet email. Connectez-vous avec votre méthode habituelle."
            )
        if not data.accept_terms:
            raise validation_error(
                "Acceptez les conditions d'utilisation pour créer votre compte Google."
            )

        role_result = await session.execute(select(Role).where(Role.code == "user"))
        role = role_result.scalar_one_or_none()
        user = User(
            full_name=identity.full_name[:120],
            email=identity.email,
            phone=None,
            password_hash=None,
            google_subject=identity.subject,
            status="active",
            email_verified_at=_now(),
            accepted_terms_at=_now(),
            roles=[role] if role is not None else [],
        )
        session.add(user)
        await session.flush()
        session.add(UserPreference(user_id=user.id))
        action = "auth.google_register"
    else:
        if user.status != "active":
            raise auth_error("Compte indisponible")
        action = "auth.google_login"

    refresh_token = new_refresh_token()
    user_session = UserSession(
        user_id=user.id,
        refresh_token_hash=hash_token(refresh_token),
        device_info=(device_info or "unknown")[:255],
        ip_hash=hash_ip(ip) if ip else None,
        remember_me=False,
        expires_at=_refresh_expiry(False),
    )
    session.add(user_session)
    await _audit(
        session,
        action,
        user.id,
        ip_hash=hash_ip(ip) if ip else None,
        request_id=request_id,
        entity_type="user",
        entity_id=str(user.id),
    )
    await session.commit()
    await session.refresh(user_session)
    await reset(rate_limit_key)

    return TokenPairOut(
        access_token=create_access_token(
            str(user.id), user.token_version, str(user_session.id)
        ),
        refresh_token=refresh_token,
        session_id=str(user_session.id),
    )


async def refresh(data: RefreshIn, session: AsyncSession) -> TokenPairOut:
    token_hash = hash_token(data.refresh_token)
    result = await session.execute(
        select(UserSession).where(UserSession.refresh_token_hash == token_hash)
    )
    user_session = result.scalar_one_or_none()
    if user_session is None or user_session.revoked_at is not None:
        raise auth_error("Session expirée, reconnectez-vous")
    if _as_utc(user_session.expires_at) <= _now():
        raise auth_error("Session expirée, reconnectez-vous")

    user_result = await session.execute(
        select(User).where(User.id == user_session.user_id, User.deleted_at.is_(None), User.status == "active")
    )
    user = user_result.scalar_one_or_none()
    if user is None:
        raise auth_error("Compte indisponible")

    new_refresh = new_refresh_token()
    user_session.refresh_token_hash = hash_token(new_refresh)
    user_session.expires_at = _refresh_expiry(user_session.remember_me)

    await session.commit()
    await session.refresh(user_session)

    return TokenPairOut(
        access_token=create_access_token(
            str(user.id), user.token_version, str(user_session.id)
        ),
        refresh_token=new_refresh,
        session_id=str(user_session.id),
    )


async def logout(data: RefreshIn, session: AsyncSession) -> None:
    token_hash = hash_token(data.refresh_token)
    result = await session.execute(
        select(UserSession).where(UserSession.refresh_token_hash == token_hash)
    )
    user_session = result.scalar_one_or_none()
    if user_session is not None and user_session.revoked_at is None:
        user_session.revoked_at = _now()
        await session.commit()


async def forgot_password(
    data: ForgotPasswordIn,
    session: AsyncSession,
    ip: str | None = None,
    request_id: str | None = None,
) -> ForgotPasswordOut:
    identifier = data.identifier.strip().lower()
    if not await allow(
        f"password-reset:ip:{ip or 'unknown'}",
        attempts=settings.password_reset_rate_limit_attempts,
        window_seconds=settings.password_reset_rate_limit_window_seconds,
    ) or not await allow(
        f"password-reset:identifier:{identifier}",
        attempts=settings.password_reset_identifier_rate_limit_attempts,
        window_seconds=settings.password_reset_rate_limit_window_seconds,
    ):
        raise rate_limited_error()

    user = await _find_user_by_identifier(session, data.identifier)
    generic_message = (
        "Si un compte associé à cet identifiant dispose d'une adresse email, "
        "un code de réinitialisation lui sera envoyé."
    )
    if user is None or not user.email or user.email_verified_at is None:
        return ForgotPasswordOut(message=generic_message)

    token = new_refresh_token()
    reset_row = PasswordResetToken(
        user_id=user.id,
        token_hash=hash_token(token),
        expires_at=_now() + timedelta(minutes=settings.password_reset_token_expire_minutes),
    )
    session.add(reset_row)
    await session.commit()

    dev_token = token if settings.environment == "development" else None
    if settings.environment != "development":
        try:
            await send_password_reset_email(user.email, token)
        except EmailDeliveryError as exc:
            reset_row.used_at = _now()
            await session.commit()
            logger.error(
                "password_reset_email_delivery_failed",
                extra={
                    "request_id": request_id,
                    "error_type": exc.failure_type,
                    "provider_status": exc.status_code,
                },
            )
    return ForgotPasswordOut(message=generic_message, dev_token=dev_token)


async def reset_password(
    data: ResetPasswordIn,
    session: AsyncSession,
    ip: str | None = None,
) -> None:
    if not await allow(
        f"password-reset-submit:{ip or 'unknown'}",
        attempts=settings.password_reset_submission_rate_limit_attempts,
        window_seconds=settings.password_reset_rate_limit_window_seconds,
    ):
        raise rate_limited_error()

    token_hash = hash_token(data.token)
    result = await session.execute(
        select(PasswordResetToken).where(
            PasswordResetToken.token_hash == token_hash,
            PasswordResetToken.used_at.is_(None),
        )
    )
    reset_row = result.scalar_one_or_none()
    if reset_row is None or _as_utc(reset_row.expires_at) <= _now():
        raise validation_error("Jeton de réinitialisation invalide ou expiré", field="token")

    user_result = await session.execute(select(User).where(User.id == reset_row.user_id))
    user = user_result.scalar_one_or_none()
    if user is None:
        raise not_found_error("Compte introuvable")

    user.password_hash = hash_password(data.new_password)
    reset_row.used_at = _now()

    sessions_result = await session.execute(
        select(UserSession).where(UserSession.user_id == user.id, UserSession.revoked_at.is_(None))
    )
    for user_session in sessions_result.scalars():
        user_session.revoked_at = _now()

    await _audit(session, "auth.password_reset", user.id)
    await session.commit()
