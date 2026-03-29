"""Biomarker-oriented API schemas."""

from __future__ import annotations

from typing import Optional

from pydantic import BaseModel, ConfigDict


class ReferenceRangeResponse(BaseModel):
    """Reference range details for an extracted biomarker."""

    model_config = ConfigDict(frozen=True)

    raw_text: Optional[str] = None
    source: str


class BiomarkerResultResponse(BaseModel):
    """Typed representation of a single biomarker row."""

    model_config = ConfigDict(frozen=True)

    name: str
    value: Optional[str] = None
    unit: Optional[str] = None
    reference_range: ReferenceRangeResponse
