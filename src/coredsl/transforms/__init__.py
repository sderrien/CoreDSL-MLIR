"""CoreDSL xDSL transformation passes."""

from .comb_logic_cleanup import CoreDSLFlattenCombLogicPass
from .decode_hw_slicing import CoreDSLDecodeHWSlicingPass
from .decode_simplification import CoreDSLLowerExtractMatchAnyPass, CoreDSLMergeExtractMatchAnyPass
from .pc_advance import CoreDSLLowerPcAdvancePass
from .selectn_factorization import CoreDSLFactorSelectNPass

__all__ = ["CoreDSLDecodeHWSlicingPass", "CoreDSLFactorSelectNPass", "CoreDSLFlattenCombLogicPass", "CoreDSLLowerExtractMatchAnyPass", "CoreDSLLowerPcAdvancePass", "CoreDSLMergeExtractMatchAnyPass"]
