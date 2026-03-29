"""Prompt helpers for MLX document extraction."""

from __future__ import annotations


def build_extraction_prompt(page_text: str) -> str:
    """Create a JSON-only extraction prompt for a document-understanding model."""
    return (
        "You extract biomarker rows from blood-report text. "
        "Return strict JSON with a top-level 'biomarkers' array. "
        "Each biomarker item must include: name, value, unit, reference_range_text, status. "
        "Use null for missing fields.\n\n"
        f"Document page text:\n{page_text}"
    )
