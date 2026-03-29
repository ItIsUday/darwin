# Branching Strategy

Work proceeds in isolated feature branches with a narrow scope per phase.

## Planned Phase Branches

- `feature/init-project-structure`
- `feature/python-fastapi-uv-ruff`
- `feature/flutter-sqlite-schema`
- `feature/flutter-repository-viewmodels`
- `feature/python-mlx-pdf-pipeline`
- `feature/flutter-ui-charts`

## Branch Completion Rule

- Add implementation and tests together
- Run the relevant test suite before considering the branch complete
- Do not move to the next phase while tests are failing
