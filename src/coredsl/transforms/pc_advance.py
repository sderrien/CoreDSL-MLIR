"""Lower structured CoreDSL PC-advance marker operations.

Role:
Translate the simulator-only `coredsl.pc.advance` marker into explicit
value-semantic PC update IR before structured ISS MLIR is saved.  The marker is
useful while inlining CoreDSL instruction bodies because it records the
architectural fall-through width next to the explicit behavior-produced PC value.

Goal:
Keep final structured ISS artifacts free of this CoreDSL helper op while preserving
its exact semantics in typed xDSL IR: if the instruction behavior did not assign
PC, a `coredsl.state.update` writes `original_pc + width_bytes`; otherwise the
behavior-produced PC is kept, even when that value happens to equal `original_pc`.
"""

from __future__ import annotations

from dataclasses import dataclass

from xdsl.context import Context
from xdsl.dialects import arith, comb
from xdsl.dialects.builtin import IntegerAttr, IntegerType, ModuleOp
from xdsl.ir import Operation, SSAValue
from xdsl.passes import ModulePass
from xdsl.pattern_rewriter import PatternRewriter, PatternRewriteWalker, RewritePattern, op_type_rewrite_pattern

from coredsl.ir.dialect import EncoderOp, PcAdvanceOp, SelectNOp, StateUpdateOp


@dataclass(frozen=True)
class _PcCandidate:
    """One guarded next-PC value candidate.

    Role:
    Represent the priority cases extracted from explicit PC state-update
    expressions, plus the implicit fall-through case.

    Goal:
    Let PC advance lowering build one selected next-PC value without preserving
    nested value-semantic PC update chains as selected data operands.
    """

    guard: SSAValue
    value: SSAValue


class LowerPcAdvanceToArith(RewritePattern):
    """Rewrite one `coredsl.pc.advance` to one canonical PC state update.

    Role:
    Replace the marker with fall-through address arithmetic, an optional select of
    explicit PC-write targets, and one guarded `coredsl.state.update` rooted at the
    original PC value.

    Goal:
    Preserve the value-semantic CoreDSL PC update rule while avoiding artificial
    chains such as `update(update(PC, explicit), fallthrough)`, which block later
    `selectn` factorization across instruction cases.
    """

    @op_type_rewrite_pattern
    def match_and_rewrite(self, op: PcAdvanceOp, rewriter: PatternRewriter, /) -> None:
        if not isinstance(op.original_pc.type, IntegerType):
            return
        width_bytes = int(op.width_bytes.data)
        if width_bytes <= 0:
            return
        pc_type = op.original_pc.type
        width_const = arith.ConstantOp(IntegerAttr(width_bytes, pc_type, truncate_bits=True), pc_type)
        fallthrough = arith.AddiOp(op.original_pc, width_const.result)
        true_const = arith.ConstantOp.from_int_and_width(1, 1)
        not_written = comb.XorOp([op.pc_written, true_const.result], result_type=op.pc_written.type)
        new_ops: list[Operation] = [width_const, fallthrough, true_const, not_written]

        explicit_candidates = _pc_update_candidates_from_base(op.original_pc, op.behavior_pc, op.pc_written, new_ops)
        if explicit_candidates is None:
            explicit_candidates = () if op.behavior_pc is op.original_pc else (_PcCandidate(op.pc_written, op.behavior_pc),)
        candidates = [*explicit_candidates, _PcCandidate(not_written.result, fallthrough.result)]

        selected_value: SSAValue = candidates[0].value
        if len(candidates) > 1:
            encoder = EncoderOp([candidate.guard for candidate in candidates])
            selected = SelectNOp(encoder.result, [op.original_pc, *(candidate.value for candidate in candidates)], result_type=op.result.type)
            new_ops.extend([encoder, selected])
            selected_value = selected.result

        guard_terms = _unique_values([candidate.guard for candidate in candidates])
        if len(guard_terms) == 1:
            final_guard = guard_terms[0]
        else:
            guard_or = comb.OrOp(guard_terms, result_type=op.pc_written.type)
            new_ops.append(guard_or)
            final_guard = guard_or.result
        update = StateUpdateOp(op.original_pc, selected_value, guard=final_guard, result_type=op.result.type)
        new_ops.append(update)
        rewriter.replace_matched_op(new_ops, [update.out])


