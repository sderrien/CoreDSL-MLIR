"""Cleanup helpers for CoreDSL-generated combinational control logic.

Role:
Normalize variadic `comb` boolean operations emitted by CoreDSL structured ISS
cleanup passes.  Several lowering steps build guards incrementally, which can leave
trees such as `comb.and(a, comb.and(b, c))` even though the `comb` dialect supports
n-ary operations.

Goal:
Keep generated structured ISS and outlined decode hardware readable and compact by
flattening nested same-kind boolean `comb.and`/`comb.or` operations using typed xDSL
IR rewrites, without parsing or editing printed MLIR text.
"""

from __future__ import annotations

from dataclasses import dataclass

from xdsl.context import Context
from xdsl.dialects import comb
from xdsl.dialects.builtin import ModuleOp
from xdsl.ir import Operation
from xdsl.passes import ModulePass
from xdsl.pattern_rewriter import GreedyRewritePatternApplier, PatternRewriter, PatternRewriteWalker, RewritePattern
from xdsl.transforms.dead_code_elimination import RemoveUnusedOperations, region_dce


class FlattenCombAndOr(RewritePattern):
    """Flatten nested same-kind `comb.and` and `comb.or` operations.

    Role:
    Match one variadic boolean op, splice operands from nested same-kind owners into
    the parent operand list, and remove repeated SSA operands for idempotent boolean
    operations.

    Goal:
    Canonicalize incrementally-built guard trees into a single n-ary operation such
    as `comb.and a, b, c`.  Repeated operands are removed for `and`/`or` because
    they are idempotent; this deliberately does not apply to `xor`.
    """

    def match_and_rewrite(self, op: Operation, rewriter: PatternRewriter, /) -> None:
        if not isinstance(op, (comb.AndOp, comb.OrOp)):
            return
        operands = list(op.operands)
        flattened = []
        changed = False
        for operand in operands:
            owner = operand.owner
            if isinstance(owner, type(op)) and owner.parent_block() is op.parent_block():
                flattened.extend(owner.operands)
                changed = True
                continue
            flattened.append(operand)
        unique = _unique_values(flattened)
        if len(unique) != len(flattened):
            changed = True
        if not changed:
            return
        replacement = type(op)(unique, result_type=op.result.type)
        rewriter.replace_matched_op(replacement, [replacement.result])


def _unique_values(values: list[object]) -> list[object]:
    """Return SSA operands in first-seen order without duplicates.

    Role:
    Deduplicate operands of idempotent variadic boolean operations by object identity.

    Goal:
    Preserve deterministic operand order while removing redundant terms such as
    `comb.and %a, %b, %a`.
    """

    unique: list[object] = []
    for value in values:
        if any(value is existing for existing in unique):
            continue
        unique.append(value)
    return unique


@dataclass(frozen=True)
class CoreDSLFlattenCombLogicPass(ModulePass):
    """Module pass flattening nested CoreDSL-generated `comb` guards."""

    name = "coredsl-flatten-comb-logic"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        pattern = GreedyRewritePatternApplier([FlattenCombAndOr(), RemoveUnusedOperations()])
        PatternRewriteWalker(pattern, post_walk_func=region_dce).rewrite_region(op.body)


__all__ = ["CoreDSLFlattenCombLogicPass"]
