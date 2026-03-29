"""Pure validation helpers for extracted biomarker rows."""

from __future__ import annotations

from collections.abc import Iterable

from app.ml.models.extracted_biomarker_row import ExtractedBiomarkerRow


def validate_extracted_rows(
    rows: Iterable[ExtractedBiomarkerRow],
) -> tuple[ExtractedBiomarkerRow, ...]:
    """Filter unusable rows and deduplicate obvious repeats."""
    deduped_rows = []
    seen = set()

    for row in rows:
        name = row.name.strip()
        if not name:
            continue

        has_meaningful_value = bool((row.value or "").strip()) or bool(
            (row.reference_range_text or "").strip(),
        )
        if not has_meaningful_value:
            continue

        fingerprint = (
            name.lower(),
            (row.value or "").strip(),
            (row.unit or "").strip().lower(),
            (row.reference_range_text or "").strip(),
            row.page_number,
        )
        if fingerprint in seen:
            continue

        seen.add(fingerprint)
        deduped_rows.append(row)

    return tuple(deduped_rows)
