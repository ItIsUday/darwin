# Mobile App

This directory contains the Flutter client for Darwin.

## Architectural Rules

- State management: Riverpod
- Presentation pattern: strict MVVM
- Persistence: SQLite via `sqflite`
- Visualization: `fl_chart`
- Testing priority: ViewModels, repositories, widget behavior, and reference-range override logic

## Current Status

- Flutter MVP is implemented on the feature branches
- the most complete branch is `feature/flutter-python-pdf-integration`
- the app currently supports:
  - dashboard trends
  - report history and detail screens
  - local persistence in SQLite
  - per-biomarker range rails
  - PDF picking and upload to the local FastAPI service
  - web-compatible SQLite bootstrapping
  - selectable text on the main app screens

## Run

```bash
flutter run -d chrome --target lib/main.dart
```

## Verify

```bash
flutter test
```

## Key Areas

- [lib/app](/Users/uarsiker/Projects/darwin/mobile_app/lib/app): app shell, theme, providers
- [lib/core](/Users/uarsiker/Projects/darwin/mobile_app/lib/core): database, constants, services
- [lib/features/dashboard](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/dashboard): dashboard state and trend widgets
- [lib/features/reports](/Users/uarsiker/Projects/darwin/mobile_app/lib/features/reports): import flow, domain entities, repository, report screens
- [test](/Users/uarsiker/Projects/darwin/mobile_app/test): unit and widget regression coverage

## Next Work

- improve import error handling and retry messaging
- add manual report entry or edit flows
- strengthen widget coverage around edge-case extraction states
- refine visual polish once end-to-end import stabilizes
