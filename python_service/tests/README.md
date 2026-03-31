# tests/

The Python test suite is organized for TDD and regression safety.

- `unit/`: pure transformations, schemas, service logic, and ML post-processing helpers
- `integration/`: FastAPI endpoint coverage
- `fixtures/`: sample reports and typed payload fixtures

Every new service behavior should land with pytest coverage in the same feature branch.

## Current Coverage Highlights

- upload validation and endpoint response shape
- response payload shaping
- biomarker name normalization
- reference range parsing
- heuristic tabular extraction for multi-line rows
- ML post-processing helpers

Run:

```bash
uv run pytest
```
