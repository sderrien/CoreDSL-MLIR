"""CoreDSL decode-predicate simplification passes.

Role:
Provide rewrite patterns for CoreDSL-specific decoder primitives, especially the
fused `coredsl.extract_match_any` predicate used by switch-loop MLIR lowering.

Goal:
Make boolean decode control simpler without changing the input problem or relying
on textual rewrites.  The main transform merges ORs of predicates over the same
SSA input and bit range into one predicate with a union of decode cases and
mnemonic metadata.
"""

from __future__ import annotations

from dataclasses import dataclass

from xdsl.context import Context
from xdsl.dialects import arith, comb
from xdsl.dialects.builtin import IntegerAttr, IntegerType, ModuleOp, i1, i32
from xdsl.ir import Operation, Region, SSAValue
from xdsl.passes import ModulePass
from xdsl.pattern_rewriter import GreedyRewritePatternApplier, PatternRewriter, PatternRewriteWalker, RewritePattern, op_type_rewrite_pattern
from xdsl.transforms.dead_code_elimination import RemoveUnusedOperations, region_dce

from coredsl.ir.dialect import DecodeCaseAttr, ExtractMatchAnyOp


def _owner_op(value: SSAValue) -> Operation | None:
    """Return the defining operation for one SSA value if it has one."""

    owner = getattr(value, "owner", None)
    return owner if isinstance(owner, Operation) else None


def _case_map(op: ExtractMatchAnyOp) -> dict[int, set[str]]:
    """Return decode cases as value -> mnemonic set."""

    cases: dict[int, set[str]] = {}
    for case in op.cases.data:
        value = int(case.value.value.data)
        cases.setdefault(value, set()).update(mnemonic.data for mnemonic in case.mnemonics.data)
    return cases


def _merged_cases(lhs: ExtractMatchAnyOp, rhs: ExtractMatchAnyOp) -> tuple[DecodeCaseAttr, ...]:
    """Return sorted unique decode cases for two compatible predicates."""

    merged = _case_map(lhs)
    for value, mnemonics in _case_map(rhs).items():
        merged.setdefault(value, set()).update(mnemonics)
    return tuple(DecodeCaseAttr.get(value, sorted(mnemonics)) for value, mnemonics in sorted(merged.items()))


class MergeExtractMatchAnyOr(RewritePattern):
    """Merge boolean OR of two compatible `coredsl.extract_match_any` ops."""

    @op_type_rewrite_pattern
    def match_and_rewrite(self, op: arith.OrIOp, rewriter: PatternRewriter, /) -> None:
        lhs_owner = _owner_op(op.lhs)
        rhs_owner = _owner_op(op.rhs)
        if not isinstance(lhs_owner, ExtractMatchAnyOp) or not isinstance(rhs_owner, ExtractMatchAnyOp):
            return
        if lhs_owner.input is not rhs_owner.input:
            return
        low = int(lhs_owner.low.value.data)
        high = int(lhs_owner.high.value.data)
        if low != int(rhs_owner.low.value.data) or high != int(rhs_owner.high.value.data):
            return

        merged = ExtractMatchAnyOp(lhs_owner.input, low, high, _merged_cases(lhs_owner, rhs_owner))
        rewriter.replace_matched_op(merged)


class LowerExtractMatchAnyToArith(RewritePattern):
    """Lower one CoreDSL fused decode predicate to plain arithmetic.

    Role:
    Translate the typed intermediate `coredsl.extract_match_any` operation into
    the `arith` operations accepted by the scheduler-facing OHLS pipeline.

    Goal:
    Let CoreDSL lowering and simplification reason about one semantic decode
    predicate while keeping final OHLS artifacts free of CoreDSL dialect ops.
    """

    @op_type_rewrite_pattern
    def match_and_rewrite(self, op: ExtractMatchAnyOp, rewriter: PatternRewriter, /) -> None:
        if not isinstance(op.input.type, IntegerType):
            return
        input_type = op.input.type
        low = int(op.low.value.data)
        high = int(op.high.value.data)
        width = high - low

        new_ops: list[Operation] = []
        extracted_type = IntegerType(width)
        extract = comb.ExtractOp(op.input, IntegerAttr(low, i32), extracted_type)
        new_ops.append(extract)

        result: SSAValue | None = None
        for case in op.cases.data:
            value = int(case.value.value.data)
            case_const = arith.ConstantOp(IntegerAttr(value, extracted_type, truncate_bits=True), extracted_type)
            eq = arith.CmpiOp(extract.result, case_const.result, "eq")
            new_ops.extend([case_const, eq])
            if result is None:
                result = eq.result
                continue
            any_match = arith.OrIOp(result, eq.result, i1)
            new_ops.append(any_match)
            result = any_match.result

        if result is None:
            return
        rewriter.replace_matched_op(new_ops, [result])


def merge_extract_match_any_in_region(region: Region) -> None:
    """Merge compatible CoreDSL decode predicates inside one region.

    Role:
    Provide the same rewrite used by the module pass to callers that currently
    construct operation regions directly, such as the OHLS task builder.

    Goal:
    Avoid wrapping task regions in temporary modules just to simplify typed decode
    predicates before final legalization.
    """

    pattern = GreedyRewritePatternApplier([MergeExtractMatchAnyOr(), RemoveUnusedOperations()])
    PatternRewriteWalker(pattern, walk_reverse=True, post_walk_func=region_dce).rewrite_region(region)


def lower_extract_match_any_in_region(region: Region) -> None:
    """Legalize CoreDSL decode predicates inside one region to `arith` ops."""

    pattern = GreedyRewritePatternApplier([LowerExtractMatchAnyToArith(), RemoveUnusedOperations()])
    PatternRewriteWalker(pattern, post_walk_func=region_dce).rewrite_region(region)


@dataclass(frozen=True)
class CoreDSLMergeExtractMatchAnyPass(ModulePass):
    """Merge compatible CoreDSL decode predicates across boolean ORs.

    Role:
    Apply a targeted rewrite over a module after decode predicates have been
    materialized.

    Goal:
    Reduce control complexity by collecting equivalent-range membership tests
    while preserving mnemonic metadata for each integer decode value.
    """

    name = "coredsl-merge-extract-match-any"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        merge_extract_match_any_in_region(op.body)


@dataclass(frozen=True)
class CoreDSLLowerExtractMatchAnyPass(ModulePass):
    """Legalize CoreDSL fused decode predicates to arithmetic.

    Role:
    Run after CoreDSL-specific decode simplification when a module is about to be
    consumed by generic OHLS/xDSL tooling.

    Goal:
    Preserve the optimized decode structure while removing all CoreDSL decode ops
    from scheduler-facing IR.
    """

    name = "coredsl-lower-extract-match-any"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        lower_extract_match_any_in_region(op.body)


__all__ = [
    "CoreDSLLowerExtractMatchAnyPass",
    "CoreDSLMergeExtractMatchAnyPass",
    "LowerExtractMatchAnyToArith",
    "MergeExtractMatchAnyOr",
    "lower_extract_match_any_in_region",
    "merge_extract_match_any_in_region",
]
