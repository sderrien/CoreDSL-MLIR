from __future__ import annotations

from coredsl.dialect import CoreDSLFactorSelectNPass
from coredsl.dialect.dialect import EncoderOp, SelectNOp, StateReadOp, StateUpdateOp
from xdsl.context import Context
from xdsl.dialects import comb, func
from xdsl.dialects.builtin import IntegerType, ModuleOp, VectorType, i1, i32
from xdsl.ir import Block, Region


def test_factor_selectn_of_guarded_indexed_state_updates() -> None:
    """Factor a select over two guarded indexed state updates.

    Role:
    Build the canonical pattern produced by structured ISS case cleanup: a
    selector chooses between two independently-computed vector state updates over
    the same architectural state value.

    Goal:
    Ensure the factorization emits one `coredsl.state.update`, selects only the
    varying index/value operands, and combines mutually-exclusive guards with
    variadic `comb.or` rather than a guarded merge op.
    """

    module = _two_update_select_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    updates = [op for op in module.walk() if isinstance(op, StateUpdateOp)]
    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    guard_ors = [op for op in module.walk() if isinstance(op, comb.OrOp)]
    assert len(updates) == 1
    assert len(selects) == 2
    assert len(guard_ors) == 1
    factored = updates[0]
    assert factored.index is not None
    assert isinstance(factored.index.owner, SelectNOp)
    assert isinstance(factored.value.owner, SelectNOp)
    assert factored.guard is not None
    assert isinstance(factored.guard.owner, comb.OrOp)


def test_factor_selectn_with_passthrough_state_arm() -> None:
    """Treat a pass-through state arm as a disabled update.

    Role:
    Cover the default/pass-through shape created by guarded state-update hoisting,
    where select value zero is the unchanged state and value one is an update.

    Goal:
    Prove the pass can remove the whole-state select without inventing meaningful
    index/value operands for the disabled arm; the real update guard controls the
    factored update.
    """

    module = _passthrough_update_select_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    updates = [op for op in module.walk() if isinstance(op, StateUpdateOp)]
    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    assert len(updates) == 1
    assert len(selects) == 0
    assert updates[0].guard is not None


def test_factor_selectn_rejects_different_base_states() -> None:
    """Leave selects over updates to different state values unchanged.

    Role:
    Exercise the conservative legality check that all candidate updates must target
    the exact same SSA state value.

    Goal:
    Avoid introducing a factored update whose base state would not represent every
    selected arm.
    """

    module = _different_state_update_select_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    assert sum(1 for op in module.walk() if isinstance(op, StateUpdateOp)) == 2
    assert sum(1 for op in module.walk() if isinstance(op, SelectNOp)) == 1


def test_flatten_nested_encoder_selectn() -> None:
    """Merge nested encoder-controlled selectn operations into one mux.

    Role:
    Model the structured ISS shape where one outer selected value is itself an
    encoder-controlled selectn from an earlier decode/control fold.

    Goal:
    Ensure the cleanup pass builds one flattened encoder/selectn pair and inserts
    combined `outer_guard & inner_guard` predicates before the nested default arm.
    """

    module = _nested_encoder_selectn_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    encoders = [op for op in module.walk() if isinstance(op, EncoderOp)]
    combined_guards = [op for op in module.walk() if isinstance(op, comb.AndOp)]
    assert len(selects) == 1
    assert len(encoders) == 1
    assert len(combined_guards) == 2
    assert len(selects[0].values) == 6


def test_compact_encoder_selectn_duplicate_values() -> None:
    """OR guards for duplicate encoder-controlled selectn values.

    Role:
    Model the structured ISS PC mux shape where several instruction cases select
    the same pass-through PC value while other cases select explicit update values.

    Goal:
    Ensure duplicate selected values are represented once, with their original case
    guards factored into a `comb.or` before the new encoder.
    """

    module = _duplicate_encoder_selectn_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    encoders = [op for op in module.walk() if isinstance(op, EncoderOp)]
    guard_ors = [op for op in module.walk() if isinstance(op, comb.OrOp)]
    assert len(selects) == 1
    assert len(encoders) == 1
    assert len(guard_ors) == 1
    assert len(selects[0].values) == 4
    assert len(encoders[0].guards) == 3


