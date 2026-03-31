# Agent Handoff

This file is the fast-start handoff for the next agent working in this repository.

## Start Here

- primary working branch: `feature/flutter-python-pdf-integration`
- latest branch checkpoint at time of writing: `25fc683` (`feat: integrate flutter pdf import flow`)
- repository root: `/Users/uarsiker/Projects/darwin`
- do not assume `main` contains the app; `main` is still the bootstrap-only branch

## Current Reality

- Flutter MVP exists and runs
- Python FastAPI extraction service exists and runs
- Flutter and Python are wired together for PDF import on the current branch
- the parser was recently fixed to stop reading marketing/footer pages as biomarkers
- the heuristic parser now handles the shared Orange Health PDF far better than before

## Important Branches

- `feature/python-mlx-pdf-pipeline`
  - backend extraction work in isolation
- `feature/report-visual-range-fixes`
  - latest stable Flutter UI branch before backend integration
- `feature/flutter-python-pdf-integration`
  - current branch with end-to-end import wiring and latest parser fixes

## Existing PRs

- backend draft PR: [#1](https://github.com/ItIsUday/darwin/pull/1)
- Flutter app draft PR: [#2](https://github.com/ItIsUday/darwin/pull/2)

The integration branch has been pushed, but there is not yet a dedicated PR for it at the time of writing.

## Run Commands

Python service:

```bash
cd /Users/uarsiker/Projects/darwin/python_service
uv run uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

Flutter app:

```bash
cd /Users/uarsiker/Projects/darwin/mobile_app
flutter run -d chrome --target lib/main.dart
```

## Test Commands

Python:

```bash
cd /Users/uarsiker/Projects/darwin/python_service
uv run ruff check .
uv run pytest
```

Flutter:

```bash
cd /Users/uarsiker/Projects/darwin/mobile_app
flutter test
```

## High-Value Files

Flutter:

- [mobile_app/lib/app/home_shell.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/app/home_shell.dart)
- [mobile_app/lib/app/providers/app_providers.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/app/providers/app_providers.dart)
- [mobile_app/lib/features/reports/presentation/views/report_import_page.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/presentation/views/report_import_page.dart)
- [mobile_app/lib/features/reports/data/repositories/reports_repository_impl.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/data/repositories/reports_repository_impl.dart)
- [mobile_app/lib/features/reports/data/datasources/reports_remote_datasource.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/data/datasources/reports_remote_datasource.dart)

Python:

- [python_service/app/api/v1/endpoints/extraction.py](/Users/uarsiker/Projects/darwin/python_service/app/api/v1/endpoints/extraction.py)
- [python_service/app/services/report_structuring_service.py](/Users/uarsiker/Projects/darwin/python_service/app/services/report_structuring_service.py)
- [python_service/app/services/mlx_extraction_service.py](/Users/uarsiker/Projects/darwin/python_service/app/services/mlx_extraction_service.py)
- [python_service/app/ml/pipelines/tabular_extraction_pipeline.py](/Users/uarsiker/Projects/darwin/python_service/app/ml/pipelines/tabular_extraction_pipeline.py)
- [python_service/app/domain/transformers/normalize_biomarkers.py](/Users/uarsiker/Projects/darwin/python_service/app/domain/transformers/normalize_biomarkers.py)

## Open Work

- Improve normalization so raw labels collapse into cleaner canonical biomarker keys
- Introduce a stronger MLX extraction path instead of relying mainly on heuristics
- Add more real-PDF regression fixtures
- Improve import UX for parsing failures and partial extraction
- Decide PR/merge strategy for bringing the integration branch back to `main`

## Guardrails

- keep MVVM boundaries strict on Flutter changes
- keep Python data transformations pure
- add tests in the same branch as every behavior change
- rerun the relevant full suite before handing off
