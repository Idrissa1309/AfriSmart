from typing import Literal
from urllib.parse import urlsplit

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="AFRISMART_", env_file=".env", extra="ignore")

    environment: Literal["development", "staging", "production"]
    database_url: str = "postgresql+asyncpg://afri_smart:afri_smart@localhost:5432/afri_smart"
    jwt_secret: str = "dev-secret-change-me"
    jwt_algorithm: Literal["HS256"] = "HS256"
    access_token_expire_minutes: int = 15
    refresh_token_expire_days: int = 30
    refresh_token_expire_days_remember_me: int = 90
    password_reset_token_expire_minutes: int = 60
    cors_origins: list[str] = ["*"]
    login_rate_limit_attempts: int = 10
    login_rate_limit_window_seconds: int = 300
    registration_rate_limit_attempts: int = 5
    registration_rate_limit_window_seconds: int = 3600
    password_reset_rate_limit_attempts: int = 5
    password_reset_rate_limit_window_seconds: int = 3600
    password_reset_identifier_rate_limit_attempts: int = 3
    password_reset_submission_rate_limit_attempts: int = 10
    email_verification_token_expire_minutes: int = 15
    email_verification_rate_limit_attempts: int = 5
    email_verification_rate_limit_window_seconds: int = 3600
    email_verification_submission_rate_limit_attempts: int = 10
    rate_limit_backend: Literal["memory", "redis"] = "memory"
    redis_url: str = "redis://localhost:6379/0"
    ai_rate_limit_attempts: int = 30
    ai_rate_limit_window_seconds: int = 3600
    admin_bootstrap_token: str = ""
    resend_api_key: str = ""
    email_from: str = ""
    resend_timeout_seconds: float = 10
    migrate_on_startup: bool = True
    google_oauth_client_id: str = ""

    # Echo remains the safe no-cost default; external providers require secrets.
    ai_provider: Literal["echo", "openai-compatible", "google", "openrouter", "nvidia"] = "echo"
    ai_model: str = "placeholder-chat-model"
    ai_api_key: str = ""
    ai_base_url: str = "https://api.example.com/v1"
    ai_provider_timeout_seconds: float = 15
    ai_external_health_enabled: bool = False
    ai_cost_per_1k_prompt: float = 0.0000015
    ai_cost_per_1k_completion: float = 0.000002
    ai_user_daily_budget: float = 0
    ai_global_daily_budget: float = 0

    @model_validator(mode="after")
    def validate_deployment_security(self) -> "Settings":
        if self.admin_bootstrap_token and len(self.admin_bootstrap_token) < 32:
            raise ValueError("The admin bootstrap token must contain at least 32 characters")
        if (
            self.password_reset_token_expire_minutes <= 0
            or self.email_verification_token_expire_minutes <= 0
        ):
            raise ValueError("Authentication token expiries must be greater than zero")
        if (
            self.access_token_expire_minutes <= 0
            or self.refresh_token_expire_days <= 0
            or self.refresh_token_expire_days_remember_me <= 0
        ):
            raise ValueError("Token lifetimes must be greater than zero")
        if self.resend_timeout_seconds <= 0:
            raise ValueError("The Resend timeout must be greater than zero")
        for attempts in (
            self.login_rate_limit_attempts,
            self.registration_rate_limit_attempts,
            self.password_reset_rate_limit_attempts,
            self.password_reset_identifier_rate_limit_attempts,
            self.password_reset_submission_rate_limit_attempts,
            self.email_verification_rate_limit_attempts,
            self.email_verification_submission_rate_limit_attempts,
            self.ai_rate_limit_attempts,
        ):
            if attempts <= 0:
                raise ValueError("Rate-limit attempts must be greater than zero")
        for window in (
            self.login_rate_limit_window_seconds,
            self.registration_rate_limit_window_seconds,
            self.password_reset_rate_limit_window_seconds,
            self.email_verification_rate_limit_window_seconds,
            self.ai_rate_limit_window_seconds,
        ):
            if window <= 0:
                raise ValueError("Rate-limit windows must be greater than zero")

        external_ai_providers = {"openai-compatible", "google", "openrouter", "nvidia"}
        if self.ai_provider in external_ai_providers:
            if not self.ai_api_key.strip():
                raise ValueError(f"The {self.ai_provider} provider requires an API key")
            if not self.ai_model.strip() or self.ai_model == "placeholder-chat-model":
                raise ValueError(f"The {self.ai_provider} provider requires a real model name")
        if self.ai_provider == "openai-compatible":
            if not self.ai_base_url.strip() or "example.com" in self.ai_base_url:
                raise ValueError("The OpenAI-compatible provider requires a real base URL")
            if self.environment != "development" and not self.ai_base_url.startswith("https://"):
                raise ValueError("A non-development AI base URL must use HTTPS")
        if self.ai_provider_timeout_seconds <= 0:
            raise ValueError("The AI provider timeout must be greater than zero")
        if self.ai_cost_per_1k_prompt < 0 or self.ai_cost_per_1k_completion < 0:
            raise ValueError("The AI unit costs must not be negative")
        if self.ai_user_daily_budget < 0 or self.ai_global_daily_budget < 0:
            raise ValueError("The AI daily budgets must not be negative")
        if self.environment != "development":
            if (
                self.jwt_secret == "dev-secret-change-me"
                or len(self.jwt_secret.strip()) < 32
            ):
                raise ValueError("A non-development environment requires a JWT secret of at least 32 characters")
            if not self.cors_origins or "*" in self.cors_origins:
                raise ValueError("A non-development environment requires explicit CORS origins")
            for origin in self.cors_origins:
                parsed_origin = urlsplit(origin)
                if (
                    parsed_origin.scheme != "https"
                    or not parsed_origin.netloc
                    or parsed_origin.path
                    or parsed_origin.query
                    or parsed_origin.fragment
                ):
                    raise ValueError("Non-development CORS origins must be HTTPS origins without a path")

            database = urlsplit(self.database_url)
            if (
                database.scheme != "postgresql+asyncpg"
                or not database.hostname
                or not database.username
                or not database.password
                or database.hostname in {"localhost", "127.0.0.1", "::1"}
            ):
                raise ValueError(
                    "A non-development environment requires a remote PostgreSQL asyncpg URL"
                )

            if self.rate_limit_backend != "redis":
                raise ValueError("A non-development environment requires the Redis rate-limit backend")
            redis = urlsplit(self.redis_url)
            if (
                redis.scheme not in {"redis", "rediss"}
                or not redis.hostname
                or redis.hostname in {"localhost", "127.0.0.1", "::1"}
            ):
                raise ValueError("A non-development environment requires an explicit Redis URL")
            if not self.resend_api_key.strip():
                raise ValueError("A non-development environment requires a Resend API key")
            if "@" not in self.email_from or not self.email_from.strip():
                raise ValueError("A non-development environment requires a valid sender email")
        return self


settings = Settings()
