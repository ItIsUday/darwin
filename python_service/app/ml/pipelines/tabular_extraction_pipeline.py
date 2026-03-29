"""Structured biomarker row extraction pipeline."""

from __future__ import annotations

import json
import re
from dataclasses import dataclass
from typing import Optional

from app.core.exceptions import ModelUnavailableError
from app.ml.loaders.model_loader import load_mlx_json_generator
from app.ml.models.extracted_biomarker_row import ExtractedBiomarkerRow
from app.ml.pipelines.pdf_to_images import PdfPagePayload
from app.ml.postprocessing.merge_pages import merge_extracted_pages
from app.ml.postprocessing.validate_rows import validate_extracted_rows
from app.ml.prompts.extraction_prompt import build_extraction_prompt

_WHITESPACE_ROW_PATTERN = re.compile(
    r"^(?P<name>[A-Za-z][A-Za-z0-9 /()%+-]{1,80}?)\s+"
    r"(?P<value>-?\d+(?:\.\d+)?)\s+"
    r"(?P<unit>[A-Za-z0-9^/%._-]+)\s+"
    r"(?P<range>-?\d+(?:\.\d+)?\s*(?:-|to)\s*-?\d+(?:\.\d+)?)"
    r"(?:\s+(?P<status>[A-Za-z]+))?$",
)


@dataclass(frozen=True)
class ExtractionPipelineResult:
    """Final result emitted by the tabular extraction pipeline."""

    rows: tuple[ExtractedBiomarkerRow, ...]
    processing_status: str
    backend_used: str


def run_tabular_extraction(
    page_payloads: tuple[PdfPagePayload, ...],
    *,
    extraction_backend: str,
    mlx_model_id: str,
) -> ExtractionPipelineResult:
    """Extract structured biomarker rows from page payloads."""
    if not page_payloads:
        return ExtractionPipelineResult(
            rows=(),
            processing_status="no_content_extracted",
            backend_used="empty",
        )

    if extraction_backend == "mlx":
        try:
            page_rows = tuple(
                _extract_rows_with_mlx(payload=payload, mlx_model_id=mlx_model_id)
                for payload in page_payloads
            )
            validated_rows = validate_extracted_rows(merge_extracted_pages(page_rows))
            return ExtractionPipelineResult(
                rows=validated_rows,
                processing_status="parsed_with_mlx",
                backend_used="mlx",
            )
        except ModelUnavailableError:
            pass

    page_rows = tuple(_extract_rows_heuristically(payload) for payload in page_payloads)
    validated_rows = validate_extracted_rows(merge_extracted_pages(page_rows))
    return ExtractionPipelineResult(
        rows=validated_rows,
        processing_status="parsed_with_heuristic",
        backend_used="heuristic",
    )


def _extract_rows_with_mlx(
    *,
    payload: PdfPagePayload,
    mlx_model_id: str,
) -> tuple[ExtractedBiomarkerRow, ...]:
    generator = load_mlx_json_generator(mlx_model_id)
    prompt = build_extraction_prompt(payload.text)
    response_text = generator(prompt)
    return _parse_model_json_rows(response_text=response_text, page_number=payload.page_number)


def _parse_model_json_rows(
    *,
    response_text: str,
    page_number: int,
) -> tuple[ExtractedBiomarkerRow, ...]:
    try:
        payload = json.loads(response_text)
    except json.JSONDecodeError:
        return ()

    biomarkers = payload.get("biomarkers", [])
    if not isinstance(biomarkers, list):
        return ()

    return tuple(
        ExtractedBiomarkerRow(
            name=str(item.get("name", "")).strip(),
            value=_normalize_optional_string(item.get("value")),
            unit=_normalize_optional_string(item.get("unit")),
            reference_range_text=_normalize_optional_string(item.get("reference_range_text")),
            status=_normalize_optional_string(item.get("status")),
            page_number=page_number,
        )
        for item in biomarkers
        if isinstance(item, dict)
    )


def _extract_rows_heuristically(
    payload: PdfPagePayload,
) -> tuple[ExtractedBiomarkerRow, ...]:
    rows = []

    for line in payload.text.splitlines():
        parsed_row = _parse_heuristic_line(line=line, page_number=payload.page_number)
        if parsed_row is not None:
            rows.append(parsed_row)

    return tuple(rows)


def _parse_heuristic_line(
    *,
    line: str,
    page_number: int,
) -> Optional[ExtractedBiomarkerRow]:
    stripped_line = " ".join(line.split())
    if not stripped_line:
        return None

    if "|" in stripped_line:
        segments = tuple(segment.strip() for segment in stripped_line.split("|"))
        if len(segments) < 4:
            return None

        return ExtractedBiomarkerRow(
            name=segments[0],
            value=_normalize_optional_string(segments[1]),
            unit=_normalize_optional_string(segments[2]),
            reference_range_text=_normalize_optional_string(segments[3]),
            status=_normalize_optional_string(segments[4] if len(segments) > 4 else None),
            page_number=page_number,
        )

    match = _WHITESPACE_ROW_PATTERN.match(stripped_line)
    if match is None:
        return None

    return ExtractedBiomarkerRow(
        name=match.group("name").strip(),
        value=_normalize_optional_string(match.group("value")),
        unit=_normalize_optional_string(match.group("unit")),
        reference_range_text=_normalize_optional_string(match.group("range")),
        status=_normalize_optional_string(match.group("status")),
        page_number=page_number,
    )


def _normalize_optional_string(value: object) -> Optional[str]:
    if value is None:
        return None

    normalized = str(value).strip()
    if not normalized or normalized.lower() == "null":
        return None

    return normalized
