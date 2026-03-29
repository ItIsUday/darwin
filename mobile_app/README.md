# Mobile App

This directory contains the Flutter client for Darwin.

## Architectural Rules

- State management: Riverpod
- Presentation pattern: strict MVVM
- Persistence: SQLite via `sqflite`
- Visualization: `fl_chart`
- Testing priority: ViewModels, repositories, widget behavior, and reference-range override logic

## Phase 1 Status

The filesystem structure for features, core services, and tests is prepared. Flutter SDK-driven project generation is not included in this phase.

## Phase 3 Status

SQLite-focused package metadata, schema migrations, and local datasource CRUD now live in the repository. The code is ready for `flutter test` verification once a Flutter SDK is available in the environment.
