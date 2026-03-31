# Darwin

Darwin is a local-first health report tracker split into two local components:

- `mobile_app/`: a Flutter app for importing, storing, and visualizing biomarker history
- `python_service/`: a FastAPI microservice that parses PDF lab reports into typed JSON

This repository is no longer just a scaffold. As of March 31, 2026, the project has a working Flutter MVP, a local Python extraction service, and an end-to-end PDF import flow on the active integration branch.

## Current Status

- `main` is still the minimal project bootstrap at commit `df92ef7`
- the most complete app branch is `feature/flutter-python-pdf-integration`
- the Flutter app can:
  - store reports locally in SQLite
  - render dashboard trends and report detail screens
  - show per-biomarker reference-range rails
  - pick a PDF and send it to the local Python service
- the Python service can:
  - accept multipart PDF uploads
  - validate PDF headers and content types
  - parse many real-world multi-line lab rows with the heuristic extraction pipeline
  - return typed biomarker payloads to Flutter

## Branch Map

- `feature/init-project-structure`
  - initial repo structure and docs
- `feature/python-fastapi-uv-ruff`
  - FastAPI baseline, `uv`, `ruff`, health and extraction endpoint scaffolding
- `feature/flutter-sqlite-schema`
  - SQLite schema, migrations, local datasource, reference range resolver
- `feature/flutter-repository-viewmodels`
  - repository layer, domain entities, Riverpod ViewModels
- `feature/python-mlx-pdf-pipeline`
  - Python extraction pipeline, typed schemas, heuristic parsing, MLX hook points
- `feature/report-visual-range-fixes`
  - Flutter dashboard/report UI, web database bootstrap, chart and range-rail fixes
- `feature/flutter-python-pdf-integration`
  - current integration branch; real PDF picker, API wiring, parser fixes, selectable text

## Run The Project

From [python_service](/Users/uarsiker/Projects/darwin/python_service):

```bash
uv run uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

From [mobile_app](/Users/uarsiker/Projects/darwin/mobile_app):

```bash
flutter run -d chrome --target lib/main.dart
```

Useful service docs:

- [Swagger UI](http://127.0.0.1:8000/api/v1/docs)

## Verification Commands

From [python_service](/Users/uarsiker/Projects/darwin/python_service):

```bash
uv run ruff check .
uv run pytest
```

From [mobile_app](/Users/uarsiker/Projects/darwin/mobile_app):

```bash
flutter test
```

## What Works Today

- Local SQLite persistence for reports, biomarkers, and reference ranges
- Standard reference-range fallback when the PDF does not provide a usable range
- PDF-provided ranges override the app lookup when present
- Flutter dashboard with trends and report browsing
- Report detail screen with low / normal / high range rail
- Web support for SQLite via `sqflite_common_ffi_web`
- Real PDF upload from Flutter to FastAPI
- Heuristic parsing for the Orange Health report shared during development

## What Is Still Ahead

- Replace or augment the heuristic parser with a stronger MLX-backed extraction path
- Improve biomarker name normalization into more canonical keys
- Add a more complete error/retry experience in the Flutter import flow
- Add manual report-entry and report-edit workflows
- Add stronger integration fixtures using real anonymized PDFs
- Merge the active feature branches back into `main` through PRs

## Handoff Docs

- [AGENTS.md](/Users/uarsiker/Projects/darwin/AGENTS.md)
- [docs/handoff/current_status.md](/Users/uarsiker/Projects/darwin/docs/handoff/current_status.md)
- [docs/architecture/system_overview.md](/Users/uarsiker/Projects/darwin/docs/architecture/system_overview.md)
- [docs/api/extraction_contract.md](/Users/uarsiker/Projects/darwin/docs/api/extraction_contract.md)
