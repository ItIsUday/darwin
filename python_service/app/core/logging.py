"""Logging configuration for local development."""

from __future__ import annotations

import logging


def configure_logging() -> None:
    """Apply a simple console logger once for the process."""
    root_logger = logging.getLogger()
    if root_logger.handlers:
        return

    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s [%(name)s] %(message)s",
    )
