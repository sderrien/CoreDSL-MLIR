"""CoreDSL project configuration and manifest helpers."""

from .manifest import ManifestError, coredsl_memory_depth, coredsl_program_words, load_manifest, resolve_coredsl_file, resolve_manifest_sources

__all__ = ["ManifestError", "coredsl_memory_depth", "coredsl_program_words", "load_manifest", "resolve_coredsl_file", "resolve_manifest_sources"]
