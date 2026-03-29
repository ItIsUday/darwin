"""Tests for pure response payload transformation helpers."""

from __future__ import annotations

from app.domain.models.lab_report import BiomarkerResult, ReferenceRange, UploadMetadata
from app.domain.transformers.build_response_payload import (
    PARSER_VERSION,
    build_extraction_response,
    build_lab_report,
    build_placeholder_report,
)


def test_build_placeholder_report_creates_immutable_empty_report() -> None:
    upload = UploadMetadata(
        filename="cbc.pdf",
        content_type="application/pdf",
        size_bytes=2048,
    )

    report = build_placeholder_report(upload)

    assert report.report_id == "placeholder::cbc.pdf"
    assert report.parser_version == PARSER_VERSION
    assert report.processing_status == "placeholder"
    assert report.upload == upload
    assert report.biomarkers == ()


def test_build_extraction_response_serializes_report_metadata() -> None:
    upload = UploadMetadata(
        filename="cbc.pdf",
        content_type="application/pdf",
        size_bytes=2048,
    )

    report = build_placeholder_report(upload)
    response = build_extraction_response(report)

    assert response.report.report_id == "placeholder::cbc.pdf"
    assert response.report.upload.filename == "cbc.pdf"
    assert response.report.upload.content_type == "application/pdf"
    assert response.report.upload.size_bytes == 2048
    assert response.biomarkers == []


def test_build_extraction_response_serializes_biomarker_fields() -> None:
    upload = UploadMetadata(
        filename="cbc.pdf",
        content_type="application/pdf",
        size_bytes=2048,
    )

    report = build_lab_report(
        report_id="report::123",
        upload=upload,
        processing_status="parsed_with_heuristic",
        biomarkers=(
            BiomarkerResult(
                key="hemoglobin",
                name="Hemoglobin",
                value="12.8",
                unit="g/dL",
                status="low",
                reference_range=ReferenceRange(
                    raw_text="12.4 - 16.2",
                    source="report",
                    lower_bound=12.4,
                    upper_bound=16.2,
                ),
            ),
        ),
    )

    response = build_extraction_response(report)

    assert response.biomarkers[0].key == "hemoglobin"
    assert response.biomarkers[0].status == "low"
    assert response.biomarkers[0].reference_range.lower_bound == 12.4
    assert response.biomarkers[0].reference_range.upper_bound == 16.2
