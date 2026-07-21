"""CoreDSL filesystem import resolution.

Role:
Load a CoreDSL entry file together with the files it imports and return one
typed `SourceFile` whose definitions are ordered so imported ISA definitions are
available before the importing file.

Goal:
Keep multi-file CoreDSL handling typed.  This resolver delegates syntax handling
to `parse_file`, follows only explicit filesystem imports, detects missing or
cyclic imports, and never recovers ISA structure from printed source or MLIR
text.
"""

from __future__ import annotations

from pathlib import Path

from .ast import ImportDecl, IsaDef, SourceFile
from .parser import parse_file


class CoreDSLImportError(ValueError):
    """Raised when a CoreDSL import graph cannot be resolved safely."""


def parse_file_with_imports(path: str | Path) -> SourceFile:
    """Parse `path` and all filesystem imports into one typed source unit.

    Imported definitions are placed before definitions from the file that imports
    them.  That ordering lets later typed analysis resolve `InstructionSet A
    extends B` without reparsing text or relying on printed names from an IR
    dump.  The returned `SourceFile.path` and `text` remain those of the entry
    file so diagnostics still point users at the requested root.
    """

    root = Path(path).resolve()
    visited: set[Path] = set()
    active: list[Path] = []
    imports, definitions, root_source = _resolve_file(root, visited, active)
    return SourceFile(root_source.path, imports, definitions, root_source.text)


def _resolve_file(
    path: Path,
    visited: set[Path],
    active: list[Path],
) -> tuple[list[ImportDecl], list[IsaDef], SourceFile]:
    """Resolve one file in dependency order with explicit cycle diagnostics."""

    resolved = path.resolve()
    if resolved in active:
        cycle = " -> ".join(str(item) for item in [*active, resolved])
        raise CoreDSLImportError(f"cyclic CoreDSL import graph: {cycle}")
    if resolved in visited:
        source = parse_file(resolved)
        return [], [], source

    if not resolved.is_file():
        raise CoreDSLImportError(f"CoreDSL import does not exist: {resolved}")

    source = parse_file(resolved)
    active.append(resolved)
    imports: list[ImportDecl] = []
    definitions: list[IsaDef] = []
    for import_decl in source.imports:
        imported_path = _resolve_import_path(resolved, import_decl)
        imported_imports, imported_defs, _ = _resolve_file(imported_path, visited, active)
        imports.extend(imported_imports)
        definitions.extend(imported_defs)
        imports.append(import_decl)
    active.pop()
    visited.add(resolved)
    definitions.extend(source.definitions)
    return imports, definitions, source


def _resolve_import_path(importing_file: Path, import_decl: ImportDecl) -> Path:
    """Map one CoreDSL import URI to a local file path.

    CoreDSL models used by OpenHLS tests import sibling `.core_desc` files.  We
    intentionally keep this resolver filesystem-only; unsupported URI schemes
    fail by becoming non-existent paths instead of silently falling back to a
    different source.
    """

    imported = Path(import_decl.uri)
    if not imported.is_absolute():
        imported = importing_file.parent / imported
    return imported.resolve()


__all__ = ["CoreDSLImportError", "parse_file_with_imports"]
