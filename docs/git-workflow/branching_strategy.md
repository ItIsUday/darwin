# Branching Strategy

Work proceeds in isolated feature branches with a narrow scope per phase.

## Established Phase Branches

- `feature/init-project-structure`
- `feature/python-fastapi-uv-ruff`
- `feature/flutter-sqlite-schema`
- `feature/flutter-repository-viewmodels`
- `feature/python-mlx-pdf-pipeline`
- `feature/flutter-ui-charts`
- `feature/report-visual-range-fixes`
- `feature/flutter-python-pdf-integration`

## Branch Completion Rule

- Add implementation and tests together
- Run the relevant test suite before considering the branch complete
- Do not move to the next phase while tests are failing

## Current Reality

- `main` is not the integration branch yet
- the most useful continuation branch is `feature/flutter-python-pdf-integration`
- this branch has already been pushed to GitHub
- draft PRs already exist for the earlier backend and Flutter lines of work
