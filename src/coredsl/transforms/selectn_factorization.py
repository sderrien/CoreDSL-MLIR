"""CoreDSL `selectn` factorization passes.

Role:
Provide typed rewrites for the structured ISS cleanup path after control folding
has converted mutually-exclusive cases into `coredsl.selectn` dataflow.  The first
supported factorization targets value-semantic `coredsl.state.update` operations,
which are common after instruction-case updates have been hoisted and predicated.

Goal:
Move common update structure after the selection point without parsing or editing
MLIR text.  Instead of selecting between whole updated state vectors, the pass
selects only the varying update operands and emits one factored update.  Under the
CoreDSL lowering invariant that candidate update guards are mutually exclusive,
the factored update guard is the variadic OR of candidate guards.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Sequence

from xdsl.context import Context
from xdsl.dialects import arith, comb
from xdsl.dialects.builtin import IntegerAttr, ModuleOp, i1
from xdsl.ir import Block, Operation, Region, SSAValue
from xdsl.passes import ModulePass
from xdsl.pattern_rewriter import GreedyRewritePatternApplier, PatternRewriteWalker
from xdsl.transforms.dead_code_elimination import RemoveUnusedOperations, region_dce

from coredsl.ir.dialect import EncoderOp, SelectNOp, StateReadOp, StateUpdateOp


@dataclass(frozen=True)
class _UpdateArm:
    """Normalized state-update candidate for one `selectn` data operand.

    Role:
    Represent both real `coredsl.state.update` candidates and pass-through state
    values in one uniform shape for factoring.

    Goal:
    Let the rewrite treat a pass-through arm as a disabled update: it contributes no
    guard to the factored OR, while its index/value operands are filled with typed
    dummy values from a real update arm because they are irrelevant when the guard is
    false.
    """

    index: SSAValue | None
    value: SSAValue
    guard: SSAValue | None
    is_passthrough: bool


@dataclass(frozen=True)
class _PartialUpdateGroup:
    """Compatible update/pass-through arms found inside a mixed `selectn`.

    Role:
    Carry the original explicit arm positions, their encoder guards, and their
    selected values for one base state while rebuilding the surrounding mixed mux.

    Goal:
    Let the pass factor update-like subsets without requiring every arm of the
    original `selectn` to be an update or pass-through state value.
    """

    state: SSAValue
    first_update: StateUpdateOp
    indices: tuple[int, ...]
    guards: tuple[SSAValue, ...]
    values: tuple[SSAValue, ...]


@dataclass(frozen=True)
class _PartialReadGroup:
    """Compatible read arms found inside a mixed `selectn`.

    Role:
    Carry read arms that access the same architectural state with compatible result
    and index types, so their index selection can be factored into one read.

    Goal:
    Allow mixed muxes to expose one `coredsl.state.read` for a read-like subset while
    leaving unrelated values in the outer select unchanged.
    """

    state: SSAValue
    first_read: StateReadOp
    indices: tuple[int, ...]
    guards: tuple[SSAValue, ...]
    reads: tuple[StateReadOp, ...]


def factor_selectn_state_updates_in_region(region: Region) -> bool:
    """Factor eligible `selectn`-of-state-update patterns inside one region.

    Role:
    Walk a typed xDSL region recursively and rewrite local `coredsl.selectn`
    operations whose data inputs are all compatible `coredsl.state.update` results
    or the shared pass-through state value.

    Goal:
    Shrink selected state-vector dataflow by selecting update operands instead of
    selecting whole updated vectors, while leaving unsupported shapes unchanged.
    """

    changed = False
    for block in list(region.blocks):
        changed |= _factor_selectn_state_updates_in_block(block)
    return changed


def _factor_selectn_state_updates_in_block(block: Block) -> bool:
    """Factor eligible selectn operations in one block and nested regions."""

    changed = False
    for op in list(block.ops):
        for nested in op.regions:
            changed |= factor_selectn_state_updates_in_region(nested)
        if isinstance(op, SelectNOp):
            if _compact_encoder_selectn_duplicate_values(op, block):
                changed = True
                continue
            if _flatten_encoder_selectn(op, block):
                changed = True
                continue
            if _partial_factor_encoder_selectn_state_updates(op, block):
                changed = True
                continue
            changed |= _factor_selectn_state_update(op, block)
    return changed


def _compact_encoder_selectn_duplicate_values(op: SelectNOp, block: Block) -> bool:
    """Merge duplicate values in an encoder-controlled `selectn`.

    Role:
    Recognize muxes where several mutually-exclusive encoder cases select the same
    SSA value, such as many RV32I instructions that leave PC unchanged.  The rewrite
    groups those cases by selected value and ORs their original guards before the
    encoder.

    Goal:
    Reduce redundant `selectn` arms before decode/control hardware slicing, so the
    sliced selector computes fewer cases.  This relies on the structured CoreDSL
    decode invariant that instruction/control guards feeding these muxes are
    mutually exclusive: duplicate explicit arms can be ORed together, and explicit
    arms equal to the default value can be dropped because no other case can fire
    with them.
    """

    encoder = op.selector.owner
    if not isinstance(encoder, EncoderOp):
        return False
    guards = list(encoder.guards)
    values = list(op.values)
    if len(values) != len(guards) + 1:
        return False
    default_value = values[0]
    grouped_values: list[SSAValue] = []
    grouped_guards: list[list[SSAValue]] = []
    changed = False
    for guard, value in zip(guards, values[1:], strict=True):
        if value is default_value:
            changed = True
            continue
        for index, existing in enumerate(grouped_values):
            if value is existing:
                grouped_guards[index].append(guard)
                changed = True
                break
        else:
            grouped_values.append(value)
            grouped_guards.append([guard])
    if not changed:
        return False

    compact_guards: list[SSAValue] = []
    for guard_group in grouped_guards:
        if len(guard_group) == 1:
            compact_guards.append(guard_group[0])
            continue
        guard_or = comb.OrOp(guard_group, i1)
        block.insert_op_before(guard_or, op)
        compact_guards.append(guard_or.result)

    compact_encoder = EncoderOp(compact_guards)
    block.insert_op_before(compact_encoder, op)
    compact_select = SelectNOp(compact_encoder.result, [default_value, *grouped_values], result_type=op.result.type)
    compact_select.result.name_hint = op.result.name_hint
    block.insert_op_before(compact_select, op)
    op.result.replace_all_uses_with(compact_select.result)
    block.erase_op(op)
    _erase_if_dead(block, encoder)
    return True


def _flatten_encoder_selectn(op: SelectNOp, block: Block) -> bool:
    """Merge nested encoder-controlled `selectn` values into one select.

    Role:
    Recognize patterns where an outer `coredsl.selectn` chooses one arm that is
    itself produced by another `coredsl.selectn`, and both selects are controlled by
    `coredsl.encoder` results.

    Goal:
    Preserve priority semantics while removing cascaded muxes.  For an outer arm
    guarded by `go` that contains `selectn(encoder(gi...), [d, vi...])`, the
    flattened guard/value sequence becomes `(go & gi) -> vi` for every inner guard,
    followed by `go -> d` for the nested default.  This ensures the nested default
    is selected only when the outer arm is active and no inner guard fires.
    """

    outer_encoder = op.selector.owner
    if not isinstance(outer_encoder, EncoderOp):
        return False
    outer_guards = list(outer_encoder.guards)
    outer_values = list(op.values)
    if len(outer_values) != len(outer_guards) + 1:
        return False

    flattened_guards: list[SSAValue] = []
    flattened_values: list[SSAValue] = []
    nested_ops: list[SelectNOp] = []
    changed = False
    default_value = outer_values[0]

    default_inner = default_value.owner
    if isinstance(default_inner, SelectNOp) and isinstance(default_inner.selector.owner, EncoderOp):
        inner_guards = list(default_inner.selector.owner.guards)
        inner_values = list(default_inner.values)
        if len(inner_values) == len(inner_guards) + 1 and all(value.type == op.result.type for value in inner_values):
            changed = True
            nested_ops.append(default_inner)
            default_value = inner_values[0]
            no_outer_guard = _insert_none_of_guards_before(block, op, outer_guards)
            for inner_guard, inner_value in zip(inner_guards, inner_values[1:], strict=True):
                combined = comb.AndOp([no_outer_guard, inner_guard], i1)
                block.insert_op_before(combined, op)
                flattened_guards.append(combined.result)
                flattened_values.append(inner_value)

    for outer_guard, outer_value in zip(outer_guards, outer_values[1:], strict=True):
        inner = outer_value.owner
        if not isinstance(inner, SelectNOp) or not isinstance(inner.selector.owner, EncoderOp):
            flattened_guards.append(outer_guard)
            flattened_values.append(outer_value)
            continue
        inner_guards = list(inner.selector.owner.guards)
        inner_values = list(inner.values)
        if len(inner_values) != len(inner_guards) + 1 or any(value.type != op.result.type for value in inner_values):
            flattened_guards.append(outer_guard)
            flattened_values.append(outer_value)
            continue
        changed = True
        nested_ops.append(inner)
        for inner_guard, inner_value in zip(inner_guards, inner_values[1:], strict=True):
            combined = comb.AndOp([outer_guard, inner_guard], i1)
            block.insert_op_before(combined, op)
            flattened_guards.append(combined.result)
            flattened_values.append(inner_value)
        flattened_guards.append(outer_guard)
        flattened_values.append(inner_values[0])

    if not changed:
        return False
    if all(value is default_value for value in flattened_values):
        op.result.replace_all_uses_with(default_value)
        block.erase_op(op)
        return True
    encoder = EncoderOp(flattened_guards)
    block.insert_op_before(encoder, op)
    select = SelectNOp(encoder.result, [default_value, *flattened_values], result_type=op.result.type)
    select.result.name_hint = op.result.name_hint
    block.insert_op_before(select, op)
    op.result.replace_all_uses_with(select.result)
    block.erase_op(op)
    for nested in nested_ops:
        selector_owner = nested.selector.owner
        _erase_if_dead(block, nested)
        if isinstance(selector_owner, EncoderOp):
            _erase_if_dead(block, selector_owner)
    return True


def _partial_factor_encoder_selectn_state_updates(op: SelectNOp, block: Block) -> bool:
    """Factor compatible update subsets out of a mixed encoder `selectn`.

    Role:
    Decompose a mux whose arms are not all state updates by grouping compatible
    update/pass-through arms into smaller update-only sub-muxes.  Each sub-mux is
    factored to one `coredsl.state.update`, and the original mixed mux is rebuilt
    with a single OR-guarded arm for that grouped update result.

    Goal:
    Recover update factorization in realistic structured ISS muxes that mix plain
    arithmetic/data values with architectural state-update values, without adding
    text-based MLIR parsing or changing unsupported arms.
    """

    encoder = op.selector.owner
    if not isinstance(encoder, EncoderOp):
        return False
    guards = list(encoder.guards)
    values = list(op.values)
    if len(values) != len(guards) + 1:
        return False

    update_groups = _collect_partial_update_groups(guards, values[1:])
    read_groups = _collect_partial_read_groups(guards, values[1:])
    if not update_groups and not read_groups:
        return False
    grouped_indices = {index for group in update_groups for index in group.indices} | {index for group in read_groups for index in group.indices}

    group_results: dict[int, tuple[SSAValue, SSAValue]] = {}
    for group in update_groups:
        group_guard = _insert_or_if_needed(block, op, group.guards)
        group_value = _insert_factored_state_update_group(block, op, group)
        if group_guard is None or group_value is None:
            return False
        group_results[group.indices[0]] = (group_guard, group_value)
    for group in read_groups:
        group_guard = _insert_or_if_needed(block, op, group.guards)
        group_value = _insert_factored_state_read_group(block, op, group)
        if group_guard is None or group_value is None:
            return False
        group_results[group.indices[0]] = (group_guard, group_value)

    rebuilt_guards: list[SSAValue] = []
    rebuilt_values: list[SSAValue] = []
    for index, (guard, value) in enumerate(zip(guards, values[1:], strict=True)):
        if index in group_results:
            group_guard, group_value = group_results[index]
            rebuilt_guards.append(group_guard)
            rebuilt_values.append(group_value)
            continue
        if index in grouped_indices:
            continue
        rebuilt_guards.append(guard)
        rebuilt_values.append(value)

    if len(rebuilt_values) == len(values) - 1:
        return False
    rebuilt_encoder = EncoderOp(rebuilt_guards)
    block.insert_op_before(rebuilt_encoder, op)
    rebuilt_select = SelectNOp(rebuilt_encoder.result, [values[0], *rebuilt_values], result_type=op.result.type)
    rebuilt_select.result.name_hint = op.result.name_hint
    block.insert_op_before(rebuilt_select, op)
    op.result.replace_all_uses_with(rebuilt_select.result)
    block.erase_op(op)
    _erase_if_dead(block, encoder)
    return True


def _collect_partial_update_groups(guards: Sequence[SSAValue], values: Sequence[SSAValue]) -> tuple[_PartialUpdateGroup, ...]:
    """Return useful compatible update groups from explicit select arms.

    Role:
    Classify explicit encoder arms by the base architectural state updated by their
    selected `coredsl.state.update`.  Pass-through arms are added to an existing
    group when their SSA value is exactly that group's base state.

    Goal:
    Keep partial factoring conservative: incompatible updates, singleton groups, and
    pass-through values without a matching update group remain in the outer mux.
    """

    mutable: list[tuple[SSAValue, StateUpdateOp, list[int], list[SSAValue], list[SSAValue]]] = []
    deferred_passthrough: list[tuple[int, SSAValue, SSAValue]] = []

    for index, (guard, value) in enumerate(zip(guards, values, strict=True)):
        owner = value.owner
        if isinstance(owner, StateUpdateOp):
            for group_state, first_update, indices, group_guards, group_values in mutable:
                if owner.state is group_state and _compatible_state_update(owner, first_update):
                    indices.append(index)
                    group_guards.append(guard)
                    group_values.append(value)
                    break
            else:
                mutable.append((owner.state, owner, [index], [guard], [value]))
            continue
        deferred_passthrough.append((index, guard, value))

    for index, guard, value in deferred_passthrough:
        for group_state, _first_update, indices, group_guards, group_values in mutable:
            if value is group_state:
                indices.append(index)
                group_guards.append(guard)
                group_values.append(value)
                break

    groups: list[_PartialUpdateGroup] = []
    for group_state, first_update, indices, group_guards, group_values in mutable:
        if len(indices) < 2:
            continue
        ordered = sorted(zip(indices, group_guards, group_values, strict=True), key=lambda item: item[0])
        groups.append(
            _PartialUpdateGroup(
                group_state,
                first_update,
                tuple(item[0] for item in ordered),
                tuple(item[1] for item in ordered),
                tuple(item[2] for item in ordered),
            )
        )
    return tuple(groups)


def _collect_partial_read_groups(guards: Sequence[SSAValue], values: Sequence[SSAValue]) -> tuple[_PartialReadGroup, ...]:
    """Return useful compatible read groups from explicit select arms.

    Role:
    Classify unguarded `coredsl.state.read` arms by base state and compatible access
    shape.  Guarded reads are left untouched because their passthrough semantics need
    a separate legality proof.

    Goal:
    Enable partial factoring of read-only subsets without changing unrelated arms or
    relying on textual operation matching.
    """

    mutable: list[tuple[SSAValue, StateReadOp, list[int], list[SSAValue], list[StateReadOp]]] = []
    for index, (guard, value) in enumerate(zip(guards, values, strict=True)):
        owner = value.owner
        if not isinstance(owner, StateReadOp):
            continue
        if owner.guard is not None or owner.passthru is not None:
            continue
        for group_state, first_read, indices, group_guards, group_reads in mutable:
            if owner.state is group_state and _compatible_state_read(owner, first_read):
                indices.append(index)
                group_guards.append(guard)
                group_reads.append(owner)
                break
        else:
            mutable.append((owner.state, owner, [index], [guard], [owner]))

    groups: list[_PartialReadGroup] = []
    for group_state, first_read, indices, group_guards, group_reads in mutable:
        if len(indices) < 2:
            continue
        ordered = sorted(zip(indices, group_guards, group_reads, strict=True), key=lambda item: item[0])
        groups.append(
            _PartialReadGroup(
                group_state,
                first_read,
                tuple(item[0] for item in ordered),
                tuple(item[1] for item in ordered),
                tuple(item[2] for item in ordered),
            )
        )
    return tuple(groups)


def _compatible_state_update(candidate: StateUpdateOp, reference: StateUpdateOp) -> bool:
    """Return whether two updates can participate in the same factorization."""

    if (candidate.index is not None) != (reference.index is not None):
        return False
    if candidate.value.type != reference.value.type:
        return False
    if _state_update_lanes(candidate) != _state_update_lanes(reference):
        return False
    if candidate.index is not None and reference.index is not None and candidate.index.type != reference.index.type:
        return False
    return True


def _compatible_state_read(candidate: StateReadOp, reference: StateReadOp) -> bool:
    """Return whether two reads can participate in the same factorization."""

    if (candidate.index is not None) != (reference.index is not None):
        return False
    if candidate.value.type != reference.value.type:
        return False
    if _state_read_lanes(candidate) != _state_read_lanes(reference):
        return False
    if candidate.index is not None and reference.index is not None and candidate.index.type != reference.index.type:
        return False
    return True


def _insert_factored_state_update_group(block: Block, insertion_point: Operation, group: _PartialUpdateGroup) -> SSAValue | None:
    """Insert one factored update representing a grouped update sub-select.

    Role:
    Build the same result that a fully update-only `selectn` factorization would
    produce, but without materializing a temporary nested select operation that would
    immediately be erased.

    Goal:
    Share the existing update-arm normalization and operand-selection helpers while
    giving the mixed outer mux one SSA value for the whole grouped update subset.
    """

    nested_values = [group.state, *group.values]
    indexed = group.first_update.index is not None
    real_updates = [value.owner for value in group.values if isinstance(value.owner, StateUpdateOp)]
    real_guards = [update.guard for update in real_updates]
    if any(guard is not None for guard in real_guards) and any(guard is None for guard in real_guards):
        return None
    if any(value is group.state for value in group.values) and any(guard is None for guard in real_guards):
        return None
    arms = _normalize_update_arms(nested_values, group.state, indexed, group.first_update, block, insertion_point)
    if arms is None:
        return None

    grouped_encoder = EncoderOp(group.guards)
    block.insert_op_before(grouped_encoder, insertion_point)
    selected_index = None
    if indexed:
        index_values = [arm.index for arm in arms]
        if any(index is None for index in index_values):
            return None
        typed_index_values = [index for index in index_values if index is not None]
        selected_index = _insert_selectn_if_needed(block, insertion_point, grouped_encoder.result, typed_index_values)
        if selected_index is None:
            return None

    selected_value = _insert_selectn_if_needed(block, insertion_point, grouped_encoder.result, [arm.value for arm in arms])
    if selected_value is None:
        return None
    selected_guard = _insert_factored_guard_or(block, insertion_point, [arm.guard for arm in arms if arm.guard is not None])
    factored = StateUpdateOp(group.state, selected_value, index=selected_index, guard=selected_guard, result_type=group.state.type, lanes=_state_update_lanes(group.first_update))
    block.insert_op_before(factored, insertion_point)
    return factored.out


def _insert_factored_state_read_group(block: Block, insertion_point: Operation, group: _PartialReadGroup) -> SSAValue | None:
    """Insert one read representing a grouped read sub-select.

    Role:
    Select only the varying read index for compatible read arms, then emit one
    `coredsl.state.read` from the shared base state.

    Goal:
    Avoid whole-value muxing for read-like subsets inside mixed selectns while
    preserving unsupported guarded-read arms unchanged.
    """

    grouped_encoder = EncoderOp(group.guards)
    block.insert_op_before(grouped_encoder, insertion_point)
    selected_index = None
    if group.first_read.index is not None:
        index_values = [group.first_read.index, *[read.index for read in group.reads]]
        if any(index is None for index in index_values):
            return None
        typed_index_values = [index for index in index_values if index is not None]
        selected_index = _insert_selectn_if_needed(block, insertion_point, grouped_encoder.result, typed_index_values)
        if selected_index is None:
            return None
    factored = StateReadOp(group.state, group.first_read.value.type, index=selected_index, lanes=_state_read_lanes(group.first_read))
    block.insert_op_before(factored, insertion_point)
    return factored.value


def _insert_none_of_guards_before(block: Block, insertion_point: Operation, guards: Sequence[SSAValue]) -> SSAValue:
    """Insert a predicate that is true when none of `guards` is true.

    Role:
    Preserve semantics when flattening a nested selectn that appears as the default
    value of another encoder-controlled selectn.

    Goal:
    Ensure inner default-arm candidates are selectable only on the outer default
    path, i.e. when no outer encoder guard fires.
    """

    if len(guards) == 1:
        any_guard = guards[0]
    else:
        any_op = comb.OrOp(list(guards), i1)
        block.insert_op_before(any_op, insertion_point)
        any_guard = any_op.result
    true_op = arith.ConstantOp(IntegerAttr(1, i1), i1)
    block.insert_op_before(true_op, insertion_point)
    not_op = comb.XorOp([any_guard, true_op.result], i1)
    block.insert_op_before(not_op, insertion_point)
    return not_op.result


def _erase_if_dead(block: Block, op: Operation) -> bool:
    """Erase one operation from `block` if all its results are unused.

    Role:
    Clean up nested `selectn`/`encoder` operations immediately after flattening,
    instead of relying on a later generic DCE pass whose behavior can vary with
    custom CoreDSL operation traits.

    Goal:
    Guarantee that a successfully flattened nested select leaves one visible
    `coredsl.selectn` in the local block.
    """

    if op.parent_block() is not block:
        return False
    if any(result.uses.get_length() for result in op.results):
        return False
    block.erase_op(op)
    return True


def _factor_selectn_state_update(op: SelectNOp, block: Block) -> bool:
    """Rewrite one `selectn` of compatible state updates, if possible.

    Role:
    Recognize patterns like `selectn(sel, update(X,...), update(X,...))` and build a
    single `coredsl.state.update` using selected index/value operands.

    Goal:
    Preserve value semantics while avoiding artificial whole-vector muxing.  Guard
    factorization uses OR, relying on the structured ISS invariant that candidate
    update guards are already mutually exclusive with the selected case.
    """

    values = list(op.values)
    updates = [value.owner for value in values if isinstance(value.owner, StateUpdateOp)]
    if not updates:
        return False
    first_update = updates[0]
    state = first_update.state
    indexed = first_update.index is not None
    if indexed and first_update.index is None:
        return False

    real_guards = [update.guard for update in updates]
    guarded = any(guard is not None for guard in real_guards)
    has_passthrough = any(value is state for value in values)
    if guarded and any(guard is None for guard in real_guards):
        return False
    if has_passthrough and any(guard is None for guard in real_guards):
        return False

    arms = _normalize_update_arms(values, state, indexed, first_update, block, op)
    if arms is None:
        return False

    selected_index = None
    if indexed:
        index_values = [arm.index for arm in arms]
        if any(index is None for index in index_values):
            return False
        typed_index_values = [index for index in index_values if index is not None]
        selected_index = _insert_selectn_if_needed(block, op, op.selector, typed_index_values)
        if selected_index is None:
            return False

    selected_value = _insert_selectn_if_needed(block, op, op.selector, [arm.value for arm in arms])
    if selected_value is None:
        return False
    selected_guard = _insert_factored_guard_or(block, op, [arm.guard for arm in arms if arm.guard is not None])

    factored = StateUpdateOp(state, selected_value, index=selected_index, guard=selected_guard, result_type=op.result.type, lanes=_state_update_lanes(first_update))
    factored.out.name_hint = op.result.name_hint
    block.insert_op_before(factored, op)
    op.result.replace_all_uses_with(factored.out)
    block.erase_op(op)
    return True


def _normalize_update_arms(
    values: Sequence[SSAValue],
    state: SSAValue,
    indexed: bool,
    first_update: StateUpdateOp,
    block: Block,
    insertion_point: Operation,
) -> tuple[_UpdateArm, ...] | None:
    """Return factorizable update arms for one `selectn`, or `None`.

    Role:
    Check that every selected value is either a real update of the same state value
    or the exact pass-through state value.

    Goal:
    Keep the rewrite conservative: it refuses mismatched base states, mixed
    indexed/scalar updates, and pass-through-only patterns that do not provide dummy
    index/value operands for a disabled update arm.
    """

    if indexed:
        if first_update.index is None:
            return None
        dummy_index = first_update.index
    else:
        dummy_index = None
    dummy_value = _strip_nested_update_value_for_dummy(state, first_update.value)

    arms: list[_UpdateArm] = []
    for value in values:
        owner = value.owner
        if isinstance(owner, StateUpdateOp):
            if owner.state is not state:
                return None
            if (owner.index is not None) != indexed:
                return None
            if owner.value.type != dummy_value.type:
                return None
            if _state_update_lanes(owner) != _state_update_lanes(first_update):
                return None
            if indexed and owner.index is not None and owner.index.type != dummy_index.type:
                return None
            normalized_value, normalized_guard = _normalize_nested_update_value(state, owner.value, owner.guard, block, insertion_point)
            arms.append(_UpdateArm(owner.index, normalized_value, normalized_guard, False))
            continue
        if value is not state:
            return None
        arms.append(_UpdateArm(dummy_index, dummy_value, None, True))
    return tuple(arms)


def _normalize_nested_update_value(
    state: SSAValue,
    value: SSAValue,
    guard: SSAValue | None,
    block: Block,
    insertion_point: Operation,
) -> tuple[SSAValue, SSAValue | None]:
    """Fold scalar nested update values into one update guard/value pair.

    Role:
    Simplify value-semantic shapes such as `update(S, update(S, v, g2), g1)` while
    normalizing selected update arms.

    Goal:
    Prevent nested whole-state update results from becoming data operands of the
    selected update-value mux.  The rewrite is exact for scalar same-state updates:
    the nested value becomes `v` and the effective guard becomes `g1 & g2`.
    """

    current_value = value
    current_guard = guard
    while True:
        owner = current_value.owner
        if not isinstance(owner, StateUpdateOp):
            return current_value, current_guard
        if owner.state is not state or owner.index is not None or owner.lanes is not None:
            return current_value, current_guard
        if owner.out.type != state.type or owner.value.type != state.type:
            return current_value, current_guard
        current_guard = _combine_update_guards(current_guard, owner.guard, block, insertion_point)
        current_value = owner.value


def _strip_nested_update_value_for_dummy(state: SSAValue, value: SSAValue) -> SSAValue:
    """Return a non-update scalar value for irrelevant disabled update operands."""

    current_value = value
    while True:
        owner = current_value.owner
        if not isinstance(owner, StateUpdateOp):
            return current_value
        if owner.state is not state or owner.index is not None or owner.lanes is not None:
            return current_value
        if owner.out.type != state.type or owner.value.type != state.type:
            return current_value
        current_value = owner.value


def _combine_update_guards(
    lhs: SSAValue | None,
    rhs: SSAValue | None,
    block: Block,
    insertion_point: Operation,
) -> SSAValue | None:
    """Return the conjunction of two optional update guards."""

    if lhs is None:
        return rhs
    if rhs is None or rhs is lhs:
        return lhs
    guard_and = comb.AndOp([lhs, rhs], i1)
    block.insert_op_before(guard_and, insertion_point)
    return guard_and.result


def _state_update_lanes(op: StateUpdateOp) -> int:
    """Return the contiguous-vector lane count on one state update."""

    if op.lanes is None:
        return 1
    return int(op.lanes.data)


def _state_read_lanes(op: StateReadOp) -> int:
    """Return the contiguous-vector lane count on one state read."""

    if op.lanes is None:
        return 1
    return int(op.lanes.data)


def _insert_selectn_if_needed(block: Block, insertion_point: Operation, selector: SSAValue, values: Sequence[SSAValue]) -> SSAValue | None:
    """Return a common value or insert an indexed `selectn` before an op.

    Role:
    Avoid creating redundant operand muxes when all update arms already use the same
    SSA value for one factored operand.

    Goal:
    Duplicate `coredsl.selectn` only for operands that actually vary across selected
    arms, matching the intended factorization shape.
    """

    if not values:
        return None
    first = values[0]
    if all(value is first for value in values):
        return first
    if any(value.type != first.type for value in values):
        return None
    select = SelectNOp(selector, values, result_type=first.type)
    select.result.name_hint = getattr(first, "name_hint", None)
    block.insert_op_before(select, insertion_point)
    return select.result


def _insert_factored_guard_or(block: Block, insertion_point: Operation, guards: Sequence[SSAValue]) -> SSAValue | None:
    """Return the factored update guard for mutually-exclusive candidate guards.

    Role:
    Combine real update guards with variadic `comb.or`; pass-through arms contribute
    no guard because they are disabled updates.

    Goal:
    Encode the CoreDSL lowering invariant requested by the user: selected update
    guards are mutually exclusive, so the factored guard can be their OR instead of
    another indexed `selectn`.
    """

    unique_guards = _unique_values(guards)
    if not unique_guards:
        return None
    if len(unique_guards) == 1:
        return unique_guards[0]
    guard_or = comb.OrOp(unique_guards, i1)
    block.insert_op_before(guard_or, insertion_point)
    return guard_or.result


def _insert_or_if_needed(block: Block, insertion_point: Operation, guards: Sequence[SSAValue]) -> SSAValue | None:
    """Return one guard or insert an OR for several guards.

    Role:
    Build the outer guard used when several original encoder cases are collapsed
    into one grouped update arm.

    Goal:
    Keep grouped mixed-select rebuilding explicit and typed while avoiding redundant
    one-input OR operations.
    """

    unique_guards = _unique_values(guards)
    if not unique_guards:
        return None
    if len(unique_guards) == 1:
        return unique_guards[0]
    guard_or = comb.OrOp(unique_guards, i1)
    block.insert_op_before(guard_or, insertion_point)
    return guard_or.result


def _unique_values(values: Sequence[SSAValue]) -> tuple[SSAValue, ...]:
    """Return SSA values in first-seen order without duplicates."""

    out: list[SSAValue] = []
    for value in values:
        if any(value is existing for existing in out):
            continue
        out.append(value)
    return tuple(out)


@dataclass(frozen=True)
class CoreDSLFactorSelectNPass(ModulePass):
    """Factor selected state updates out of indexed CoreDSL selectn operations.

    Role:
    Expose a reusable module pass for artifact cleanup and tests.

    Goal:
    Apply the typed factorization and then remove the now-unused original selected
    update operations through xDSL dead-code elimination.
    """

    name = "coredsl-factor-selectn"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        changed = False
        while factor_selectn_state_updates_in_region(op.body):
            changed = True
        if changed:
            pattern = GreedyRewritePatternApplier([RemoveUnusedOperations()])
            PatternRewriteWalker(pattern, post_walk_func=region_dce).rewrite_region(op.body)


__all__ = [
    "CoreDSLFactorSelectNPass",
    "factor_selectn_state_updates_in_region",
]
