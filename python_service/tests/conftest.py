"""Shared pytest fixtures for the FastAPI service."""

from __future__ import annotations

import pytest
from app.main import app
from fastapi.testclient import TestClient


@pytest.fixture
def client() -> TestClient:
    """Create a synchronous test client for API integration tests."""
    return TestClient(app)
