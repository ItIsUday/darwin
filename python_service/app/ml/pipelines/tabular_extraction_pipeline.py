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
_PARSEABLE_PAGE_HEADER = "Test Results Units Biological Reference"
_RESULT_VALUE_TOKEN_PATTERN = re.compile(r"^(?:<|>|<=|>=)?-?\d")
_TRAILING_COMPARATOR_REFERENCE_PATTERN = re.compile(
    r"(?P<reference>(?:<|>|<=|>=)\s*-?\d+(?:\.\d+)?)$",
    re.IGNORECASE,
)
_TRAILING_NUMERIC_RANGE_REFERENCE_PATTERN = re.compile(
    r"(?P<low>-?\d+(?:\.\d+)?)\s*(?:-|to|\s)\s*(?P<high>-?\d+(?:\.\d+)?)$",
    re.IGNORECASE,
)
_TRAILING_LABELED_REFERENCE_PATTERN = re.compile(
    r"(?P<reference>[A-Za-z][A-Za-z /(),%+-]+:\s*(?:<|>|<=|>=)?\s*-?\d+(?:\.\d+)?"
    r"(?:\s*(?:-|to|\s)\s*-?\d+(?:\.\d+)?)?)$",
    re.IGNORECASE,
)
_TRAILING_CATEGORICAL_REFERENCE_PATTERN = re.compile(
    r"(?P<reference>Pale yellow|Negative|Nil|Normal|Absent|Clear|Occasional)$",
    re.IGNORECASE,
)
_REFERENCE_LINE_RANGE_PATTERN = re.compile(
    r"^(?:(?P<label>[A-Za-z][A-Za-z /(),%+-]+:\s*))?"
    r"(?P<low>-?\d+(?:\.\d+)?)\s+(?P<high>-?\d+(?:\.\d+)?)$",
    re.IGNORECASE,
)
_SECTION_LINE_PATTERN = re.compile(r"^[A-Z][A-Za-z0-9 /(),%+-]+(?:Serum|Urine|Plasma|EDTA)$")
_METHOD_KEYWORDS = (
    "calculated",
    "method",
    "cytometry",
    "photometry",
    "spectrophotometry",
    "chromatography",
    "hplc",
    "assay",
    "ise",
    "manual",
    "microscopy",
    "technology",
    "urease",
    "uricase",
    "arsenazo",
    "biuret",
    "formation",
    "substrate",
    "kinetic",
    "diazo",
    "enzyme",
    "oxidase",
    "peroxidase",
    "impedance",
    "indicator",
    "coupling",
    "dipstick",
    "sensor",
    "direct",
    "reflectance",
    "bromo",
    "capillary",
    "fluoride",
    "aminohydrolase",
    "chemiluminescent",
    "esterase",
    "phosphomolybdate",
    "pyridoxal",
    "twopoint-rate-creatinine",
    "sls",
    "double",
    "griess",
    "szaz",
)
_CATEGORICAL_VALUE_PREFIXES = (
    "Pale yellow",
    "Present 2+",
    "Present 2",
    "Present",
    "Negative",
    "Nil",
    "Normal",
    "Absent",
    "Clear",
    "Occasional",
)
_CATEGORICAL_FIRST_TOKENS = {
    prefix.lower().split()[0] for prefix in _CATEGORICAL_VALUE_PREFIXES
}
_PIPE_STRUCTURED_VALUE_WORDS = {
    "low",
    "high",
    "normal",
    "negative",
    "nil",
    "present",
    "absent",
    "clear",
    "occasional",
    "positive",
    "reactive",
    "non-reactive",
}
_REFERENCE_CONTINUATION_PREFIXES = (
    "normal:",
    "pre-diabetes:",
    "diabetes:",
    "deficient:",
    "insufficient:",
    "sufficient:",
    "potential toxicity:",
    "mild decrease:",
    "mild moderate decrease:",
    "severe decrease:",
    "end stage kidney disease:",
    "beta thalassemia trait:",
    "iron deficiency anaemia:",
    "1st trimester",
    "2nd trimester",
    "3rd trimester",
)
_IGNORED_LINE_PREFIXES = (
    "page ",
    "orchard healthcare",
    "www.orangehealth",
    "# ",
    "collected:",
    "received:",
    "reported:",
    "ref. by:",
    "partner:-",
    "approved by",
    "reviewed by",
)
_IGNORED_LINE_EXACT = {
    "test results units biological reference",
    "biochemistry",
    "haematology",
    "immunology",
    "clinical pathology",
    "differential count",
    "electrolytes",
    "urine, physical examination",
    "urine, chemical examination",
    "urine, microscopic examination",
    "clinical significance:",
    "references:",
}
_IGNORED_LINE_CONTAINS = (
    "patient id:",
    "report ref. id:",
    "conditions of laboratory testing",
)
_STOP_NAME_PREFIXES = (
    "high ",
    "low ",
    "increased ",
    "decreased ",
    "factors ",
    "references",
    "remarks ",
    "clinical significance",
    "name of test",
    "the reference interval",
    "mean blood glucose is average",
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
    normalized_lines = _normalize_heuristic_lines(payload.text)
    if _PARSEABLE_PAGE_HEADER not in payload.text:
        return tuple(
            parsed_row
            for line in normalized_lines
            for parsed_row in (_parse_heuristic_line(line=line, page_number=payload.page_number),)
            if parsed_row is not None
        )

    rows = []
    context_lines: list[str] = []
    line_index = 0

    while line_index < len(normalized_lines):
        line = normalized_lines[line_index]

        if _is_ignored_heuristic_line(line):
            line_index += 1
            continue

        if _is_reference_continuation_line(line):
            line_index += 1
            continue

        if _is_result_line(line):
            parsed_row, next_index = _build_row_from_context(
                lines=normalized_lines,
                line_index=line_index,
                context_lines=tuple(context_lines),
                page_number=payload.page_number,
            )
            if parsed_row is not None:
                rows.append(parsed_row)
                context_lines = []
                line_index = next_index
                continue

        if _should_keep_line_in_context(line):
            context_lines.append(line)
            context_lines = context_lines[-4:]
        else:
            context_lines = []

        line_index += 1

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

        value = _normalize_optional_string(segments[1])
        reference_range_text = _normalize_optional_string(segments[3])
        if not _looks_like_structured_pipe_field(value) and not _looks_like_structured_pipe_field(
            reference_range_text,
        ):
            return None

        return ExtractedBiomarkerRow(
            name=segments[0],
            value=value,
            unit=_normalize_optional_string(segments[2]),
            reference_range_text=reference_range_text,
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


def _normalize_heuristic_lines(text: str) -> tuple[str, ...]:
    return tuple(
        normalized
        for normalized in (
            " ".join(line.replace("\x00", " ").split()) for line in text.splitlines()
        )
        if normalized
    )


def _is_ignored_heuristic_line(line: str) -> bool:
    normalized = line.strip()
    lowered = normalized.lower()

    if not normalized:
        return True

    if lowered in _IGNORED_LINE_EXACT:
        return True

    if any(lowered.startswith(prefix) for prefix in _IGNORED_LINE_PREFIXES):
        return True

    if any(fragment in lowered for fragment in _IGNORED_LINE_CONTAINS):
        return True

    if lowered.endswith("pathologist"):
        return True

    if _SECTION_LINE_PATTERN.fullmatch(normalized):
        return True

    return False


def _is_method_line(line: str) -> bool:
    lowered = line.lower()
    return any(keyword in lowered for keyword in _METHOD_KEYWORDS)


def _is_reference_continuation_line(line: str) -> bool:
    lowered = line.lower()

    if any(lowered.startswith(prefix) for prefix in _REFERENCE_CONTINUATION_PREFIXES):
        return True

    return _REFERENCE_LINE_RANGE_PATTERN.fullmatch(line) is not None


def _is_result_line(line: str) -> bool:
    lowered = line.lower()

    if any(lowered.startswith(prefix) for prefix in _REFERENCE_CONTINUATION_PREFIXES):
        return False

    first_token = lowered.split()[0] if lowered.split() else ""
    if first_token in _CATEGORICAL_FIRST_TOKENS:
        return True

    if _RESULT_VALUE_TOKEN_PATTERN.match(line):
        return True

    return _is_method_line(line)


def _should_keep_line_in_context(line: str) -> bool:
    if _is_ignored_heuristic_line(line):
        return False

    if _is_reference_continuation_line(line):
        return False

    if len(line) > 100:
        return False

    if "." in line or ";" in line:
        return False

    return True


def _build_row_from_context(
    *,
    lines: tuple[str, ...],
    line_index: int,
    context_lines: tuple[str, ...],
    page_number: int,
) -> tuple[Optional[ExtractedBiomarkerRow], int]:
    candidate_name = _build_candidate_name(context_lines)
    if candidate_name is None:
        return None, line_index + 1

    parsed_value = _parse_measurement_line(lines[line_index])
    if parsed_value is None:
        return None, line_index + 1

    value, unit, inline_reference = parsed_value
    reference_parts = [inline_reference] if inline_reference is not None else []
    next_index = line_index + 1

    while next_index < len(lines) and _is_reference_continuation_line(lines[next_index]):
        reference_parts.append(_normalize_reference_text(lines[next_index]))
        next_index += 1

    return (
        ExtractedBiomarkerRow(
            name=candidate_name,
            value=value,
            unit=unit,
            reference_range_text=_normalize_optional_string(" ".join(reference_parts)),
            status=None,
            page_number=page_number,
        ),
        next_index,
    )


def _build_candidate_name(context_lines: tuple[str, ...]) -> Optional[str]:
    name_parts = []
    previous_line_was_method = False

    for line in context_lines:
        if _is_ignored_heuristic_line(line):
            previous_line_was_method = False
            continue

        if _is_method_line(line):
            previous_line_was_method = True
            continue

        if previous_line_was_method and _looks_like_method_continuation_line(line):
            continue

        previous_line_was_method = False
        name_parts.append(line)

    if not name_parts:
        fallback_lines = tuple(
            line
            for line in context_lines
            if not _is_ignored_heuristic_line(line)
            and not any(character.isdigit() for character in line)
        )
        if len(fallback_lines) == 1:
            name_parts = [fallback_lines[0]]

    candidate_name = " ".join(name_parts).strip()
    lowered = candidate_name.lower()

    if not candidate_name:
        return None

    if len(candidate_name) > 120 or len(candidate_name.split()) > 14:
        return None

    if any(lowered.startswith(prefix) for prefix in _STOP_NAME_PREFIXES):
        return None

    if "." in candidate_name or ";" in candidate_name:
        return None

    return candidate_name


def _looks_like_method_continuation_line(line: str) -> bool:
    return len(line.split()) <= 5 or any(character.isdigit() for character in line)


def _parse_measurement_line(
    line: str,
) -> Optional[tuple[str, Optional[str], Optional[str]]]:
    tokens = line.split()
    value_start_index = _find_measurement_start_index(tokens)
    if value_start_index is None:
        return None

    measurement_segment = " ".join(tokens[value_start_index:])
    value_segment, inline_reference = _extract_reference_suffix(measurement_segment)
    value, unit = _parse_value_and_unit_segment(value_segment)
    if value is None:
        return None

    return value, unit, inline_reference


def _find_measurement_start_index(tokens: list[str]) -> Optional[int]:
    for index, token in enumerate(tokens):
        if _RESULT_VALUE_TOKEN_PATTERN.match(token):
            return index

        if token.lower() in _CATEGORICAL_FIRST_TOKENS:
            return index

    return None


def _extract_reference_suffix(measurement_segment: str) -> tuple[str, Optional[str]]:
    labeled_reference_match = _TRAILING_LABELED_REFERENCE_PATTERN.search(measurement_segment)
    if labeled_reference_match is not None:
        value_segment = measurement_segment[: labeled_reference_match.start()].strip()
        if value_segment:
            return value_segment, _normalize_reference_text(
                labeled_reference_match.group("reference"),
            )

    comparator_reference_match = _TRAILING_COMPARATOR_REFERENCE_PATTERN.search(
        measurement_segment,
    )
    if comparator_reference_match is not None:
        value_segment = measurement_segment[: comparator_reference_match.start()].strip()
        if value_segment:
            return value_segment, _normalize_reference_text(
                comparator_reference_match.group("reference"),
            )

    numeric_range_match = _TRAILING_NUMERIC_RANGE_REFERENCE_PATTERN.search(measurement_segment)
    if numeric_range_match is not None:
        value_segment = measurement_segment[: numeric_range_match.start()].strip()
        if value_segment:
            return value_segment, _normalize_reference_text(
                f"{numeric_range_match.group('low')} {numeric_range_match.group('high')}",
            )

    categorical_reference_match = _TRAILING_CATEGORICAL_REFERENCE_PATTERN.search(
        measurement_segment,
    )
    if categorical_reference_match is not None:
        value_segment = measurement_segment[: categorical_reference_match.start()].strip()
        if value_segment:
            return value_segment, _normalize_reference_text(
                categorical_reference_match.group("reference"),
            )

    trailing_numeric_match = re.search(r"(?P<reference>-?\d+(?:\.\d+)?)$", measurement_segment)
    if trailing_numeric_match is not None:
        value_segment = measurement_segment[: trailing_numeric_match.start()].strip()
        if _looks_like_value_and_unit_segment(value_segment):
            return value_segment, trailing_numeric_match.group("reference")

    return measurement_segment, None


def _looks_like_value_and_unit_segment(segment: str) -> bool:
    tokens = segment.split()
    if len(tokens) < 2:
        return False

    return _RESULT_VALUE_TOKEN_PATTERN.match(tokens[0]) is not None and any(
        any(character.isalpha() for character in token) or "/" in token or "%" in token
        for token in tokens[1:]
    )


def _parse_value_and_unit_segment(segment: str) -> tuple[Optional[str], Optional[str]]:
    normalized_segment = segment.strip()
    if not normalized_segment:
        return None, None

    for prefix in _CATEGORICAL_VALUE_PREFIXES:
        if normalized_segment.lower().startswith(prefix.lower()):
            remainder = normalized_segment[len(prefix) :].strip()
            return prefix, remainder or None

    tokens = normalized_segment.split()
    if not tokens or _RESULT_VALUE_TOKEN_PATTERN.match(tokens[0]) is None:
        return None, None

    if (
        len(tokens) >= 3
        and _RESULT_VALUE_TOKEN_PATTERN.match(tokens[1]) is not None
        and _looks_like_unit_token(tokens[2])
    ):
        return f"{tokens[0]} - {tokens[1]}", " ".join(tokens[2:]) or None

    return tokens[0], " ".join(tokens[1:]) or None


def _looks_like_unit_token(token: str) -> bool:
    return any(character.isalpha() for character in token) or "/" in token or "%" in token


def _normalize_reference_text(reference_text: str) -> str:
    normalized = " ".join(reference_text.split())
    labeled_range_match = _REFERENCE_LINE_RANGE_PATTERN.fullmatch(normalized)
    if labeled_range_match is not None:
        label = (labeled_range_match.group("label") or "").strip()
        low = labeled_range_match.group("low")
        high = labeled_range_match.group("high")
        if label:
            return f"{label} {low} - {high}"
        return f"{low} - {high}"

    standalone_range_match = _TRAILING_NUMERIC_RANGE_REFERENCE_PATTERN.fullmatch(normalized)
    if standalone_range_match is not None:
        return (
            f"{standalone_range_match.group('low')} - "
            f"{standalone_range_match.group('high')}"
        )

    return normalized


def _looks_like_structured_pipe_field(value: Optional[str]) -> bool:
    if value is None:
        return False

    lowered = value.lower()
    if any(character.isdigit() for character in lowered):
        return True

    return lowered in _PIPE_STRUCTURED_VALUE_WORDS
