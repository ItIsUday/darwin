"""Tests for service-layer extraction response assembly."""

from __future__ import annotations

import asyncio
from io import BytesIO

import pytest
from app.core.exceptions import InvalidPdfUploadError
from app.services.report_structuring_service import create_placeholder_extraction_response
from starlette.datastructures import UploadFile


def test_create_placeholder_extraction_response_returns_typed_payload() -> None:
    upload = UploadFile(
        filename="report.pdf",
        file=BytesIO(b"%PDF-1.7\nplaceholder"),
        headers={"content-type": "application/pdf"},
    )

    response = asyncio.run(create_placeholder_extraction_response(upload))

    assert response.report.processing_status == "placeholder"
    assert response.report.upload.filename == "report.pdf"
    assert response.biomarkers == []


def test_create_placeholder_extraction_response_rejects_invalid_upload() -> None:
    upload = UploadFile(
        filename="report.txt",
        file=BytesIO(b"plain text"),
        headers={"content-type": "text/plain"},
    )

    with pytest.raises(InvalidPdfUploadError):
        asyncio.run(create_placeholder_extraction_response(upload))
