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

## Implemented Examples

- reports import flow:
  - View: [report_import_page.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/presentation/views/report_import_page.dart)
  - ViewModel: [report_import_viewmodel.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/presentation/viewmodels/report_import_viewmodel.dart)
  - Repository: [reports_repository_impl.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/data/repositories/reports_repository_impl.dart)
- dashboard flow:
  - View: [dashboard_page.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/dashboard/presentation/views/dashboard_page.dart)
  - ViewModel: [dashboard_viewmodel.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/dashboard/presentation/viewmodels/dashboard_viewmodel.dart)

## Current MVVM Rule

Do not move PDF parsing, range resolution, or persistence decisions into widgets. Widgets should stay declarative and read already-shaped state from providers or ViewModels.
