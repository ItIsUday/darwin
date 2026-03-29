"""Tests for biomarker normalization helpers."""

from __future__ import annotations

from app.domain.transformers.normalize_biomarkers import normalize_biomarker_name


def test_normalize_biomarker_name_maps_known_aliases() -> None:
    normalized = normalize_biomarker_name("Hb")

    assert normalized.key == "hemoglobin"
    assert normalized.display_name == "Hemoglobin"


def test_normalize_biomarker_name_falls_back_to_slugified_key() -> None:
    normalized = normalize_biomarker_name("Absolute Neutrophil Count")

    assert normalized.key == "absolute_neutrophil_count"
    assert normalized.display_name == "Absolute Neutrophil Count"
