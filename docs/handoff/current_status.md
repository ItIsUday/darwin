# Current Status

Last updated: March 31, 2026

## Best Branch To Continue From

- `feature/flutter-python-pdf-integration`
- latest documented checkpoint: `25fc683`

This is the branch with the broadest end-to-end functionality today.

## Delivered So Far

### Flutter

- SQLite-backed local persistence
- Riverpod-based MVVM state management
- dashboard view with trend charts
- report history, report detail, and import screens
- per-biomarker low / normal / high range rail
- selectable UI text in major screens
- web-compatible SQLite setup with generated `sqflite` worker and wasm assets
- PDF picking and upload to the local FastAPI service

### Python

- FastAPI app with versioned API routes
- typed extraction response schemas
- upload validation for PDF and generic binary MIME uploads with PDF bytes
- heuristic tabular extractor for multi-line report rows
- MLX integration hook points and backend-selection wiring
- CORS support for localhost / 127.0.0.1 browser clients

## Most Recent Fixes

- fixed Flutter web import crash caused by using `PlatformFile.path` on web
- made app text selectable with `SelectionArea`
- fixed multipart uploads by sending `application/pdf`
- relaxed backend upload handling for valid PDF bytes sent as `application/octet-stream`
- fixed parser bug that produced a bogus `Allergy Checkups` biomarker from a marketing/footer page

## Current Verification State

On `feature/flutter-python-pdf-integration`:

- Python: `uv run pytest` passes
- Python: `uv run ruff check .` passes
- Flutter: `flutter test` passes

## Likely Next Work

1. Create a PR for `feature/flutter-python-pdf-integration`
2. Improve biomarker canonicalization and duplicate collapsing
3. Add better partial-failure UX for malformed or weakly parsed PDFs
4. Add more regression fixtures for report vendors beyond Orange Health
5. Decide whether MLX becomes the primary extractor or a fallback/augmentation path
