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
