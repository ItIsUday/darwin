"""PDF extraction endpoint."""

from __future__ import annotations

from app.core.exceptions import ExtractionPipelineError, InvalidPdfUploadError
from app.schemas.extraction_response import ExtractionResponse
from app.services.report_structuring_service import create_extraction_response
from fastapi import APIRouter, File, HTTPException, UploadFile, status

router = APIRouter()


@router.post(
    "/parse-report",
    response_model=ExtractionResponse,
    status_code=status.HTTP_200_OK,
)
async def parse_report(file: UploadFile = File(...)) -> ExtractionResponse:
    """Validate an uploaded PDF and return a typed extraction response."""
    try:
        return await create_extraction_response(file)
    except InvalidPdfUploadError as exc:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=exc.message,
        ) from exc
    except ExtractionPipelineError as exc:
        raise HTTPException(
            status_code=status.HTTP_422_UNPROCESSABLE_ENTITY,
            detail=exc.message,
        ) from exc
