"""Small hashing helpers used for deterministic report identifiers."""

from __future__ import annotations

import hashlib


def build_sha256_digest(payload: bytes) -> str:
    """Return a stable SHA-256 hex digest for an in-memory payload."""
    return hashlib.sha256(payload).hexdigest()
