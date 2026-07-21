"""CoreDSL parser front-end.

Role:
Provide a repo-local CoreDSL parser entry point that returns a typed AST.

Goal:
Mirror the CoreDSL2 surface syntax used by Seal5 while keeping the parsing API
lightweight enough for direct lowering into xDSL.
"""

from .ast import *
from .imports import CoreDSLImportError, parse_file_with_imports
from .parser import parse_file, parse_text

__all__ = ["CoreDSLImportError", "parse_file", "parse_file_with_imports", "parse_text"]