def _pc_update_candidates_from_base(
    base: SSAValue,
    value: SSAValue,
    unconditional_guard: SSAValue,
    new_ops: list[Operation],
) -> tuple[_PcCandidate, ...] | None:
    """Return guarded next-PC candidates encoded by a PC state expression.

    Role:
    Interpret scalar value-semantic `coredsl.state.update` expressions rooted at the
    original PC as a priority list of candidate next-PC values.  Later updates have
    higher priority; nested update-valued assignment operands are flattened by
    conjoining their guards with the enclosing assignment guard.

    Goal:
    Preserve explicit PC-write semantics without allowing a `coredsl.state.update`
    result to become the data value of the final PC-select mux.
    """

    if value is base:
        return ()
    owner = value.owner
    if isinstance(owner, SelectNOp):
        return _pc_select_candidates_from_base(base, owner, unconditional_guard, new_ops)
    if not _is_scalar_pc_update(owner, base):
        return None
    update = owner
    guard = unconditional_guard if update.guard is None else update.guard
    high_priority = _pc_value_candidates_from_update_value(base, update.value, guard, unconditional_guard, new_ops)
    if high_priority is None:
        return None
    if update.guard is None:
        return high_priority
    lower_priority = _pc_update_candidates_from_base(base, update.state, unconditional_guard, new_ops)
    if lower_priority is None:
        return None
    return (*high_priority, *lower_priority)


def _pc_value_candidates_from_update_value(
    base: SSAValue,
    value: SSAValue,
    guard: SSAValue,
    unconditional_guard: SSAValue,
    new_ops: list[Operation],
) -> tuple[_PcCandidate, ...] | None:
    """Return candidates for the value operand of one explicit PC update."""

    if value is base:
        return ()
    owner = value.owner
    if isinstance(owner, SelectNOp):
        nested_select = _pc_select_candidates_from_base(base, owner, unconditional_guard, new_ops)
        if nested_select is not None:
            return tuple(_PcCandidate(_and_guard(guard, candidate.guard, new_ops), candidate.value) for candidate in nested_select)
    nested = _pc_update_candidates_from_base(base, value, unconditional_guard, new_ops)
    if nested is None:
        return (_PcCandidate(guard, value),)
    return tuple(_PcCandidate(_and_guard(guard, candidate.guard, new_ops), candidate.value) for candidate in nested)


def _pc_select_candidates_from_base(
    base: SSAValue,
    select: SelectNOp,
    unconditional_guard: SSAValue,
    new_ops: list[Operation],
) -> tuple[_PcCandidate, ...] | None:
    """Return PC candidates encoded by a selectn whose default is `base`.

    Role:
    Recognize folded explicit-PC behavior values such as
    `selectn(encoder(g), [PC, update(PC, target, h)])` before PC advance adds the
    implicit fall-through candidate.

    Goal:
    Keep nested PC selects and updates out of the final next-PC value mux, so later
    state-update factorization sees plain candidate values.
    """

    encoder = select.selector.owner
    if not isinstance(encoder, EncoderOp):
        return None
    values = list(select.values)
    guards = list(encoder.guards)
    if len(values) != len(guards) + 1 or values[0] is not base:
        return None
    candidates: list[_PcCandidate] = []
    for guard, value in zip(guards, values[1:], strict=True):
        nested = _pc_value_candidates_from_update_value(base, value, guard, unconditional_guard, new_ops)
        if nested is None:
            return None
        candidates.extend(nested)
    return tuple(candidates)


def _is_scalar_pc_update(owner: object, base: SSAValue) -> bool:
    """Return whether `owner` is a scalar state update compatible with PC."""

    if not isinstance(owner, StateUpdateOp):
        return False
    if owner.index is not None or owner.lanes is not None:
        return False
    if owner.out.type != base.type or owner.value.type != base.type:
        return False
    return True


def _and_guard(lhs: SSAValue, rhs: SSAValue, new_ops: list[Operation]) -> SSAValue:
    """Return `lhs & rhs`, avoiding duplicate operands when possible."""

    if lhs is rhs:
        return lhs
    and_op = comb.AndOp([lhs, rhs], result_type=lhs.type)
    new_ops.append(and_op)
    return and_op.result


def _unique_values(values: list[SSAValue]) -> tuple[SSAValue, ...]:
    """Return SSA values in first-seen order without duplicates."""

    unique: list[SSAValue] = []
    for value in values:
        if any(value is existing for existing in unique):
            continue
        unique.append(value)
    return tuple(unique)


def lower_pc_advance_ops(module: Operation) -> None:
    """Lower every `coredsl.pc.advance` operation in one module-like operation.

    Role:
    Provide a direct helper for artifact cleanup code that already owns a typed
    xDSL module.

    Goal:
    Keep lowering invocation explicit and reusable without parsing or matching
    printed MLIR text.
    """

    PatternRewriteWalker(LowerPcAdvanceToArith()).rewrite_module(module)


@dataclass(frozen=True)
class CoreDSLLowerPcAdvancePass(ModulePass):
    """Module pass lowering structured CoreDSL PC-advance markers."""

    name = "coredsl-lower-pc-advance"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        lower_pc_advance_ops(op)


__all__ = [
    "CoreDSLLowerPcAdvancePass",
    "lower_pc_advance_ops",
]
