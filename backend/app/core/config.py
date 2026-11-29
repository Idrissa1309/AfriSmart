from typing import Literal

from pydantic import model_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="AFRISMART_", env_file=".env", extra="ignore")

    environment: Literal["development", "staging", "production"]
    database_url: str = "postgresql+asyncpg://afri_smart:afri_smart@localhost:5432/afri_smart"
    jwt_secret: str = "dev-secret-change-me"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 15
    refresh_token_expire_days: int = 30
    refresh_token_expire_days_remember_me: int = 90
    password_reset_token_expire_minutes: int = 60
    cors_origins: list[str] = ["*"]
    login_rate_limit_attempts: int = 10
    login_rate_limit_window_seconds: int = 300
    rate_limit_backend: Literal["memory", "redis"] = "memory"
    redis_url: str = "redis://localhost:6379/0"
    ai_rate_limit_attempts: int = 30
    ai_rate_limit_window_seconds: int = 3600
    admin_bootstrap_token: str = ""

    # Echo remains the safe no-cost default; external providers require secrets.
    ai_provider: Literal["echo", "openai-compatible", "google", "openrouter", "nvidia"] = "echo"
    ai_model: str = "placeholder-chat-model"
    ai_api_key: str = ""
    ai_base_url: str = "https://api.example.com/v1"
    ai_provider_timeout_seconds: float = 15
    ai_external_health_enabled: bool = False
    ai_cost_per_1k_prompt: float = 0.0000015
    ai_cost_per_1k_completion: float = 0.000002

    @model_validator(mode="after")
    def validate_deployment_security(self) -> "Settings":
        if self.admin_bootstrap_token and len(self.admin_bootstrap_token) < 32:
            raise ValueError("The admin bootstrap token must contain at least 32 characters")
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
        if self.environment != "development":
            if self.jwt_secret == "dev-secret-change-me" or len(self.jwt_secret) < 32:
                raise ValueError("A non-development environment requires a JWT secret of at least 32 characters")
            if not self.cors_origins or "*" in self.cors_origins:
                raise ValueError("A non-development environment requires explicit CORS origins")
            if self.rate_limit_backend != "redis":
                raise ValueError("A non-development environment requires the Redis rate-limit backend")
            if self.redis_url == "redis://localhost:6379/0":
                raise ValueError("A non-development environment requires an explicit Redis URL")
        return self


settings = Settings()
