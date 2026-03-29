"""Application service for shaping extraction responses."""

from __future__ import annotations

from fastapi import UploadFile

from app.domain.transformers.build_response_payload import (
    build_extraction_response,
    build_placeholder_report,
)
from app.schemas.extraction_response import ExtractionResponse
from app.services.pdf_ingestion_service import validate_pdf_upload


async def create_placeholder_extraction_response(upload_file: UploadFile) -> ExtractionResponse:
    """Return the typed placeholder response used until ML parsing is integrated."""
    upload_metadata = await validate_pdf_upload(upload_file)
    report = build_placeholder_report(upload_metadata)
    return build_extraction_response(report)
