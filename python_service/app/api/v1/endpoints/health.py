"""Health check endpoint."""

from __future__ import annotations

from app.api.deps import get_app_settings
from app.core.config import Settings
from app.schemas.common import HealthResponse
from fastapi import APIRouter, Depends

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
def get_health(settings: Settings = Depends(get_app_settings)) -> HealthResponse:
    """Return basic service status information."""
    return HealthResponse(
        status="ok",
        service=settings.app_name,
        version=settings.app_version,
        environment=settings.environment,
    )
