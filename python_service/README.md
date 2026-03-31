# Python Service

This directory contains the local FastAPI microservice for PDF blood report extraction.

## Architectural Rules

- API framework: FastAPI
- Tooling: `uv`
- Linting/formatting target: `ruff`
- ML runtime target: Apple MLX
- Data transformations: pure functions only; never mutate input lists or dictionaries in place
- Testing priority: pure transformations, response schemas, and API endpoints

## Current Status

- FastAPI app is implemented and runnable
- extraction endpoints return typed report and biomarker payloads
- default parsing backend is heuristic
- MLX hooks exist, but the heuristic parser is currently the practical path
- the parser recently gained support for multi-line biomarker rows seen in real Orange Health reports

## Run

```bash
uv run uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Docs:

- [http://127.0.0.1:8000/api/v1/docs](http://127.0.0.1:8000/api/v1/docs)

## Verify

```bash
uv run ruff check .
uv run pytest
```

## Important Notes

- valid PDF bytes sent as `application/octet-stream` are accepted
- localhost browser clients are allowed through the configured CORS regex
- extraction quality is improving but still heuristic-first; do not describe it as clinically robust

## Next Work

- add stronger MLX-backed extraction
- improve biomarker key normalization and deduplication
- expand regression coverage with more real vendor layouts
