"""Schema placeholders for future extraction request expansion."""

from __future__ import annotations

from pydantic import BaseModel, ConfigDict


class UploadMetadataResponse(BaseModel):
    """Metadata about the uploaded PDF seen by the local service."""

    model_config = ConfigDict(frozen=True)

    filename: str
    content_type: str
    size_bytes: int
