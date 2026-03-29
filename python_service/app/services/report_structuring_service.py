"""Application service for shaping extraction responses."""

from __future__ import annotations

from typing import Optional

from fastapi import UploadFile

from app.core.config import Settings, get_settings
from app.domain.transformers.build_response_payload import build_extraction_response
from app.schemas.extraction_response import ExtractionResponse
from app.services.mlx_extraction_service import extract_lab_report
from app.services.pdf_ingestion_service import read_validated_pdf_upload


async def create_extraction_response(
    upload_file: UploadFile,
    settings: Optional[Settings] = None,
) -> ExtractionResponse:
    """Validate the uploaded PDF, run extraction, and return a typed response."""
    resolved_settings = settings or get_settings()
    upload_metadata, pdf_bytes = await read_validated_pdf_upload(upload_file)
    report = extract_lab_report(
        upload=upload_metadata,
        pdf_bytes=pdf_bytes,
        settings=resolved_settings,
    )
    return build_extraction_response(report)
