# Flutter Testing Strategy

The Flutter client uses `flutter_test` and `mockito`.

## Priority Order

1. ViewModels
2. Repository implementations
3. Core logic such as reference-range prioritization
4. Widget behavior for critical import and trend flows

## TDD Rule

New logic should land with unit or widget tests in the same feature branch before the branch is considered complete.