def test_partially_factor_mixed_encoder_selectn_update_subset() -> None:
    """Factor compatible update arms out of a mixed selectn.

    Role:
    Model a structured ISS mux where only some selected arms are architectural
    state updates while intervening arms are ordinary data values.

    Goal:
    Ensure the pass creates one grouped update result for the compatible subset,
    ORs the grouped case guards in the outer encoder, and keeps non-update values in
    the rebuilt outer select.
    """

    module = _mixed_update_subset_selectn_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    updates = [op for op in module.walk() if isinstance(op, StateUpdateOp)]
    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    encoders = [op for op in module.walk() if isinstance(op, EncoderOp)]
    guard_ors = [op for op in module.walk() if isinstance(op, comb.OrOp)]
    assert len(updates) == 1
    assert len(selects) == 2
    assert len(encoders) == 2
    assert sorted(len(encoder.guards) for encoder in encoders) == [1, 2]
    assert len(guard_ors) == 2


def test_partially_factor_mixed_encoder_selectn_read_subset() -> None:
    """Factor compatible read arms out of a mixed selectn.

    Role:
    Model a mux where only some arms are indexed architectural state reads and other
    arms are ordinary scalar values.

    Goal:
    Ensure the pass selects the read index inside a grouped sub-select and emits one
    `coredsl.state.read` for that subset, while keeping plain values in the rebuilt
    outer select.
    """

    module = _mixed_read_subset_selectn_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    reads = [op for op in module.walk() if isinstance(op, StateReadOp)]
    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    encoders = [op for op in module.walk() if isinstance(op, EncoderOp)]
    guard_ors = [op for op in module.walk() if isinstance(op, comb.OrOp)]
    assert len(reads) == 1
    assert len(selects) == 2
    assert len(encoders) == 2
    assert len(guard_ors) == 1


def test_factor_nested_scalar_update_value() -> None:
    """Fold nested same-state update values during selectn factorization.

    Role:
    Model a PC-like value-semantic shape where one selected update writes the result
    of another guarded update over the same scalar state.

    Goal:
    Ensure factorization combines the guards and selects plain next-state values,
    rather than leaving a `coredsl.state.update` result inside the value mux.
    """

    module = _nested_scalar_update_value_selectn_module()

    CoreDSLFactorSelectNPass().apply(Context(), module)
    module.verify()

    updates = [op for op in module.walk() if isinstance(op, StateUpdateOp)]
    selects = [op for op in module.walk() if isinstance(op, SelectNOp)]
    guard_ands = [op for op in module.walk() if isinstance(op, comb.AndOp)]
    assert len(updates) == 1
    assert len(selects) == 0
    assert len(guard_ands) == 1
    assert not isinstance(updates[0].value.owner, StateUpdateOp)


def _two_update_select_module() -> ModuleOp:
    """Return a small module with `selectn(update(X), update(X))`."""

    i2 = IntegerType(2)
    vec_ty = VectorType(i32, [4])
    block = Block(arg_types=[i1, vec_ty, i2, i2, i32, i32, i1, i1])
    selector, state, idx_a, idx_b, value_a, value_b, guard_a, guard_b = block.args
    update_a = StateUpdateOp(state, value_a, index=idx_a, guard=guard_a, result_type=vec_ty)
    update_b = StateUpdateOp(state, value_b, index=idx_b, guard=guard_b, result_type=vec_ty)
    selected = SelectNOp(selector, [update_a.out, update_b.out], result_type=vec_ty)
    block.add_op(update_a)
    block.add_op(update_b)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("factor_updates", tuple(arg.type for arg in block.args), (vec_ty,), Region(block))])


def _passthrough_update_select_module() -> ModuleOp:
    """Return a small module with `selectn(X, update(X))`."""

    i2 = IntegerType(2)
    vec_ty = VectorType(i32, [4])
    block = Block(arg_types=[i1, vec_ty, i2, i32, i1])
    selector, state, index, value, guard = block.args
    update = StateUpdateOp(state, value, index=index, guard=guard, result_type=vec_ty)
    selected = SelectNOp(selector, [state, update.out], result_type=vec_ty)
    block.add_op(update)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("factor_passthrough", tuple(arg.type for arg in block.args), (vec_ty,), Region(block))])


def _different_state_update_select_module() -> ModuleOp:
    """Return a module whose selected updates target different state values."""

    i2 = IntegerType(2)
    vec_ty = VectorType(i32, [4])
    block = Block(arg_types=[i1, vec_ty, vec_ty, i2, i2, i32, i32, i1, i1])
    selector, state_a, state_b, idx_a, idx_b, value_a, value_b, guard_a, guard_b = block.args
    update_a = StateUpdateOp(state_a, value_a, index=idx_a, guard=guard_a, result_type=vec_ty)
    update_b = StateUpdateOp(state_b, value_b, index=idx_b, guard=guard_b, result_type=vec_ty)
    selected = SelectNOp(selector, [update_a.out, update_b.out], result_type=vec_ty)
    block.add_op(update_a)
    block.add_op(update_b)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("reject_different_states", tuple(arg.type for arg in block.args), (vec_ty,), Region(block))])


