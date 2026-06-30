# =============================================================================
# config.py — Centralised application configuration
# All settings are loaded from environment variables / .env file.
# =============================================================================

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """
    Application-wide configuration loaded from environment variables.
    Falls back to the defaults defined here when a variable is absent.
    Override any value by adding it to the .env file.
    """

    # ── App metadata ──────────────────────────────────────────────────────────
    APP_NAME: str = "Student Burnout Predictor API"
    VERSION: str = "1.0.0"
    DEBUG: bool = True

    # ── Database ──────────────────────────────────────────────────────────────
    DATABASE_URL: str = "sqlite:///./burnout_predictor.db"

    # ── JWT Auth ──────────────────────────────────────────────────────────────
    SECRET_KEY: str = "your-secret-key-change-in-production"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 60 * 24 * 7  # 7 days

    # ── ML Model artifacts ────────────────────────────────────────────────────
    MODEL_ARTIFACTS_PATH: str = "model_artifacts"
    MODEL_FILE: str = "burnout_model.pkl"
    SCALER_FILE: str = "scaler.pkl"
    FEATURE_COLUMNS_FILE: str = "feature_columns.pkl"
    MODEL_INFO_FILE: str = "model_info.json"

    # Load from .env file if it exists (silently ignore if missing)
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")


# Singleton settings instance used throughout the application
settings = Settings()
