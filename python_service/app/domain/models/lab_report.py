"""Immutable domain models for extraction results."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Optional


@dataclass(frozen=True)
class UploadMetadata:
    """Metadata captured from the uploaded PDF."""

    filename: str
    content_type: str
    size_bytes: int


@dataclass(frozen=True)
class ReferenceRange:
    """Reference range information for a biomarker."""

    raw_text: Optional[str]
    source: str
    lower_bound: Optional[float] = None
    upper_bound: Optional[float] = None


@dataclass(frozen=True)
class BiomarkerResult:
    """A single biomarker row extracted from a report."""

    key: str
    name: str
    value: Optional[str]
    unit: Optional[str]
    status: Optional[str]
    reference_range: ReferenceRange


@dataclass(frozen=True)
class LabReport:
    """Structured report payload shared between service and API layers."""

    report_id: str
    parser_version: str
    processing_status: str
    upload: UploadMetadata
    biomarkers: tuple[BiomarkerResult, ...]
