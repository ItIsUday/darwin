"""Common schema models shared by multiple endpoints."""

from __future__ import annotations

from pydantic import BaseModel, ConfigDict


class HealthResponse(BaseModel):
    """Response model for service health checks."""

    model_config = ConfigDict(frozen=True)

    status: str
    service: str
    version: str
    environment: str
