"""Page payload helpers standing in for future image-based document processing."""

from __future__ import annotations

from collections.abc import Iterable
from dataclasses import dataclass


@dataclass(frozen=True)
class PdfPagePayload:
    """A single extracted page payload prepared for downstream parsing."""

    page_number: int
    text: str


def build_page_payloads(text_pages: Iterable[str]) -> tuple[PdfPagePayload, ...]:
    """Convert raw page text into typed page payloads."""
    return tuple(
        PdfPagePayload(page_number=index + 1, text=page_text)
        for index, page_text in enumerate(text_pages)
        if page_text.strip()
    )
