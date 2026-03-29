# test/

The Flutter test suite is structured for TDD and fast feedback.

- `helpers/`: shared mocks, builders, and widget pump helpers
- `unit/`: ViewModels, repositories, services, and pure logic
- `widget/`: widget and screen-level UI behavior
- `integration/`: app flow tests when cross-layer validation is needed

Coverage should prioritize reference-range resolution and the PDF-import path.
