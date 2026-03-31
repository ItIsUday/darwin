# app/

The service code is organized into:

- `api/`: FastAPI routers and endpoint composition
- `core/`: configuration, logging, and exception types
- `schemas/`: strictly typed request and response models
- `services/`: orchestration services
- `domain/`: domain models and pure transformers
- `ml/`: MLX model loading, pipeline steps, prompts, and post-processing
- `utils/`: small reusable helpers that do not belong in domain logic

## Current Runtime Flow

1. `api/v1/endpoints/extraction.py` accepts the upload
2. `services/report_structuring_service.py` validates and orchestrates extraction
3. `services/mlx_extraction_service.py` builds the typed domain report
4. `ml/pipelines/document_ocr_pipeline.py` extracts page text
5. `ml/pipelines/tabular_extraction_pipeline.py` parses biomarker rows
6. domain transformers normalize names and parse ranges into the API contract
