# Python Testing Strategy

The Python service uses `pytest`.

## Priority Order

1. Pure data transformations
2. Schema validation and response shaping
3. Endpoint behavior
4. ML post-processing helpers

## TDD Rule

Every new feature must include robust pytest coverage in the same branch, with regressions fixed before moving forward.

## Current Commands

```bash
cd /Users/uarsiker/Projects/darwin/python_service
uv run ruff check .
uv run pytest
```

## Current Focus Areas

- upload validation and endpoint behavior
- heuristic parser regressions for multi-line report rows
- pure reference range parsing and payload shaping
- backend compatibility with Flutter web uploads
