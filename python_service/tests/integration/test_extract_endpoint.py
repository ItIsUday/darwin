"""Integration coverage for the extraction endpoint."""

from __future__ import annotations

from fastapi.testclient import TestClient


def test_extract_endpoint_returns_parsed_payload_for_valid_pdf(client: TestClient) -> None:
    response = client.post(
        "/api/v1/extraction/parse-report",
        files={
            "file": (
                "report.pdf",
                (
                    b"%PDF-1.7\n"
                    b"Hemoglobin | 12.8 | g/dL | 12.4 - 16.2 | low\n"
                    b"WBC | 6.1 | 10^3/uL | 4.0 - 11.0 | normal\n"
                ),
                "application/pdf",
            ),
        },
    )

    assert response.status_code == 200
    payload = response.json()
    assert payload["report"]["processing_status"] == "parsed_with_heuristic"
    assert payload["report"]["upload"]["filename"] == "report.pdf"
    assert len(payload["biomarkers"]) == 2
    assert payload["biomarkers"][0]["key"] == "hemoglobin"
    assert payload["biomarkers"][0]["reference_range"]["lower_bound"] == 12.4


def test_extract_endpoint_rejects_non_pdf_uploads(client: TestClient) -> None:
    response = client.post(
        "/api/v1/extraction/parse-report",
        files={"file": ("report.txt", b"plain text", "text/plain")},
    )

    assert response.status_code == 400
    assert "PDF" in response.json()["detail"]
