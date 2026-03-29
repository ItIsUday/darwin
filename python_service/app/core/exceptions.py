"""Custom exceptions for request validation and orchestration."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class InvalidPdfUploadError(Exception):
    """Raised when an uploaded file is missing required PDF characteristics."""

    message: str


@dataclass(frozen=True)
class ExtractionPipelineError(Exception):
    """Raised when report extraction cannot produce a typed payload."""

    message: str


@dataclass(frozen=True)
class ModelUnavailableError(Exception):
    """Raised when the configured MLX runtime is not installed or usable."""

    message: str
