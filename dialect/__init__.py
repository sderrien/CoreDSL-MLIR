"""CoreDSL xDSL dialect and lowering helpers."""

from .dialect import *
from .c_iss_lowering import generate_rv32i_c_iss
from .comb_logic_cleanup import CoreDSLFlattenCombLogicPass
from .decode_hw_slicing import CoreDSLDecodeHWSlicingPass
from .decode_simplification import CoreDSLLowerExtractMatchAnyPass, CoreDSLMergeExtractMatchAnyPass
from .dialect import __all__ as _dialect_all
from .executable_lowering import lower_source_to_executable_coredsl_module
from .iss_model import build_iss_model
from .lowering import lower_source_to_module, lower_source_to_program
from .ohls_cpu_lowering import lower_iss_model_to_ohls_cpu_task, lower_source_to_ohls_cpu_module
from .pc_advance_lowering import CoreDSLLowerPcAdvancePass
from .selectn_factorization import CoreDSLFactorSelectNPass
from .semantic_lowering import CoreDSLLoweringError, lower_function_to_func, lower_instruction_to_func, lower_source_to_semantic_module
from .spechls_lowering import CoreDSLSpecHLSLoweringError, CoreDSLToSpecHLSPass, lower_coredsl_module_to_spechls
from .switch_loop_lowering import lower_source_to_switch_loop_coredsl_module

__all__ = [
    *_dialect_all,
    "CoreDSLLoweringError",
    "CoreDSLSpecHLSLoweringError",
    "CoreDSLDecodeHWSlicingPass",
    "CoreDSLFlattenCombLogicPass",
    "CoreDSLLowerExtractMatchAnyPass",
    "CoreDSLLowerPcAdvancePass",
    "CoreDSLFactorSelectNPass",
    "CoreDSLMergeExtractMatchAnyPass",
    "CoreDSLToSpecHLSPass",
    "build_iss_model",
    "generate_rv32i_c_iss",
    "lower_iss_model_to_ohls_cpu_task",
    "lower_function_to_func",
    "lower_instruction_to_func",
    "lower_source_to_executable_coredsl_module",
    "lower_source_to_ohls_cpu_module",
    "lower_source_to_module",
    "lower_source_to_program",
    "lower_source_to_semantic_module",
    "lower_source_to_switch_loop_coredsl_module",
    "lower_coredsl_module_to_spechls",
]
