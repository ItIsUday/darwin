"""Lazy MLX loader helpers."""

from __future__ import annotations

from typing import Callable

from app.core.exceptions import ModelUnavailableError


def load_mlx_json_generator(model_id: str) -> Callable[[str], str]:
    """Load an MLX-backed text generator lazily so tests do not require MLX."""
    try:
        from mlx_lm import generate, load
    except ImportError as exc:
        raise ModelUnavailableError(
            "MLX runtime is unavailable. Install the optional 'mlx' dependencies to enable it.",
        ) from exc

    model, tokenizer = load(model_id)

    def run(prompt: str) -> str:
        return str(
            generate(
                model,
                tokenizer,
                prompt=prompt,
                max_tokens=1024,
                temp=0.0,
            ),
        )

    return run
