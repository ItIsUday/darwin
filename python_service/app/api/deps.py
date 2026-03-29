"""Shared API dependencies."""

from __future__ import annotations

from app.core.config import Settings, get_settings


def get_app_settings() -> Settings:
    """Expose cached application settings for dependency injection."""
    return get_settings()
