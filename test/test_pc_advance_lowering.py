from __future__ import annotations

from coredsl.dialect import CoreDSLLowerPcAdvancePass
from coredsl.dialect.dialect import EncoderOp, PcAdvanceOp, SelectNOp, StateUpdateOp
from xdsl.context import Context
from xdsl.dialects import arith, comb, func
from xdsl.dialects.builtin import ModuleOp, i1, i32
from xdsl.ir import Block, Region


def test_pc_advance_fallthrough_lowers_to_guarded_state_update() -> None:
    """Lower implicit PC fall-through into a value-semantic PC update.

    Role:
    Build the structured ISS marker used after instruction inlining, where the
    original PC, behavior-produced PC, and explicit `pc_written` predicate are all
    available as typed SSA values.

    Goal:
    Ensure fall-through `PC + width` is materialized as `coredsl.state.update`
    guarded by `not pc_written`, rather than as a raw arithmetic value selected by
    `arith.select`.  This keeps fall-through PC arms compatible with later
    `selectn` state-update factorization.
    """

    module = _pc_advance_module()

    CoreDSLLowerPcAdvancePass().apply(Context(), module)
    module.verify()

    ops = list(module.walk())
    updates = [op for op in ops if isinstance(op, StateUpdateOp)]
    assert len(updates) == 1
    assert not any(isinstance(op, PcAdvanceOp) for op in ops)
    assert not any(isinstance(op, arith.SelectOp) for op in ops)
    assert isinstance(updates[0].value.owner, arith.AddiOp)
    assert isinstance(updates[0].guard.owner, comb.XorOp)


def test_pc_advance_explicit_chain_lowers_to_single_rooted_update() -> None:
    """Collapse explicit PC-write chains before adding fall-through semantics.

    Role:
    Build the shape produced by instruction behavior lowering when PC is assigned
    under one or more guards before `coredsl.pc.advance` applies implicit
    fall-through.

    Goal:
    Ensure PC advance chooses among explicit targets and fall-through, then emits
    one final `coredsl.state.update` rooted at the original PC.  This prevents a
    nested update chain from blocking later selectn state-update factorization.
    """

    module = _pc_advance_with_explicit_chain_module()

    CoreDSLLowerPcAdvancePass().apply(Context(), module)
    module.verify()

    ops = list(module.walk())
    assert not any(isinstance(op, PcAdvanceOp) for op in ops)
    final_update = [op for op in ops if isinstance(op, StateUpdateOp)][-1]
    assert final_update.state is module.body.block.first_op.body.block.args[0]
    assert isinstance(final_update.value.owner, SelectNOp)
    assert isinstance(final_update.guard.owner, comb.OrOp)


def test_pc_advance_flattens_explicit_pc_select_value() -> None:
    """Flatten selected explicit PC values before adding fall-through.

    Role:
    Build the folded behavior shape where an explicit PC target is represented as a
    `selectn` whose non-default arm is itself a PC update.

    Goal:
    Ensure the final next-PC value mux selects plain target values, not nested
    `coredsl.selectn` or `coredsl.state.update` results.
    """

    module = _pc_advance_with_explicit_select_module()

    CoreDSLLowerPcAdvancePass().apply(Context(), module)
    module.verify()

    final_update = [op for op in module.walk() if isinstance(op, StateUpdateOp)][-1]
    assert isinstance(final_update.value.owner, SelectNOp)
    assert all(not isinstance(value.owner, (SelectNOp, StateUpdateOp)) for value in final_update.value.owner.values)


def _pc_advance_module() -> ModuleOp:
    """Return a minimal function containing one structured PC advance marker."""

    block = Block(arg_types=[i32, i1])
    original_pc, pc_written = block.args
    advance = PcAdvanceOp(original_pc, original_pc, pc_written, width_bytes=4)
    block.add_op(advance)
    block.add_op(func.ReturnOp(advance.result))
    return ModuleOp([func.FuncOp.from_region("pc_advance", (i32, i1), (i32,), Region(block))])


def _pc_advance_with_explicit_chain_module() -> ModuleOp:
    """Return a function with guarded explicit PC writes before PC advance."""

    block = Block(arg_types=[i32, i32, i32, i1, i1, i1])
    original_pc, target_a, target_b, guard_a, guard_b, pc_written = block.args
    update_a = StateUpdateOp(original_pc, target_a, guard=guard_a, result_type=i32)
    update_b = StateUpdateOp(update_a.out, target_b, guard=guard_b, result_type=i32)
    advance = PcAdvanceOp(original_pc, update_b.out, pc_written, width_bytes=4)
    block.add_op(update_a)
    block.add_op(update_b)
    block.add_op(advance)
    block.add_op(func.ReturnOp(advance.result))
    return ModuleOp([func.FuncOp.from_region("pc_advance_chain", tuple(arg.type for arg in block.args), (i32,), Region(block))])


def _pc_advance_with_explicit_select_module() -> ModuleOp:
    """Return a function where behavior PC is a selected PC update value."""

    block = Block(arg_types=[i32, i32, i1, i1, i1])
    original_pc, target, select_guard, update_guard, pc_written = block.args
    explicit_update = StateUpdateOp(original_pc, target, guard=update_guard, result_type=i32)
    encoder = EncoderOp([select_guard])
    selected_behavior_pc = SelectNOp(encoder.result, [original_pc, explicit_update.out], result_type=i32)
    advance = PcAdvanceOp(original_pc, selected_behavior_pc.result, pc_written, width_bytes=4)
    block.add_op(explicit_update)
    block.add_op(encoder)
    block.add_op(selected_behavior_pc)
    block.add_op(advance)
    block.add_op(func.ReturnOp(advance.result))
    return ModuleOp([func.FuncOp.from_region("pc_advance_select", tuple(arg.type for arg in block.args), (i32,), Region(block))])
