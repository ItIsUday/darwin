# Extraction Contract

The local service already exposes a typed endpoint for PDF extraction.

## Request

- `POST /api/v1/extraction/parse-report`
- multipart upload containing a `file` field
- accepted content types:
  - `application/pdf`
  - `application/x-pdf`
  - generic binary uploads such as `application/octet-stream` when the bytes are still a valid PDF

## Response Shape

- Report metadata
- A list of extracted biomarkers
- Per-biomarker name, value, unit, status inputs, and reference range data
- Enough structure for the Flutter app to persist the result without re-parsing free text

## Response Notes

- each biomarker returns:
  - `key`
  - `name`
  - `value`
  - `unit`
  - `status`
  - `reference_range.raw_text`
  - `reference_range.source`
  - `reference_range.lower_bound`
  - `reference_range.upper_bound`
- `report.processing_status` identifies the extraction path, such as `parsed_with_heuristic`

## Current Limitation

The endpoint is typed and usable, but extraction quality is still heuristic-first and should be treated as best-effort until the MLX path is strengthened.
