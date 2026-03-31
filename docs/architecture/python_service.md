# Python Service

The Python service exposes a small local API surface and keeps document extraction modular.

## Layer Responsibilities

- API endpoints accept files and return typed contracts
- Services orchestrate extraction flow
- Domain transformers convert raw model output into stable application payloads
- ML modules isolate model loading, prompting, OCR/document understanding, and post-processing

## Functional Constraint

All algorithmic transformations must be implemented as pure functions that return new values instead of mutating inputs.

## Current Implementation Notes

- the extraction API is live under `/api/v1/extraction/parse-report`
- the service defaults to the heuristic backend
- MLX integration is represented by loader and backend-selection hooks, but not yet the primary production path
- the heuristic parser now handles multi-line row layouts and skips obvious non-table footer pages
