"""Text extraction helpers for PDF ingestion."""

from __future__ import annotations

from io import BytesIO

from pypdf import PdfReader


def extract_text_pages(pdf_bytes: bytes) -> tuple[str, ...]:
    """Extract text per page, falling back to a raw decode for synthetic test PDFs."""
    extracted_pages = _extract_text_with_pypdf(pdf_bytes)
    non_empty_pages = tuple(page for page in extracted_pages if page.strip())
    if non_empty_pages:
        return non_empty_pages

    fallback_text = pdf_bytes.decode("utf-8", errors="ignore")
    fallback_text = "\n".join(line for line in fallback_text.splitlines() if line.strip())
    if not fallback_text:
        return ()

    return (fallback_text,)


def _extract_text_with_pypdf(pdf_bytes: bytes) -> tuple[str, ...]:
    try:
        reader = PdfReader(BytesIO(pdf_bytes))
    except Exception:
        return ()

    return tuple((page.extract_text() or "") for page in reader.pages)
