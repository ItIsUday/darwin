"""Pure helpers for parsing biomarker reference range strings."""

from __future__ import annotations

import re
from typing import Optional

_REFERENCE_RANGE_PATTERN = re.compile(
    r"(?P<low>-?\d+(?:\.\d+)?)\s*(?:-|to)\s*(?P<high>-?\d+(?:\.\d+)?)",
    re.IGNORECASE,
)


def parse_reference_range_bounds(
    raw_text: Optional[str],
) -> tuple[Optional[float], Optional[float]]:
    """Extract lower and upper numeric bounds from a human-readable range string."""
    if raw_text is None:
        return None, None

    match = _REFERENCE_RANGE_PATTERN.search(raw_text)
    if match is None:
        return None, None

    return float(match.group("low")), float(match.group("high"))
