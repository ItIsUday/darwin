# System Overview

Darwin is split into a local UI client and a local document extraction service.

## High-Level Flow

1. A user imports a PDF report from the Flutter app.
2. The app sends the file to the local FastAPI service.
3. The Python service runs PDF preprocessing and MLX-backed extraction.
4. The service returns a typed JSON payload containing biomarkers, values, units, and reference ranges.
5. The Flutter app persists normalized results in SQLite and renders trends and status summaries.

## Design Intent

- Local-first data handling
- Clear UI/business logic separation
- Typed boundaries between app and service
- Deterministic range resolution with source priority

## Implemented State

As of March 31, 2026:

- the Flutter client already persists and renders imported reports
- the Python service already exposes the extraction endpoint
- the Flutter app and Python service are connected on `feature/flutter-python-pdf-integration`
- the extraction pipeline currently relies mostly on a heuristic parser with MLX hook points reserved for the stronger model-backed path

## Current Constraints

- extraction quality depends heavily on PDF text extraction quality
- biomarker normalization is still mostly string-based and not fully canonical
- `main` does not yet contain the working app; active work lives on feature branches
