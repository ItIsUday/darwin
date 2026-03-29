# Darwin

Darwin is a local-first, cross-platform vital tracking system split into two coordinated components:

- `mobile_app/`: a Flutter application built with Riverpod, strict MVVM boundaries, SQLite persistence, and chart-driven health insights.
- `python_service/`: a local FastAPI microservice that will parse blood report PDFs with an MLX-backed document extraction pipeline and return typed JSON.

## Phase 1 Scope

This branch establishes repository structure, architectural boundaries, testing conventions, and documentation. It intentionally does not implement application logic from later phases.

## Delivery Rules

- Work proceeds phase by phase on isolated Git branches.
- Each feature branch must include tests for new behavior in the same branch.
- Regressions must be fixed before moving forward.
- Standard physiological ranges exist in-app, but imported PDF ranges override them when present.

## Repository Layout

- `mobile_app/`: Flutter client scaffold and test layout
- `python_service/`: FastAPI service scaffold and pytest layout
- `docs/`: architecture, API contract, testing, and Git workflow notes
