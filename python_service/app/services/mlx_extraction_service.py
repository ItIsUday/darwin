"""High-level lab report extraction service."""

from __future__ import annotations

from app.core.config import Settings
from app.domain.models.lab_report import BiomarkerResult, ReferenceRange, UploadMetadata
from app.domain.transformers.build_response_payload import PARSER_VERSION, build_lab_report
from app.domain.transformers.normalize_biomarkers import normalize_biomarker_name
from app.domain.transformers.parse_reference_ranges import parse_reference_range_bounds
from app.ml.pipelines.document_ocr_pipeline import extract_text_pages
from app.ml.pipelines.pdf_to_images import build_page_payloads
from app.ml.pipelines.tabular_extraction_pipeline import run_tabular_extraction
from app.utils.file_hashing import build_sha256_digest


def extract_lab_report(
    *,
    upload: UploadMetadata,
    pdf_bytes: bytes,
    settings: Settings,
):
    """Run the configured extraction pipeline and return an immutable lab report."""
    text_pages = extract_text_pages(pdf_bytes)
    page_payloads = build_page_payloads(text_pages)
    pipeline_result = run_tabular_extraction(
        page_payloads,
        extraction_backend=settings.extraction_backend,
        mlx_model_id=settings.mlx_model_id,
    )

    biomarkers = tuple(
        _build_biomarker_result(row)
        for row in pipeline_result.rows
    )
    report_id = f"report::{build_sha256_digest(pdf_bytes)[:16]}"

    return build_lab_report(
        report_id=report_id,
        upload=upload,
        biomarkers=biomarkers,
        processing_status=pipeline_result.processing_status,
        parser_version=PARSER_VERSION,
    )


def _build_biomarker_result(row) -> BiomarkerResult:
    normalized_name = normalize_biomarker_name(row.name)
    lower_bound, upper_bound = parse_reference_range_bounds(row.reference_range_text)

    return BiomarkerResult(
        key=normalized_name.key,
        name=normalized_name.display_name,
        value=row.value,
        unit=row.unit,
        status=row.status,
        reference_range=ReferenceRange(
            raw_text=row.reference_range_text,
            source="report",
            lower_bound=lower_bound,
            upper_bound=upper_bound,
        ),
    )
