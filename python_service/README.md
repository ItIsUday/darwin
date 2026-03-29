# Python Service

This directory contains the local FastAPI microservice for PDF blood report extraction.

## Architectural Rules

- API framework: FastAPI
- Tooling: `uv`
- Linting/formatting target: `ruff`
- ML runtime target: Apple MLX
- Data transformations: pure functions only; never mutate input lists or dictionaries in place
- Testing priority: pure transformations, response schemas, and API endpoints

## Phase 1 Status

The service package, ML pipeline folders, and pytest layout are initialized. Dependency and runtime configuration are deferred to Phase 2.
