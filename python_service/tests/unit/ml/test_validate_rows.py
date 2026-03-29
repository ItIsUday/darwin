"""Tests for row validation helpers."""

from __future__ import annotations

from app.ml.models.extracted_biomarker_row import ExtractedBiomarkerRow
from app.ml.postprocessing.validate_rows import validate_extracted_rows


def test_validate_extracted_rows_filters_blank_and_duplicate_rows() -> None:
    rows = (
        ExtractedBiomarkerRow(
            name="Hemoglobin",
            value="12.8",
            unit="g/dL",
            reference_range_text="12.4 - 16.2",
            status="low",
            page_number=1,
        ),
        ExtractedBiomarkerRow(
            name="Hemoglobin",
            value="12.8",
            unit="g/dL",
            reference_range_text="12.4 - 16.2",
            status="low",
            page_number=1,
        ),
        ExtractedBiomarkerRow(
            name=" ",
            value=None,
            unit=None,
            reference_range_text=None,
            status=None,
            page_number=1,
        ),
    )

    validated = validate_extracted_rows(rows)

    assert len(validated) == 1
    assert validated[0].name == "Hemoglobin"
