"""Tests for numeric coercion helpers."""

from __future__ import annotations

from app.ml.postprocessing.coerce_types import coerce_optional_float


def test_coerce_optional_float_extracts_numeric_content() -> None:
    assert coerce_optional_float("12.8") == 12.8
    assert coerce_optional_float("<150") == 150.0


def test_coerce_optional_float_returns_none_when_missing() -> None:
    assert coerce_optional_float(None) is None
    assert coerce_optional_float("not available") is None