def _nested_encoder_selectn_module() -> ModuleOp:
    """Return a scalar nested selectn module controlled by two encoders."""

    i2 = IntegerType(2)
    block = Block(arg_types=[i1, i1, i1, i1, i1, i32, i32, i32, i32, i32, i32])
    outer_a, outer_b, outer_c, inner_a, inner_b, outer_default, outer_value, inner_default, inner_value_a, inner_value_b, outer_tail = block.args
    inner_encoder = EncoderOp([inner_a, inner_b])
    inner_select = SelectNOp(inner_encoder.result, [inner_default, inner_value_a, inner_value_b], result_type=i32)
    outer_encoder = EncoderOp([outer_a, outer_b, outer_c])
    outer_select = SelectNOp(outer_encoder.result, [outer_default, outer_value, inner_select.result, outer_tail], result_type=i32)
    block.add_op(inner_encoder)
    block.add_op(inner_select)
    block.add_op(outer_encoder)
    block.add_op(outer_select)
    block.add_op(func.ReturnOp(outer_select.result))
    return ModuleOp([func.FuncOp.from_region("flatten_nested_selectn", tuple(arg.type for arg in block.args), (i32,), Region(block))])


def _duplicate_encoder_selectn_module() -> ModuleOp:
    """Return a scalar encoder selectn with repeated non-default values."""

    i3 = IntegerType(3)
    block = Block(arg_types=[i1, i1, i1, i1, i1, i32, i32, i32, i32])
    guard_a, guard_b, guard_c, guard_d, guard_e, default, repeated, value_b, value_d = block.args
    encoder = EncoderOp([guard_a, guard_b, guard_c, guard_d, guard_e], result_type=i3)
    selected = SelectNOp(encoder.result, [default, repeated, value_b, repeated, value_d, default], result_type=i32)
    block.add_op(encoder)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("compact_duplicate_selectn", tuple(arg.type for arg in block.args), (i32,), Region(block))])


def _mixed_update_subset_selectn_module() -> ModuleOp:
    """Return an encoder selectn mixing plain values and update-like arms."""

    i3 = IntegerType(3)
    block = Block(arg_types=[i1, i1, i1, i1, i32, i32, i32, i32, i1, i1])
    guard_a, guard_b, guard_c, guard_d, default, state, value_a, plain_b, update_guard_a, update_guard_c = block.args
    update_a = StateUpdateOp(state, value_a, guard=update_guard_a, result_type=i32)
    update_c = StateUpdateOp(state, default, guard=update_guard_c, result_type=i32)
    encoder = EncoderOp([guard_a, guard_b, guard_c, guard_d], result_type=i3)
    selected = SelectNOp(encoder.result, [default, update_a.out, plain_b, update_c.out, state], result_type=i32)
    block.add_op(update_a)
    block.add_op(update_c)
    block.add_op(encoder)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("partial_factor_mixed_selectn", tuple(arg.type for arg in block.args), (i32,), Region(block))])


def _mixed_read_subset_selectn_module() -> ModuleOp:
    """Return an encoder selectn mixing plain values and read-like arms."""

    i2 = IntegerType(2)
    vec_ty = VectorType(i32, [4])
    block = Block(arg_types=[i1, i1, i1, vec_ty, i2, i2, i32, i32])
    guard_a, guard_b, guard_c, state, index_a, index_c, default, plain_b = block.args
    read_a = StateReadOp(state, i32, index=index_a)
    read_c = StateReadOp(state, i32, index=index_c)
    encoder = EncoderOp([guard_a, guard_b, guard_c], result_type=i2)
    selected = SelectNOp(encoder.result, [default, read_a.value, plain_b, read_c.value], result_type=i32)
    block.add_op(read_a)
    block.add_op(read_c)
    block.add_op(encoder)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("partial_factor_mixed_read_selectn", tuple(arg.type for arg in block.args), (i32,), Region(block))])


def _nested_scalar_update_value_selectn_module() -> ModuleOp:
    """Return a scalar state selectn with an update-valued update operand."""

    block = Block(arg_types=[i1, i1, i1, i32, i32])
    selector, outer_guard, inner_guard, state, value = block.args
    inner_update = StateUpdateOp(state, value, guard=inner_guard, result_type=i32)
    outer_update = StateUpdateOp(state, inner_update.out, guard=outer_guard, result_type=i32)
    selected = SelectNOp(selector, [state, outer_update.out], result_type=i32)
    block.add_op(inner_update)
    block.add_op(outer_update)
    block.add_op(selected)
    block.add_op(func.ReturnOp(selected.result))
    return ModuleOp([func.FuncOp.from_region("factor_nested_scalar_update", tuple(arg.type for arg in block.args), (i32,), Region(block))])
