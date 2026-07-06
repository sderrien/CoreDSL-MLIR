"""CoreDSL support for OpenHLS.

Role:
Expose the CoreDSL parser and xDSL lowering entry points from one package so
other tools can treat CoreDSL as a first-class structured language input.

Goal:
Keep the parser, AST, and xDSL dialect in one namespace and make the public
entry points easy to discover.
"""

from .parser import CoreDSLImportError, parse_file, parse_file_with_imports, parse_text
from .dialect import CoreDSLLoweringError, build_iss_model, generate_rv32i_c_iss, lower_source_to_module, lower_source_to_ohls_cpu_module, lower_source_to_semantic_module, lower_source_to_switch_loop_coredsl_module

__all__ = [
    "CoreDSLLoweringError",
    "CoreDSLImportError",
    "build_iss_model",
    "generate_rv32i_c_iss",
    "lower_source_to_module",
    "lower_source_to_ohls_cpu_module",
    "lower_source_to_semantic_module",
    "lower_source_to_switch_loop_coredsl_module",
    "parse_file",
    "parse_file_with_imports",
    "parse_text",
]
