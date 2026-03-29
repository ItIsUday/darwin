"""Pure helpers for normalizing biomarker names into canonical keys."""

from __future__ import annotations

import re
from dataclasses import dataclass


@dataclass(frozen=True)
class NormalizedBiomarkerName:
    """Canonical biomarker naming used across the service and Flutter app."""

    key: str
    display_name: str


_KNOWN_BIOMARKERS = {
    "hb": NormalizedBiomarkerName(key="hemoglobin", display_name="Hemoglobin"),
    "hemoglobin": NormalizedBiomarkerName(key="hemoglobin", display_name="Hemoglobin"),
    "haemoglobin": NormalizedBiomarkerName(key="hemoglobin", display_name="Hemoglobin"),
    "white blood cells": NormalizedBiomarkerName(key="wbc", display_name="White Blood Cells"),
    "wbc": NormalizedBiomarkerName(key="wbc", display_name="White Blood Cells"),
    "platelets": NormalizedBiomarkerName(key="platelets", display_name="Platelets"),
    "glucose": NormalizedBiomarkerName(key="glucose", display_name="Glucose"),
    "hdl": NormalizedBiomarkerName(key="hdl", display_name="HDL Cholesterol"),
    "hdl cholesterol": NormalizedBiomarkerName(
        key="hdl",
        display_name="HDL Cholesterol",
    ),
    "ldl": NormalizedBiomarkerName(key="ldl", display_name="LDL Cholesterol"),
    "ldl cholesterol": NormalizedBiomarkerName(
        key="ldl",
        display_name="LDL Cholesterol",
    ),
}


def normalize_biomarker_name(name: str) -> NormalizedBiomarkerName:
    """Map raw biomarker labels onto stable canonical names."""
    compact_name = " ".join(name.split())
    normalized_key = re.sub(r"[^a-z0-9]+", " ", compact_name.lower()).strip()
    known_match = _KNOWN_BIOMARKERS.get(normalized_key)
    if known_match is not None:
        return known_match

    fallback_key = normalized_key.replace(" ", "_")
    fallback_display_name = compact_name.strip() or "Unknown Biomarker"
    return NormalizedBiomarkerName(
        key=fallback_key,
        display_name=fallback_display_name,
    )
