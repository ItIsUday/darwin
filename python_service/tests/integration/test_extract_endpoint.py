"""Integration coverage for the extraction endpoint."""

from __future__ import annotations

from fastapi.testclient import TestClient


def test_extract_endpoint_returns_placeholder_payload_for_valid_pdf(client: TestClient) -> None:
    response = client.post(
        "/api/v1/extraction/parse-report",
        files={"file": ("report.pdf", b"%PDF-1.7\nfake body", "application/pdf")},
    )

    assert response.status_code == 200
    payload = response.json()
    assert payload["report"]["processing_status"] == "placeholder"
    assert payload["report"]["upload"]["filename"] == "report.pdf"
    assert payload["biomarkers"] == []


def test_extract_endpoint_rejects_non_pdf_uploads(client: TestClient) -> None:
    response = client.post(
        "/api/v1/extraction/parse-report",
        files={"file": ("report.txt", b"plain text", "text/plain")},
    )

    assert response.status_code == 400
    assert "PDF" in response.json()["detail"]
