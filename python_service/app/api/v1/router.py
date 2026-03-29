"""Primary API router for version 1 endpoints."""

from __future__ import annotations

from fastapi import APIRouter

from app.api.v1.endpoints.extraction import router as extraction_router
from app.api.v1.endpoints.health import router as health_router

api_router = APIRouter()
api_router.include_router(health_router, tags=["health"])
api_router.include_router(extraction_router, prefix="/extraction", tags=["extraction"])
