# lib/

The Flutter source tree is organized around shared application infrastructure and vertical features.

- `app/`: app shell, theming, routing, and top-level providers
- `core/`: cross-cutting services, database abstractions, errors, utilities, and networking
- `shared/`: reusable widgets and extensions
- `features/`: feature-specific data, domain, and presentation layers

## Most Important Implemented Flows

- `features/reports`
  - local report persistence
  - remote PDF extraction integration
  - import ViewModel and report detail/history screens
- `features/dashboard`
  - trend aggregation and chart rendering

## Key Files For Continuation

- [app/providers/app_providers.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/app/providers/app_providers.dart)
- [core/database/app_database.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/core/database/app_database.dart)
- [features/reports/data/repositories/reports_repository_impl.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/data/repositories/reports_repository_impl.dart)
- [features/reports/data/datasources/reports_remote_datasource.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/data/datasources/reports_remote_datasource.dart)
- [features/reports/presentation/viewmodels/report_import_viewmodel.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports/presentation/viewmodels/report_import_viewmodel.dart)
