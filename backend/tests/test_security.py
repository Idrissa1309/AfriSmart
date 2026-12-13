from datetime import timezone

from app.core.security import (
    create_access_token,
    decode_access_token,
    hash_password,
    hash_token,
    new_refresh_token,
    verify_password,
)
from app.core.config import Settings
from app.models.ai import Message
from app.modules.auth.service import _as_utc
from pydantic import ValidationError
import pytest


def test_password_hash_roundtrip():
    h = hash_password("mot-de-passe-sûr-2026")
    assert h.startswith("$argon2")
    assert verify_password(h, "mot-de-passe-sûr-2026")


def test_password_hash_rejects_wrong_password():
    h = hash_password("correct-horse")
    assert not verify_password(h, "wrong-battery")


def test_access_token_roundtrip():
    token = create_access_token("11111111-1111-1111-1111-111111111111")
    payload = decode_access_token(token)
    assert payload["sub"] == "11111111-1111-1111-1111-111111111111"
    assert payload["type"] == "access"


def test_access_token_can_be_bound_to_a_session():
    token = create_access_token(
        "11111111-1111-1111-1111-111111111111",
        session_id="22222222-2222-2222-2222-222222222222",
    )
    payload = decode_access_token(token)
    assert payload["sid"] == "22222222-2222-2222-2222-222222222222"


def test_refresh_token_is_random_and_hashed_stable():
    a = new_refresh_token()
    b = new_refresh_token()
    assert a != b
    assert hash_token(a) == hash_token(a)
    assert len(hash_token(a)) == 64


def test_non_development_settings_reject_default_secret_and_wildcard_cors():
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="production",
            jwt_secret="dev-secret-change-me",
            cors_origins=["https://app.netlify.app"],
            rate_limit_backend="redis",
            redis_url="rediss://redis.example.invalid:6380/0",
        )
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="staging",
            jwt_secret="a-secure-test-secret-with-at-least-32-bytes",
            cors_origins=["*"],
            rate_limit_backend="redis",
        )


def test_non_development_settings_require_explicit_environment_and_redis(monkeypatch):
    monkeypatch.delenv("AFRISMART_ENVIRONMENT", raising=False)
    with pytest.raises(ValidationError):
        Settings(_env_file=None)
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="production",
            jwt_secret="a-secure-test-secret-with-at-least-32-bytes",
            cors_origins=["https://app.netlify.app"],
            rate_limit_backend="memory",
        )


def test_valid_production_settings_require_external_redis():
    settings = Settings(
        _env_file=None,
        environment="production",
        jwt_secret="a-secure-test-secret-with-at-least-32-bytes",
        cors_origins=["https://app.netlify.app"],
        rate_limit_backend="redis",
        redis_url="rediss://redis.example.invalid:6380/0",
        database_url="postgresql+asyncpg://user:password@db.example.invalid:5432/afri_smart",
        resend_api_key="re_test_key",
        email_from="AfriSmart <noreply@example.invalid>",
    )
    assert settings.environment == "production"


def test_non_development_settings_reject_local_database_and_missing_resend():
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="production",
            jwt_secret="a-secure-test-secret-with-at-least-32-bytes",
            cors_origins=["https://app.example.invalid"],
            rate_limit_backend="redis",
            redis_url="redis://redis.example.invalid:6379",
            database_url="postgresql+asyncpg://user:password@localhost:5432/afri_smart",
            resend_api_key="re_test_key",
            email_from="AfriSmart <noreply@example.invalid>",
        )

    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="production",
            jwt_secret="a-secure-test-secret-with-at-least-32-bytes",
            cors_origins=["https://app.example.invalid"],
            rate_limit_backend="redis",
            redis_url="redis://redis.example.invalid:6379",
            database_url="postgresql+asyncpg://user:password@db.example.invalid:5432/afri_smart",
        )


def test_openai_provider_requires_key_and_valid_timeout():
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="development",
            ai_provider="openai-compatible",
            ai_api_key="",
        )
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="development",
            ai_provider_timeout_seconds=0,
        )


@pytest.mark.parametrize("provider", ["google", "openrouter", "nvidia", "openai-compatible"])
def test_external_ai_providers_require_a_real_model(provider):
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="development",
            ai_provider=provider,
            ai_api_key="test-key",
        )


def test_ai_costs_and_daily_budgets_must_be_non_negative():
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="development",
            ai_cost_per_1k_prompt=-1,
        )
    with pytest.raises(ValidationError):
        Settings(
            _env_file=None,
            environment="development",
            ai_user_daily_budget=-1,
        )


def test_ai_message_default_timestamp_and_sqlite_fallback_are_utc():
    timestamp = Message.__table__.c.created_at.default.arg(None)
    assert timestamp.tzinfo == timezone.utc
    sqlite_timestamp = _as_utc(timestamp.replace(tzinfo=None))
    assert sqlite_timestamp.tzinfo == timezone.utc
