# test/

The Flutter test suite is structured for TDD and fast feedback.

- `helpers/`: shared mocks, builders, and widget pump helpers
- `unit/`: ViewModels, repositories, services, and pure logic
- `widget/`: widget and screen-level UI behavior
- `integration/`: app flow tests when cross-layer validation is needed

Coverage should prioritize reference-range resolution and the PDF-import path.

## Current Coverage Highlights

- database path and SQLite bootstrapping
- local datasource CRUD behavior
- reference range precedence
- repository import flow from parsed PDF response
- ViewModel state transitions for history, detail, import, and dashboard
- widget behavior for dashboard, report detail, report import, and selection support

Run the full suite with:

```bash
flutter test
```
