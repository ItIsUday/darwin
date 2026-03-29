# Python Service

The Python service will expose a small local API surface and keep document extraction modular.

## Layer Responsibilities

- API endpoints accept files and return typed contracts
- Services orchestrate extraction flow
- Domain transformers convert raw model output into stable application payloads
- ML modules isolate model loading, prompting, OCR/document understanding, and post-processing

## Functional Constraint

All algorithmic transformations must be implemented as pure functions that return new values instead of mutating inputs.
