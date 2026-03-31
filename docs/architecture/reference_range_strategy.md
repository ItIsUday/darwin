# Reference Range Strategy

Reference range resolution follows a strict source-priority rule:

1. Use reference ranges extracted directly from the imported PDF when available and parseable.
2. Fall back to the app's internal physiological lookup table when the PDF omits the range or the range is unusable.

## Why This Matters

- Labs can use assay-specific or demographic-specific ranges
- PDF-provided context is usually the most clinically relevant for that report
- The standard table is a safety fallback, not the primary truth source

This behavior must receive dedicated test coverage in both repository/service logic and ViewModel-level workflows.

## Current Implementation Split

- Flutter resolves final display/storage preference through:
  - [reference_range_resolver.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/core/services/reference_range_resolver.dart)
  - [standard_reference_range_lookup.dart](/Users/uarsiker/Projects/darwin/mobile_app/lib/core/services/standard_reference_range_lookup.dart)
- Python only extracts and returns the report-provided ranges; it does not apply the Flutter fallback lookup
