"""Tests for service-layer extraction response assembly."""

from __future__ import annotations

import asyncio
from io import BytesIO

import pytest
from app.core.config import Settings
from app.core.exceptions import InvalidPdfUploadError
from app.services.report_structuring_service import create_extraction_response
from starlette.datastructures import UploadFile


def test_create_extraction_response_returns_typed_payload() -> None:
    upload = UploadFile(
        filename="report.pdf",
        file=BytesIO(
            b"%PDF-1.7\nHemoglobin | 12.8 | g/dL | 12.4 - 16.2 | low\n"
            b"WBC | 6.1 | 10^3/uL | 4.0 - 11.0 | normal\n",
        ),
        headers={"content-type": "application/pdf"},
    )

    response = asyncio.run(
        create_extraction_response(
            upload,
            settings=Settings(
                app_name="Darwin Python Service",
                app_version="0.1.0",
                api_v1_prefix="/api/v1",
                environment="test",
                extraction_backend="heuristic",
                mlx_model_id="unused",
                cors_allow_origin_regex=r"^https?://(localhost|127\.0\.0\.1)(:\d+)?$",
            ),
        ),
    )

    assert response.report.processing_status == "parsed_with_heuristic"
    assert response.report.upload.filename == "report.pdf"
    assert len(response.biomarkers) == 2
    assert response.biomarkers[0].key == "hemoglobin"
    assert response.biomarkers[0].reference_range.lower_bound == 12.4


def test_create_extraction_response_rejects_invalid_upload() -> None:
    upload = UploadFile(
        filename="report.txt",
        file=BytesIO(b"plain text"),
        headers={"content-type": "text/plain"},
    )

    with pytest.raises(InvalidPdfUploadError):
        asyncio.run(create_extraction_response(upload))
