"""Schema validation tests for extraction payloads."""

from __future__ import annotations

from app.schemas.extraction_response import ExtractionResponse


def test_extraction_response_defaults_biomarkers_to_empty_list() -> None:
    payload = ExtractionResponse.model_validate(
        {
            "report": {
                "report_id": "placeholder::cbc.pdf",
                "parser_version": "phase-2-placeholder",
                "processing_status": "placeholder",
                "upload": {
                    "filename": "cbc.pdf",
                    "content_type": "application/pdf",
                    "size_bytes": 128,
                },
            },
        }
    )

    assert payload.biomarkers == []
