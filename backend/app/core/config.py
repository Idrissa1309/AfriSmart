from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_prefix="AFRISMART_", env_file=".env", extra="ignore")

    environment: str = "development"  # development | staging | production
    database_url: str = "postgresql+asyncpg://afri_smart:afri_smart@localhost:5432/afri_smart"
    jwt_secret: str = "dev-secret-change-me"
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 15
    refresh_token_expire_days: int = 30
    refresh_token_expire_days_remember_me: int = 90
    password_reset_token_expire_minutes: int = 60
    cors_origins: list[str] = ["*"]  # à resserrer en production
    login_rate_limit_attempts: int = 10
    login_rate_limit_window_seconds: int = 300


settings = Settings()
