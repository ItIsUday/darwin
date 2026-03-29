"""Pure numeric coercion helpers for extracted string values."""

from __future__ import annotations

import re
from typing import Optional

_NUMERIC_PATTERN = re.compile(r"-?\d+(?:\.\d+)?")


def coerce_optional_float(value: Optional[str]) -> Optional[float]:
    """Extract the first numeric token from a raw value string."""
    if value is None:
        return None

    match = _NUMERIC_PATTERN.search(value.replace(",", ""))
    if match is None:
        return None

    return float(match.group(0))
