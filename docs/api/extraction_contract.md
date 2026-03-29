# Extraction Contract

The local service will eventually expose a typed endpoint for PDF extraction.

## Planned Request

- Multipart upload containing a PDF file

## Planned Response Shape

- Report metadata
- A list of extracted biomarkers
- Per-biomarker name, value, unit, status inputs, and reference range data
- Enough structure for the Flutter app to persist the result without re-parsing free text

Phase 2 and Phase 5 will formalize this into FastAPI and typed schema definitions.
