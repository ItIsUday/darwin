"""Typed intermediate rows produced by the extraction pipeline."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Optional


@dataclass(frozen=True)
class ExtractedBiomarkerRow:
    """A normalized row emitted before domain-model conversion."""

    name: str
    value: Optional[str]
    unit: Optional[str]
    reference_range_text: Optional[str]
    status: Optional[str]
    page_number: int
