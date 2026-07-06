"""CoreDSL manifest helpers for the standalone CoreDSL frontend path.

Role:
Own the CoreDSL-specific `ohls_project.json` contract, source resolution, and
typed field extraction needed by the dedicated CoreDSL CLI.

Goal:
Keep CoreDSL projects explicit and self-contained without extending the regular
OHLS manifest schema or regular OHLS flow package with CoreDSL-only fields.
"""

from __future__ import annotations

import json
from pathlib import Path
from typing import Optional


class ManifestError(ValueError):
    """Raised when a CoreDSL project manifest violates the strict schema."""


def _manifest_frontend(payload: dict) -> str:
    """Return the frontend discriminator for a manifest payload."""

    value = payload.get("frontend", "c")
    return value.strip() if isinstance(value, str) and value.strip() else "c"


def _validate_manifest_strict(payload: dict) -> None:
    """Validate the minimal CoreDSL manifest contract.

    Role:
    Reject malformed CoreDSL manifests before the CLI tries to construct typed
    CoreDSL model objects or emit OHLS artifacts.

    Goal:
    Keep the dedicated CoreDSL entrypoint strict and explicit, mirroring the
    typed model assumptions used by the CoreDSL-to-OHLS lowering pipeline.
    """

    frontend = _manifest_frontend(payload)
    if frontend != "coredsl":
        raise ManifestError("CoreDSL manifests must set 'frontend' to 'coredsl'")

    if (
        "project_name" not in payload
        or not isinstance(payload["project_name"], str)
        or not payload["project_name"].strip()
    ):
        raise ManifestError("'project_name' is required and must be a non-empty string")
    if (
        "top_function" not in payload
        or not isinstance(payload["top_function"], str)
        or not payload["top_function"].strip()
    ):
        raise ManifestError("'top_function' is required and must be a non-empty string")
    if (
        "coredsl_file" not in payload
        or not isinstance(payload["coredsl_file"], str)
        or not payload["coredsl_file"].strip()
    ):
        raise ManifestError("'coredsl_file' is required for frontend 'coredsl'")
    if (
        "coredsl_isa" not in payload
        or not isinstance(payload["coredsl_isa"], str)
        or not payload["coredsl_isa"].strip()
    ):
        raise ManifestError("'coredsl_isa' is required for frontend 'coredsl'")
    if payload["coredsl_isa"].strip() != "RV32I":
        raise ManifestError("CoreDSL CLI currently supports coredsl_isa 'RV32I' only")
    words = payload.get("coredsl_program_words")
    if (
        not isinstance(words, list)
        or not words
        or not all(isinstance(item, int) and 0 <= int(item) <= 0xFFFFFFFF for item in words)
    ):
        raise ManifestError(
            "'coredsl_program_words' must be a non-empty list of uint32 integers"
        )
    depth = payload.get("coredsl_memory_depth")
    if not isinstance(depth, int) or int(depth) <= 0 or int(depth) > 0x7FFFFFFF:
        raise ManifestError(
            "'coredsl_memory_depth' must be a positive i32-sized integer"
        )


def load_manifest(path: Path) -> dict:
    """Load and validate a CoreDSL project manifest from disk."""

    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict):
        raise ManifestError(f"{path} must contain a JSON object")
    _validate_manifest_strict(payload)
    return payload


def resolve_manifest_sources(project_dir: Path, payload: dict) -> tuple[Optional[Path], tuple[Path, ...]]:
    """Resolve the CoreDSL source path and confirm there are no C sources.

    Role:
    Convert the manifest source fields into typed paths for the standalone
    CoreDSL frontend path.

    Goal:
    Keep CoreDSL projects separate from the regular C/LLVM flow while still
    honoring the same relative-path convention for project-local fixtures.
    """

    if _manifest_frontend(payload) != "coredsl":
        raise ManifestError("CoreDSL CLI only accepts frontend 'coredsl'")
    resolve_coredsl_file(project_dir, payload)
    return None, ()


def resolve_coredsl_file(project_dir: Path, payload: dict) -> Optional[Path]:
    """Resolve the CoreDSL model file path for a CoreDSL manifest."""

    if _manifest_frontend(payload) != "coredsl":
        return None
    value = payload.get("coredsl_file")
    if not isinstance(value, str) or not value.strip():
        raise ManifestError("'coredsl_file' is required for frontend 'coredsl'")
    path = Path(value)
    if not path.is_absolute():
        path = (project_dir / path).resolve()
    return path


def coredsl_program_words(payload: dict) -> tuple[int, ...]:
    """Return the validated RV32I program image words."""

    if _manifest_frontend(payload) != "coredsl":
        return ()
    words = payload.get("coredsl_program_words")
    if not isinstance(words, list):
        raise ManifestError("'coredsl_program_words' must be a list")
    return tuple(int(word) for word in words)


def coredsl_memory_depth(payload: dict) -> Optional[int]:
    """Return the finite memory depth requested for the RV32I fixture."""

    if _manifest_frontend(payload) != "coredsl":
        return None
    return int(payload["coredsl_memory_depth"])
