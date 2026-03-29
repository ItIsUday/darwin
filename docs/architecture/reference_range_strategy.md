# Reference Range Strategy

Reference range resolution follows a strict source-priority rule:

1. Use reference ranges extracted directly from the imported PDF when available and parseable.
2. Fall back to the app's internal physiological lookup table when the PDF omits the range or the range is unusable.

## Why This Matters

- Labs can use assay-specific or demographic-specific ranges
- PDF-provided context is usually the most clinically relevant for that report
- The standard table is a safety fallback, not the primary truth source

This behavior must receive dedicated test coverage in both repository/service logic and ViewModel-level workflows.
