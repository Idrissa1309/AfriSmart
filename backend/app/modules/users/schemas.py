from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, EmailStr, Field


class UserOut(BaseModel):
    id: str
    full_name: str
    email: str | None
    email_verified: bool
    phone: str | None
    locale: str
    status: str
    roles: list[str]
    created_at: datetime

    @classmethod
    def from_user(cls, user: Any) -> "UserOut":
        return cls(
            id=str(user.id),
            full_name=user.full_name,
            email=user.email,
            email_verified=bool(user.email and user.email_verified_at is not None),
            phone=user.phone,
            locale=user.locale,
            status=user.status,
            roles=user.role_codes,
            created_at=user.created_at,
        )


class UserUpdateIn(BaseModel):
    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    locale: str | None = Field(default=None, min_length=2, max_length=10)
    email: EmailStr | None = None
    phone: str | None = Field(default=None, max_length=20)


class RolesUpdateIn(BaseModel):
    roles: list[str] = Field(min_length=1)


class PreferencesOut(BaseModel):
    language: str
    currency: str
    units_profile: str
    date_format: str
    module_flags: dict[str, Any]
    notification_prefs: dict[str, Any]
    health_tracking_consent: bool


class PreferencesUpdateIn(BaseModel):
    language: str | None = Field(default=None, min_length=2, max_length=10)
    currency: str | None = Field(default=None, min_length=3, max_length=3)
    units_profile: str | None = None
    date_format: str | None = None
    module_flags: dict[str, Any] | None = None
    notification_prefs: dict[str, Any] | None = None
    health_tracking_consent: bool | None = None


class HealthConsentEventOut(BaseModel):
    action: Literal["granted", "revoked"]
    consent_version: str
    recorded_at: datetime


class SessionOut(BaseModel):
    id: str
    device_info: str | None
    remember_me: bool
    expires_at: datetime
    revoked_at: datetime | None
    created_at: datetime

    @classmethod
    def from_session(cls, s: Any) -> "SessionOut":
        return cls(
            id=str(s.id),
            device_info=s.device_info,
            remember_me=s.remember_me,
            expires_at=s.expires_at,
            revoked_at=s.revoked_at,
            created_at=s.created_at,
        )


class AccountDeletionOut(BaseModel):
    cancellation_token: str
    purge_at: datetime
    cancellation_email_sent: bool


class AccountDeletionCancelIn(BaseModel):
    cancellation_token: str = Field(min_length=32, max_length=128)
