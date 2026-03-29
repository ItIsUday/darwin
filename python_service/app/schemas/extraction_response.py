"""Typed response models for report extraction."""

from __future__ import annotations

from pydantic import BaseModel, ConfigDict, Field

from app.schemas.biomarker import BiomarkerResultResponse
from app.schemas.extraction_request import UploadMetadataResponse


class ReportMetadataResponse(BaseModel):
    """Metadata describing the extracted report and parser state."""

    model_config = ConfigDict(frozen=True)

    report_id: str
    parser_version: str
    processing_status: str
    upload: UploadMetadataResponse


class ExtractionResponse(BaseModel):
    """Top-level response returned to the Flutter client."""

    model_config = ConfigDict(frozen=True)

    report: ReportMetadataResponse
    biomarkers: list[BiomarkerResultResponse] = Field(default_factory=list)
