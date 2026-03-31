"""Tests for heuristic tabular extraction on multi-line lab report layouts."""

from __future__ import annotations

from app.ml.pipelines.pdf_to_images import PdfPagePayload
from app.ml.pipelines.tabular_extraction_pipeline import run_tabular_extraction


def test_run_tabular_extraction_parses_multiline_biomarker_rows() -> None:
    page_payloads = (
        PdfPagePayload(
            page_number=1,
            text=(
                "Page 2/17\n"
                "Test Results Units Biological Reference\n"
                "BIOCHEMISTRY\n"
                "Glycosylated Haemoglobin HbA1c Whole Blood EDTA\n"
                "Glycated Hemoglobin HbA1C\n"
                "High-Performance Liquid Chromatography\n"
                "HPLC\n"
                "5.0 %\n"
                "Normal: < 5.7\n"
                "Pre-Diabetes: 5.7 6.4\n"
                "Diabetes: 6.5\n"
                "Mean Blood Glucose\n"
                "Calculated 97 mg/dL < 117\n"
                "Lipid Profile Serum\n"
                "Cholesterol, Total\n"
                "Cholesterol Esterase/Cholesterol\n"
                "Oxidase/Peroxidase\n"
                "152 mg/dL < 200\n"
            ),
        ),
        PdfPagePayload(
            page_number=2,
            text=(
                "Page 6/17\n"
                "Test Results Units Biological Reference\n"
                "Kidney Function Test with Electrolytes KFT / RFT Serum\n"
                "Creatinine\n"
                "Twopoint-Rate-Creatinine Aminohydrolase 0.6 mg/dL 0.52 1.04\n"
                "Leucocyte Esterase\n"
                "Granulocyte Esterase Method Present 2 Negative\n"
            ),
        ),
        PdfPagePayload(
            page_number=3,
            text=(
                "Medically designed checkups only at Orange Health Labs\n"
                "Allergy Checkups | Hormonal Health | Cancer Screening | Heart Health Markers\n"
            ),
        ),
    )

    result = run_tabular_extraction(
        page_payloads,
        extraction_backend="heuristic",
        mlx_model_id="unused",
    )

    assert result.processing_status == "parsed_with_heuristic"
    assert [row.name for row in result.rows] == [
        "Glycated Hemoglobin HbA1C",
        "Mean Blood Glucose",
        "Cholesterol, Total",
        "Creatinine",
        "Leucocyte Esterase",
    ]
    assert result.rows[0].reference_range_text == (
        "Normal: < 5.7 Pre-Diabetes: 5.7 - 6.4 Diabetes: 6.5"
    )
    assert result.rows[1].value == "97"
    assert result.rows[1].unit == "mg/dL"
    assert result.rows[2].reference_range_text == "< 200"
    assert result.rows[3].reference_range_text == "0.52 - 1.04"
    assert result.rows[4].value == "Present 2"
    assert result.rows[4].reference_range_text == "Negative"


def test_run_tabular_extraction_skips_pages_without_lab_table_header() -> None:
    result = run_tabular_extraction(
        (
            PdfPagePayload(
                page_number=18,
                text=(
                    "Medically designed checkups only at Orange Health Labs\n"
                    "Allergy Checkups | Hormonal Health | Cancer Screening | Heart Health Markers\n"
                ),
            ),
        ),
        extraction_backend="heuristic",
        mlx_model_id="unused",
    )

    assert result.rows == ()
