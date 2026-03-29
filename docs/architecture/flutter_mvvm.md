# Flutter MVVM

The Flutter client uses strict MVVM boundaries.

## Layer Responsibilities

- Views: render state and delegate user intent only
- ViewModels: orchestrate UI state, validation, and use-case calls
- Repositories: hide persistence and service integration details
- Core services: cross-feature logic such as range resolution and trend analysis

## Testing Focus

- ViewModels should be unit tested first
- Repository behavior should be isolated with mocks/fakes
- Widget tests should verify rendering decisions, not internal business logic
