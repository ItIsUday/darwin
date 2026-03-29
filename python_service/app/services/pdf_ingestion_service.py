"""Helpers for validating uploaded PDF files."""

from __future__ import annotations

from fastapi import UploadFile

from app.core.exceptions import InvalidPdfUploadError
from app.domain.models.lab_report import UploadMetadata

ALLOWED_PDF_CONTENT_TYPES = {
    "application/pdf",
    "application/x-pdf",
}


async def read_validated_pdf_upload(upload_file: UploadFile) -> tuple[UploadMetadata, bytes]:
    """Read the upload once, validate it, and return immutable metadata plus bytes."""
    file_bytes = await upload_file.read()
    await upload_file.seek(0)

    filename = upload_file.filename or "unknown.pdf"
    content_type = upload_file.content_type or "application/octet-stream"

    if not filename.lower().endswith(".pdf"):
        raise InvalidPdfUploadError("Uploaded file must be a PDF and use a .pdf filename.")

    if content_type not in ALLOWED_PDF_CONTENT_TYPES:
        raise InvalidPdfUploadError("Uploaded file must declare a PDF content type.")

    if not file_bytes.startswith(b"%PDF"):
        raise InvalidPdfUploadError("Uploaded file does not appear to be a valid PDF binary.")

    return (
        UploadMetadata(
            filename=filename,
            content_type=content_type,
            size_bytes=len(file_bytes),
        ),
        file_bytes,
    )


async def validate_pdf_upload(upload_file: UploadFile) -> UploadMetadata:
    """Read and validate an upload when only metadata is needed."""
    metadata, _ = await read_validated_pdf_upload(upload_file)
    return metadata
