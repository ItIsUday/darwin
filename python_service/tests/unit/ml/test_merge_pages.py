"""Tests for merging page-level extraction results."""

from __future__ import annotations

from app.ml.models.extracted_biomarker_row import ExtractedBiomarkerRow
from app.ml.postprocessing.merge_pages import merge_extracted_pages


def test_merge_extracted_pages_flattens_rows_in_order() -> None:
    merged = merge_extracted_pages(
        (
            (
                ExtractedBiomarkerRow(
                    name="Hemoglobin",
                    value="12.8",
                    unit="g/dL",
                    reference_range_text="12.4 - 16.2",
                    status="low",
                    page_number=1,
                ),
            ),
            (
                ExtractedBiomarkerRow(
                    name="WBC",
                    value="6.1",
                    unit="10^3/uL",
                    reference_range_text="4.0 - 11.0",
                    status="normal",
                    page_number=2,
                ),
            ),
        ),
    )

    assert tuple(row.name for row in merged) == ("Hemoglobin", "WBC")
