"""Tests for reference range parsing helpers."""

from __future__ import annotations

from app.domain.transformers.parse_reference_ranges import parse_reference_range_bounds


def test_parse_reference_range_bounds_returns_numeric_bounds() -> None:
    assert parse_reference_range_bounds("12.4 - 16.2") == (12.4, 16.2)


def test_parse_reference_range_bounds_returns_none_for_missing_range() -> None:
    assert parse_reference_range_bounds(None) == (None, None)
    assert parse_reference_range_bounds("normal") == (None, None)
