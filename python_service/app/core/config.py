"""Application configuration helpers."""

from __future__ import annotations

import os
from dataclasses import dataclass
from functools import lru_cache


@dataclass(frozen=True)
class Settings:
    """Immutable runtime settings for the local service."""

    app_name: str
    app_version: str
    api_v1_prefix: str
    environment: str
    extraction_backend: str
    mlx_model_id: str
    cors_allow_origin_regex: str


@lru_cache(maxsize=1)
def get_settings() -> Settings:
    """Load runtime settings from environment variables with safe defaults."""
    return Settings(
        app_name=os.getenv("DARWIN_APP_NAME", "Darwin Python Service"),
        app_version=os.getenv("DARWIN_APP_VERSION", "0.1.0"),
        api_v1_prefix=os.getenv("DARWIN_API_V1_PREFIX", "/api/v1"),
        environment=os.getenv("DARWIN_ENVIRONMENT", "development"),
        extraction_backend=os.getenv("DARWIN_EXTRACTION_BACKEND", "heuristic"),
        mlx_model_id=os.getenv(
            "DARWIN_MLX_MODEL_ID",
            "mlx-community/Qwen2.5-3B-Instruct-4bit",
        ),
        cors_allow_origin_regex=os.getenv(
            "DARWIN_CORS_ALLOW_ORIGIN_REGEX",
            r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
        ),
    )
