"""Custom exceptions for request validation and orchestration."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class InvalidPdfUploadError(Exception):
    """Raised when an uploaded file is missing required PDF characteristics."""

    message: str
