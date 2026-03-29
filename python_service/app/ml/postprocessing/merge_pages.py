"""Pure helpers for flattening page-level extraction results."""

from __future__ import annotations

from collections.abc import Iterable

from app.ml.models.extracted_biomarker_row import ExtractedBiomarkerRow


def merge_extracted_pages(
    pages: Iterable[Iterable[ExtractedBiomarkerRow]],
) -> tuple[ExtractedBiomarkerRow, ...]:
    """Flatten page-level row groups into a single immutable sequence."""
    return tuple(row for page in pages for row in page)
