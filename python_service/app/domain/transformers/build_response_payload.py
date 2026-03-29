"""Pure helpers for building API payloads from domain models."""

from __future__ import annotations

from collections.abc import Iterable

from app.domain.models.lab_report import BiomarkerResult, LabReport, UploadMetadata
from app.schemas.biomarker import BiomarkerResultResponse, ReferenceRangeResponse
from app.schemas.extraction_request import UploadMetadataResponse
from app.schemas.extraction_response import ExtractionResponse, ReportMetadataResponse

PARSER_VERSION = "phase-5-mlx-pipeline"


def build_placeholder_report(upload: UploadMetadata) -> LabReport:
    """Create a stable report structure before ML parsing is implemented."""
    return LabReport(
        report_id=f"placeholder::{upload.filename}",
        parser_version=PARSER_VERSION,
        processing_status="placeholder",
        upload=UploadMetadata(
            filename=upload.filename,
            content_type=upload.content_type,
            size_bytes=upload.size_bytes,
        ),
        biomarkers=(),
    )


def build_lab_report(
    *,
    report_id: str,
    upload: UploadMetadata,
    biomarkers: Iterable[BiomarkerResult],
    processing_status: str,
    parser_version: str = PARSER_VERSION,
) -> LabReport:
    """Create a stable immutable report from extracted biomarkers."""
    return LabReport(
        report_id=report_id,
        parser_version=parser_version,
        processing_status=processing_status,
        upload=UploadMetadata(
            filename=upload.filename,
            content_type=upload.content_type,
            size_bytes=upload.size_bytes,
        ),
        biomarkers=tuple(biomarkers),
    )


def build_extraction_response(report: LabReport) -> ExtractionResponse:
    """Convert immutable domain data into the typed API response model."""
    biomarkers = [
        BiomarkerResultResponse(
            key=biomarker.key,
            name=biomarker.name,
            value=biomarker.value,
            unit=biomarker.unit,
            status=biomarker.status,
            reference_range=ReferenceRangeResponse(
                raw_text=biomarker.reference_range.raw_text,
                source=biomarker.reference_range.source,
                lower_bound=biomarker.reference_range.lower_bound,
                upper_bound=biomarker.reference_range.upper_bound,
            ),
        )
        for biomarker in report.biomarkers
    ]

    return ExtractionResponse(
        report=ReportMetadataResponse(
            report_id=report.report_id,
            parser_version=report.parser_version,
            processing_status=report.processing_status,
            upload=UploadMetadataResponse(
                filename=report.upload.filename,
                content_type=report.upload.content_type,
                size_bytes=report.upload.size_bytes,
            ),
        ),
        biomarkers=biomarkers,
    )
