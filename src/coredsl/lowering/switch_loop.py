"""CoreDSL simulator-loop MLIR lowering.

Role:
Build an inspectable MLIR artifact for a CoreDSL ISS model where the simulator
control structure is explicit: a global run loop fetches instruction words and a
    nested `scf.index_switch` tree dispatches to the selected CoreDSL instruction.

Goal:
Materialize the loop + switch/case decode pattern in MLIR, using only typed
CoreDSL model information (`InstructionSpec.encoding.mask/match/fields`).  The
artifact complements the scheduler-facing OHLS lowering: instruction behavior is
kept in `coredsl.exec_instruction` bodies, and decode leaves connect to those
bodies with typed `coredsl.exec_dispatch` operations rather than text labels.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import sys
from typing import Callable, Mapping, Sequence

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.context import Context
from xdsl.dialects import arith, comb, func, scf, vector
from xdsl.dialects.builtin import ArrayAttr, DenseArrayBase, IndexType, IntegerAttr, IntegerType, ModuleOp, StringAttr, VectorType, i1, i32, i64
from xdsl.ir import Attribute, Block, BlockArgument, Operation, Region, SSAValue
from xdsl.traits import Pure

from coredsl.parser.ast import SourceFile

from coredsl.transforms.decode_simplification import CoreDSLMergeExtractMatchAnyPass
from coredsl.ir.dialect import DecodeCaseAttr, EncoderOp, ExecutableInstructionOp, ExecutableYieldOp, ExtractMatchAnyOp, PcAdvanceOp, SelectNOp, StateReadOp, StateUpdateOp
from .executable import lower_source_to_executable_coredsl_module
from coredsl.model.iss_model import FieldSpec, InstructionSpec, IssModel, build_iss_model, with_state_depth_overrides
from .semantic import CoreDSLLoweringError


_SWITCH_CASE_MNEMONICS_ATTR = "coredsl.case_mnemonics"


@dataclass(frozen=True)
class DecodeStepResult:
    """Result of one structured decode/execute subtree.

    Role:
    Carry the selected-instruction flag together with the array-state SSA values
    that result from inlining a matched executable instruction body.

    Goal:
    Let `scf.index_switch` and `scf.if` regions yield full ISS state instead of
    using `coredsl.exec_dispatch` placeholders.
    """

    matched: SSAValue
    state_values: tuple[SSAValue, ...]


@dataclass(frozen=True)
class InlinedInstructionResult:
    """State and PC-write metadata produced by one inlined instruction body.

    Role:
    Carry the executable instruction's architectural state results together with an
    explicit predicate indicating whether the behavior assigned PC.

    Goal:
    Let implicit PC fall-through use assignment information rather than comparing
    PC values, which is incorrect when a branch target equals the original PC.
    """

    state_values: tuple[SSAValue, ...]
    pc_written: SSAValue


def lower_source_to_switch_loop_coredsl_module(
    source: SourceFile,
    *,
    isa_name: str | None = None,
    state_depth_overrides: Mapping[str, int] | None = None,
) -> ModuleOp:
    """Lower a CoreDSL source file to executable CoreDSL plus switch-loop MLIR.

    Role:
    Start from the existing executable CoreDSL lowering so every instruction body
    remains available as `coredsl.exec_instruction`, then append a module-level
    simulator function whose loop and decode dispatch are explicit SCF ops.

    Goal:
    Provide a concrete MLIR artifact for users to inspect when debugging decoder
    generation, without changing the OHLS scheduler input artifact.
    """

    model = with_state_depth_overrides(build_iss_model(source, isa_name=isa_name), state_depth_overrides)
    module = lower_source_to_executable_coredsl_module(
        source,
        isa_name=isa_name,
        state_depth_overrides=state_depth_overrides,
    )
    instructions = _executable_instruction_map(module)
    run = _lower_run_function(model, instructions)
    _hoist_structured_iss_side_effect_free_ops(run)
    module.body.block.add_op(run)
    CoreDSLMergeExtractMatchAnyPass().apply(Context(), module)
    _hoist_structured_iss_side_effect_free_ops(run)
    module.verify()
    return module


def _executable_instruction_map(module: ModuleOp) -> dict[str, ExecutableInstructionOp]:
    """Return executable instruction ops keyed by CoreDSL instruction name."""

    out: dict[str, ExecutableInstructionOp] = {}
    for op in module.walk():
        if not isinstance(op, ExecutableInstructionOp):
            continue
        name = op.instruction_name.data
        if name in out:
            raise CoreDSLLoweringError(f"duplicate executable instruction body for '{name}'")
        out[name] = op
    return out


def _state_value_types(model: IssModel) -> tuple[tuple[str, Attribute], ...]:
    """Return executable CoreDSL state-value arguments in model order."""

    return tuple((state.name, VectorType(state.type, [state.depth]) if state.depth > 1 else state.type) for state in model.state)


def _hoist_structured_iss_side_effect_free_ops(function: func.FuncOp) -> None:
    """Hoist speculatable decode/data ops before structured case control.

    Role:
    Perform a conservative local code-motion pass over the generated structured
    ISS function after instruction bodies have been inlined.

    Goal:
    Expose common decode and read computations before `scf.index_switch` / `scf.if`
    regions without changing state updates or memory side effects.  The pass keeps
    `comb.extract`, `comb.concat`, `coredsl.extract_match_any`, and
    `coredsl.state.read` as-is; it only moves them when all operands already
    dominate the insertion point.
    """

    changed = True
    while changed:
        changed = _hoist_in_region(function.body)
        changed |= _cleanup_structured_iss_region(function.body)


def _cleanup_structured_iss_region(region: Region) -> bool:
    """Simplify typed structured-ISS regions after local code motion.

    Role:
    Apply narrowly-scoped cleanup that xDSL's generic canonicalization currently
    misses for the CoreDSL simulator artifact: repeated pure decode/data ops in
    one block and `scf.if` operations whose branches are pure pass-through yields.

    Goal:
    Keep the inspectable structured ISS readable without text rewriting or unsafe
    control simplification.  The cleanup only uses typed operations and only folds
    conditionals that yield the same SSA values from both branches.
    """

    changed = False
    for block in list(region.blocks):
        changed |= _cleanup_structured_iss_block(block)
    return changed


def _cleanup_structured_iss_block(block: Block) -> bool:
    """CSE local pure ops and fold pass-through `scf.if` ops in one block."""

    changed = False
    known: dict[tuple[str, tuple[SSAValue, ...], tuple[Attribute, ...]], list[Operation]] = {}
    for op in list(block.ops):
        for nested in op.regions:
            changed |= _cleanup_structured_iss_region(nested)
        if isinstance(op, scf.IfOp) and (
            _fold_identical_yield_if(op, block)
            or _fold_yield_only_select_if(op, block)
            or _fold_single_arm_guarded_yield_if(op, block)
        ):
            changed = True
            continue
        if isinstance(op, scf.IndexSwitchOp) and (_fold_yield_only_index_switch(op, block) or _fold_yield_only_index_switch_cases(op, block)):
            changed = True
            continue
        if not _can_local_cse_op(op):
            continue
        key = (str(op.name), tuple(op.operands), tuple(op.result_types))
        replacement = next((candidate for candidate in known.get(key, ()) if _same_local_cse_op(candidate, op)), None)
        if replacement is None:
            known.setdefault(key, []).append(op)
            continue
        for old, new in zip(op.results, replacement.results, strict=True):
            old.replace_all_uses_with(new)
        block.erase_op(op)
        changed = True
    return changed


def _can_local_cse_op(op: Operation) -> bool:
    """Return whether an operation is safe to common within one block.

    Role:
    Restrict local CSE to side-effect-free operations already allowed by the
    structured ISS hoist pass, plus `coredsl.state.read`
    whose operands fully encode their value-semantic state dependencies.

    Goal:
    Remove repeated register-file reads and decode predicates without crossing
    memory operations, function calls, or structured control semantics.
    """

    if op.regions or op.successors or not op.results:
        return False
    return _can_hoist_op(op)


def _same_local_cse_op(lhs: Operation, rhs: Operation) -> bool:
    """Return whether two local CSE candidates compute the same typed value."""

    return (
        lhs.name == rhs.name
        and lhs.attributes == rhs.attributes
        and lhs.properties == rhs.properties
        and lhs.operands == rhs.operands
        and lhs.result_types == rhs.result_types
    )


def _fold_identical_yield_if(op: scf.IfOp, block: Block) -> bool:
    """Erase an `scf.if` whose true and false branches yield identical values.

    Role:
    Remove control shells left after branch-local updates have been if-converted
    into guarded value operations in the parent block.

    Goal:
    Preserve semantics conservatively: a conditional is folded only when both
    branches contain no operation except `scf.yield` and each result position
    yields the exact same SSA value on both paths.
    """

    if not op.results or not op.false_region.blocks:
        return False
    true_values = _yield_only_operands(op.true_region)
    false_values = _yield_only_operands(op.false_region)
    if true_values is None or false_values is None:
        return False
    if len(true_values) != len(op.results) or true_values != false_values:
        return False
    for result, value in zip(op.results, true_values, strict=True):
        result.replace_all_uses_with(value)
    block.erase_op(op)
    return True


def _fold_yield_only_select_if(op: scf.IfOp, block: Block) -> bool:
    """Fold two-arm yield-only selectors into already guarded values.

    Role:
    Remove decode/control `scf.if` nodes after their useful state updates have
    been represented as guarded SSA values in the parent block.

    Goal:
    Preserve the selected result values without inventing PHI-like text handling:
    boolean match results may become the typed condition, unchanged results stay
    unchanged, and array results may become a guarded update only when its guard
    structurally contains the condition and its false-path array matches the false
    yield modulo pure state dependency markers.
    """

    if not op.results or not op.false_region.blocks:
        return False
    true_values = _yield_only_operands(op.true_region)
    false_values = _yield_only_operands(op.false_region)
    if true_values is None or false_values is None:
        return False
    if len(true_values) != len(op.results) or len(false_values) != len(op.results):
        return False
    replacements: list[SSAValue] = []
    for true_value, false_value in zip(true_values, false_values, strict=True):
        replacement = _select_if_replacement(block, op, op.cond, true_value, false_value)
        if replacement is None:
            return False
        replacements.append(replacement)
    if all(result is replacement for result, replacement in zip(op.results, replacements, strict=True)):
        return False
    for result, replacement in zip(op.results, replacements, strict=True):
        result.replace_all_uses_with(replacement)
    block.erase_op(op)
    return True


def _select_if_replacement(block: Block, op: scf.IfOp, condition: SSAValue, true_value: SSAValue, false_value: SSAValue) -> SSAValue | None:
    """Return a typed replacement for one yield-only `scf.if` result."""

    if true_value is false_value:
        return true_value
    if _bool_constant_value(true_value) is True and _bool_constant_value(false_value) is False:
        return condition
    true_root = _state_update_chain_root(true_value)
    false_root = _state_update_chain_root(false_value)
    if true_root is not None and true_root is false_root:
        return _insert_guarded_selectn_before(block, op, true_root, [condition], [true_value])
    if _selectn_is_guarded_passthrough(true_value, false_value, condition):
        return true_value
    if _selectn_is_guarded_passthrough(false_value, true_value, condition):
        return false_value
    true_owner = true_value.owner
    if (
        isinstance(true_owner, StateUpdateOp)
        and true_owner.guard is not None
        and _guard_depends_on_value(true_owner.guard, condition)
        and _strip_state_passthrough(true_owner.state) is _strip_state_passthrough(false_value)
    ):
        return true_value
    false_owner = false_value.owner
    if (
        isinstance(false_owner, StateUpdateOp)
        and false_owner.guard is not None
        and _guard_depends_on_value(false_owner.guard, condition)
        and _strip_state_passthrough(false_owner.state) is _strip_state_passthrough(true_value)
    ):
        return false_value
    if true_value.type == false_value.type and _value_available_before(true_value, block, op) and _value_available_before(false_value, block, op):
        return _insert_guarded_selectn_before(block, op, false_value, [condition], [true_value])
    return None


def _selectn_is_guarded_passthrough(value: SSAValue, passthrough: SSAValue, condition: SSAValue) -> bool:
    """Return whether `value` is a selectn guarded by an enclosing condition."""

    owner = value.owner
    if not isinstance(owner, SelectNOp) or not owner.values or owner.values[0] is not passthrough:
        return False
    selector_owner = owner.selector.owner
    if not isinstance(selector_owner, EncoderOp):
        return False
    return all(_guard_depends_on_value(guard, condition) for guard in selector_owner.guards)


def _insert_guarded_selectn_before(
    block: Block,
    op: Operation,
    default_value: SSAValue,
    guards: Sequence[SSAValue],
    candidates: Sequence[SSAValue],
) -> SSAValue:
    """Insert `encoder` plus indexed `selectn` for one guarded merge.

    Role:
    Convert the cleanup pass' guarded merge problem into the explicit primitives in
    the CoreDSL dialect: a priority encoder maps guards to a selector, and indexed
    `coredsl.selectn` chooses among the pass-through default and candidates.

    Goal:
    Keep `coredsl.selectn` as a true n-way indexed mux while still expressing the
    common "default unless one guard fires" pattern produced by switch/if folding.
    """

    assert guards
    assert len(guards) == len(candidates)
    encoder = EncoderOp(guards)
    block.insert_op_before(encoder, op)
    select = SelectNOp(encoder.result, [default_value, *candidates], result_type=default_value.type)
    select.result.name_hint = getattr(default_value, "name_hint", None)
    block.insert_op_before(select, op)
    return select.result


def _state_update_chain_root(value: SSAValue) -> SSAValue | None:
    """Return the base value of a simple guarded state-update chain."""

    current = value
    saw_update = False
    while isinstance(current.owner, StateUpdateOp):
        owner = current.owner
        if owner.guard is None:
            return None
        saw_update = True
        current = owner.state
    return current if saw_update else None


def _bool_constant_value(value: SSAValue) -> bool | None:
    """Return the Python value of an i1 constant SSA value, if any."""

    owner = value.owner
    if not isinstance(owner, arith.ConstantOp):
        return None
    attr = owner.value
    if not isinstance(attr, IntegerAttr):
        return None
    if not isinstance(attr.type, IntegerType) or int(attr.type.width.data) != 1:
        return None
    return int(attr.value.data) != 0


def _strip_state_passthrough(value: SSAValue) -> SSAValue:
    """Return the underlying state value beneath pure passthrough markers."""

    return value


def _fold_single_arm_guarded_yield_if(op: scf.IfOp, block: Block) -> bool:
    """Erase a single-arm `scf.if` whose changed values are already guarded.

    Role:
    Remove control shells left by source-level guarded assignments such as
    register writes guarded by `rd != 0`, after the actual array update has been
    if-converted into a predicated `coredsl.state.update` before the `scf.if`.

    Goal:
    Avoid changing behavior by requiring every yielded value that is not simply an
    enclosing block value to be produced by a guarded array update whose guard
    expression contains the `scf.if` condition.  The guarded update then already
    encodes the false-path passthrough value.
    """

    if not op.results or op.false_region.blocks:
        return False
    true_values = _yield_only_operands(op.true_region)
    if true_values is None or len(true_values) != len(op.results):
        return False
    if not any(_is_guarded_update_dependent_on(value, op.cond) for value in true_values):
        return False
    for value in true_values:
        if _value_available_before(value, block, op):
            continue
        if _is_guarded_update_dependent_on(value, op.cond):
            continue
        return False
    for result, value in zip(op.results, true_values, strict=True):
        result.replace_all_uses_with(value)
    block.erase_op(op)
    return True


def _fold_yield_only_index_switch(op: scf.IndexSwitchOp, block: Block) -> bool:
    """Fold a yield-only `scf.index_switch` into guarded SSA values.

    Role:
    Remove switch/case shells that remain after decode case bodies have been
    simplified to pure yields of a match flag plus guarded array-state values.

    Goal:
    Preserve switch semantics by materializing explicit `selector == case` guards
    in the parent block.  Boolean match results become an OR of selected case
    predicates, while array results become chains of guarded `coredsl.state.update`
    operations starting from the default yielded value.
    """

    if not op.results:
        return False
    default_values = _yield_only_operands(op.default_region)
    case_values = [_yield_only_operands(region) for region in op.case_regions]
    if default_values is None or any(values is None for values in case_values):
        return False
    typed_case_values = [values for values in case_values if values is not None]
    if len(default_values) != len(op.results) or any(len(values) != len(op.results) for values in typed_case_values):
        return False
    for result_index, default_value in enumerate(default_values):
        values = [case[result_index] for case in typed_case_values]
        if not _can_fold_switch_result(block, op, default_value, values, allow_selectn_chain=True):
            return False
    replacements = [
        _materialize_switch_result(block, op, default_values[result_index], [case[result_index] for case in typed_case_values])
        for result_index in range(len(op.results))
    ]
    if all(result is replacement for result, replacement in zip(op.results, replacements, strict=True)):
        return False
    for result, replacement in zip(op.results, replacements, strict=True):
        result.replace_all_uses_with(replacement)
    block.erase_op(op)
    return True


def _fold_yield_only_index_switch_cases(op: scf.IndexSwitchOp, block: Block) -> bool:
    """Fold yield-only cases out of a mixed `scf.index_switch`.

    Role:
    Remove switch cases whose regions only yield values, while preserving other
    cases that still contain real control or side-effecting operations.

    Goal:
    Let yield-only cases fall through a cloned reduced switch to the yield-only
    default value, then restore their selected values with explicit case guards and
    `coredsl.selectn`/variadic `comb` merges outside the switch.
    """

    if not op.results:
        return False
    default_values = _yield_only_operands(op.default_region)
    if default_values is None or len(default_values) != len(op.results):
        return False
    folded: list[tuple[int, tuple[SSAValue, ...]]] = []
    kept_cases: list[int] = []
    kept_regions: list[Region] = []
    for case_value, region in zip(op.cases.iter_values(), op.case_regions, strict=True):
        values = _yield_only_operands(region)
        if values is None:
            kept_cases.append(int(case_value))
            kept_regions.append(region.clone())
            continue
        if len(values) != len(op.results):
            return False
        folded.append((int(case_value), values))
    if not folded or not kept_cases:
        return False
    for result_index, default_value in enumerate(default_values):
        values = [values[result_index] for _, values in folded]
        if not _can_fold_switch_result(block, op, default_value, values, allow_selectn_chain=True):
            return False
    reduced = scf.IndexSwitchOp(
        op.arg,
        DenseArrayBase.from_list(i64, kept_cases),
        op.default_region.clone(),
        kept_regions,
        op.result_types,
        _filtered_switch_case_attrs(op, kept_cases),
    )
    block.insert_op_before(reduced, op)
    replacements = [
        _materialize_folded_case_merge(
            block,
            op,
            reduced.results[result_index],
            default_values[result_index],
            [(case_value, values[result_index]) for case_value, values in folded],
        )
        for result_index in range(len(op.results))
    ]
    for result, replacement in zip(op.results, replacements, strict=True):
        result.replace_all_uses_with(replacement)
    block.erase_op(op)
    return True


def _can_fold_switch_result(
    block: Block,
    op: scf.IndexSwitchOp,
    default_value: SSAValue,
    case_values: Sequence[SSAValue],
    *,
    allow_selectn_chain: bool,
) -> bool:
    """Return whether one switch result can be rebuilt without the switch."""

    if all(value is default_value for value in case_values):
        return _value_available_before(default_value, block, op)
    if _bool_constant_value(default_value) is False:
        return all(_switch_case_bool_value_available(block, op, value) for value in case_values)
    if not _value_available_before(default_value, block, op):
        return False
    for value in case_values:
        if value is default_value:
            continue
        if allow_selectn_chain and _selectn_from_default(value, default_value):
            if not _value_available_before(value, block, op):
                return False
            continue
        chain = _state_update_chain_from_default(default_value, value)
        if chain is None:
            return False
        for update in chain:
            assert update.guard is not None
            operands = [update.value, update.guard]
            if update.index is not None:
                operands.append(update.index)
            if not all(_value_available_before(operand, block, op) for operand in operands):
                return False
    return True


def _switch_case_bool_value_available(block: Block, op: scf.IndexSwitchOp, value: SSAValue) -> bool:
    """Return whether a case boolean can participate in switch folding."""

    const_value = _bool_constant_value(value)
    if const_value is not None:
        return True
    return _value_available_before(value, block, op)


def _materialize_switch_result(block: Block, op: scf.IndexSwitchOp, default_value: SSAValue, case_values: Sequence[SSAValue]) -> SSAValue:
    """Insert parent-block operations that replace one switch result."""

    if all(value is default_value for value in case_values):
        return default_value
    if _bool_constant_value(default_value) is False:
        return _materialize_switch_bool_result(block, op, case_values)
    guards: list[SSAValue] = []
    candidates: list[SSAValue] = []
    for case_value, yielded_value in zip(op.cases.iter_values(), case_values, strict=True):
        if yielded_value is default_value:
            continue
        case_guard = _insert_index_eq_before(block, op, op.arg, int(case_value))
        if _selectn_from_default(yielded_value, default_value):
            candidate = yielded_value
        else:
            chain = _state_update_chain_from_default(default_value, yielded_value)
            assert chain is not None
            candidate = default_value
            for owner in chain:
                assert owner.guard is not None
                guarded = _insert_and_i1_before(block, op, case_guard, owner.guard)
                update = StateUpdateOp(candidate, owner.value, index=owner.index, guard=guarded, result_type=owner.out.type, lanes=_state_update_lanes(owner))
                update.out.name_hint = owner.out.name_hint
                block.insert_op_before(update, op)
                candidate = update.out
        guards.append(case_guard)
        candidates.append(candidate)
    if not guards:
        return default_value
    return _insert_guarded_selectn_before(block, op, default_value, guards, candidates)


def _materialize_folded_case_merge(
    block: Block,
    op: scf.IndexSwitchOp,
    base_value: SSAValue,
    default_value: SSAValue,
    folded_values: Sequence[tuple[int, SSAValue]],
) -> SSAValue:
    """Merge folded yield-only case values over a reduced switch result."""

    if all(value is default_value for _, value in folded_values):
        return base_value
    if _bool_constant_value(default_value) is False:
        terms = [base_value]
        for case_value, yielded_value in folded_values:
            const_value = _bool_constant_value(yielded_value)
            if const_value is False:
                continue
            case_guard = _insert_index_eq_before(block, op, op.arg, int(case_value))
            terms.append(case_guard if const_value is True else _insert_and_i1_before(block, op, case_guard, yielded_value))
        return _insert_or_many_i1_before(block, op, terms)
    guards: list[SSAValue] = []
    candidates: list[SSAValue] = []
    for case_value, yielded_value in folded_values:
        if yielded_value is default_value:
            continue
        case_guard = _insert_index_eq_before(block, op, op.arg, int(case_value))
        if _selectn_from_default(yielded_value, default_value):
            candidate = yielded_value
        else:
            chain = _state_update_chain_from_default(default_value, yielded_value)
            assert chain is not None
            candidate = default_value
            for owner in chain:
                assert owner.guard is not None
                update_guard = _insert_and_i1_before(block, op, case_guard, owner.guard)
                update = StateUpdateOp(candidate, owner.value, index=owner.index, guard=update_guard, result_type=owner.out.type, lanes=_state_update_lanes(owner))
                update.out.name_hint = owner.out.name_hint
                block.insert_op_before(update, op)
                candidate = update.out
        guards.append(case_guard)
        candidates.append(candidate)
    if not guards:
        return base_value
    return _insert_guarded_selectn_before(block, op, base_value, guards, candidates)


def _state_update_chain_from_default(default_value: SSAValue, value: SSAValue) -> tuple[StateUpdateOp, ...] | None:
    """Return guarded state updates from `default_value` to `value`, if simple."""

    chain: list[StateUpdateOp] = []
    current = value
    while current is not default_value:
        owner = current.owner
        if not isinstance(owner, StateUpdateOp) or owner.guard is None:
            return None
        chain.append(owner)
        current = owner.state
    chain.reverse()
    return tuple(chain)


def _state_update_lanes(op: StateUpdateOp) -> int:
    """Return the contiguous-vector lane count on one state update.

    Role:
    Preserve vector-mode state update metadata when structured ISS cleanup rebuilds
    guarded updates across folded SCF regions.

    Goal:
    Avoid turning a valid multi-lane `coredsl.state.update` back into an invalid
    single-lane update with a vector payload.
    """

    if op.lanes is None:
        return 1
    return int(op.lanes.data)


def _selectn_from_default(value: SSAValue, default_value: SSAValue) -> bool:
    """Return whether `value` is a selectn chain rooted at `default_value`.

    Role:
    Recognize values produced by earlier yield-only control folding where a
    `coredsl.selectn` may use another `coredsl.selectn` as its pass-through
    default before eventually reaching the switch default value.

    Goal:
    Let switch-case folding treat such already-materialized guarded candidates as
    independent case values instead of requiring them to be expressible as state
    update chains.
    """

    if not isinstance(value.owner, SelectNOp):
        return False
    current = value
    while isinstance(current.owner, SelectNOp):
        if not current.owner.values:
            return False
        current = current.owner.values[0]
        if current is default_value:
            return True
    return False


def _materialize_switch_bool_result(block: Block, op: scf.IndexSwitchOp, case_values: Sequence[SSAValue]) -> SSAValue:
    """Build OR(selector == case && yielded_match) for one switch match result."""

    terms: list[SSAValue] = []
    for case_value, yielded_value in zip(op.cases.iter_values(), case_values, strict=True):
        const_value = _bool_constant_value(yielded_value)
        if const_value is False:
            continue
        case_guard = _insert_index_eq_before(block, op, op.arg, int(case_value))
        term = case_guard if const_value is True else _insert_and_i1_before(block, op, case_guard, yielded_value)
        terms.append(term)
    return _insert_or_many_i1_before(block, op, terms)


def _is_guarded_update_dependent_on(value: SSAValue, condition: SSAValue) -> bool:
    """Return whether `value` is a guarded update controlled by `condition`."""

    owner = value.owner
    return isinstance(owner, StateUpdateOp) and owner.guard is not None and _guard_depends_on_value(owner.guard, condition)


def _guard_depends_on_value(guard: SSAValue, value: SSAValue) -> bool:
    """Return whether an i1 guard expression structurally contains `value`.

    Role:
    Recognize the simple AND trees created by guarded array-update hoisting when
    accumulating nested `scf.if` / `scf.index_switch` predicates.

    Goal:
    Let the pass prove that a single-arm `scf.if` condition is already represented
    in the hoisted update guard, without Boolean algebra or textual inspection.
    """

    if guard is value:
        return True
    owner = guard.owner
    if isinstance(owner, arith.AndIOp):
        return _guard_depends_on_value(owner.lhs, value) or _guard_depends_on_value(owner.rhs, value)
    if isinstance(owner, comb.AndOp):
        return any(_guard_depends_on_value(operand, value) for operand in owner.inputs)
    return False


def _yield_only_operands(region: Region) -> tuple[SSAValue, ...] | None:
    """Return yielded operands when a region contains only `scf.yield`."""

    if len(region.blocks) != 1:
        return None
    ops = list(region.block.ops)
    if len(ops) != 1 or not isinstance(ops[0], scf.YieldOp):
        return None
    return tuple(ops[0].operands)


def _hoist_in_region(region: Region) -> bool:
    """Hoist from nested regions inside one region to their parent blocks."""

    changed = False
    for block in list(region.blocks):
        changed |= _hoist_in_block(block)
    return changed


def _hoist_in_block(block: Block) -> bool:
    """Hoist eligible operations out of child regions in one block."""

    changed = False
    for op in list(block.ops):
        for nested in op.regions:
            changed |= _hoist_in_region(nested)
        if isinstance(op, scf.IfOp):
            changed |= _hoist_from_child_region(op.true_region, block, op, _cached_guard(lambda op=op: op.cond))
            if op.false_region.blocks:
                changed |= _hoist_from_child_region(
                    op.false_region,
                    block,
                    op,
                    _cached_guard(lambda op=op, block=block: _insert_not_i1_before(block, op, op.cond)),
                )
        elif isinstance(op, scf.IndexSwitchOp):
            for case_value, nested in zip(op.cases.iter_values(), op.case_regions, strict=True):
                changed |= _hoist_from_child_region(
                    nested,
                    block,
                    op,
                    _cached_guard(lambda case_value=case_value, op=op, block=block: _insert_index_eq_before(block, op, op.arg, int(case_value))),
                )
            changed |= _hoist_from_child_region(
                op.default_region,
                block,
                op,
                _cached_guard(lambda op=op, block=block: _insert_index_not_in_cases_before(block, op, op.arg, tuple(int(value) for value in op.cases.iter_values()))),
            )
    return changed


def _cached_guard(builder: Callable[[], SSAValue]) -> Callable[[], SSAValue]:
    """Return a branch guard builder that materializes at most once.

    Role:
    Let guarded array-update hoisting construct predicates lazily, only when a
    region actually contains a hoistable update.

    Goal:
    Avoid emitting unused compare/not operations for SCF regions that only contain
    ordinary hoistable computations or no hoistable writes.
    """

    guard: SSAValue | None = None

    def get_guard() -> SSAValue:
        nonlocal guard
        if guard is None:
            guard = builder()
        return guard

    return get_guard


def _hoist_from_child_region(region: Region, target_block: Block, insertion_point: Operation, guard_builder: Callable[[], SSAValue] | None = None) -> bool:
    """Hoist eligible top-level ops from one child region before its owner op."""

    changed = False
    for block in list(region.blocks):
        for op in list(block.ops):
            if isinstance(op, StateUpdateOp):
                if guard_builder is None:
                    continue
                changed |= _hoist_guarded_array_update(op, block, target_block, insertion_point, guard_builder)
                continue
            if not _can_hoist_op(op):
                continue
            if not all(_value_available_before(operand, target_block, insertion_point) for operand in op.operands):
                continue
            block.detach_op(op)
            target_block.insert_op_before(op, insertion_point)
            changed = True
    return changed


def _hoist_guarded_array_update(
    op: StateUpdateOp,
    source_block: Block,
    target_block: Block,
    insertion_point: Operation,
    guard_builder: Callable[[], SSAValue],
) -> bool:
    """Hoist one array update out of structured control with a predicate.

    Role:
    If-convert a value-semantic `coredsl.state.update` by cloning it before the
    surrounding `scf.if`/`scf.index_switch` and guarding it with the predicate that
    selects the source region.

    Goal:
    Make array-state writes visible before decode control while preserving branch
    semantics: when the guard is false, the guarded update returns the original
    input array value.
    """

    operands = [op.state, op.value]
    if op.index is not None:
        operands.append(op.index)
    if not all(_value_available_before(operand, target_block, insertion_point) for operand in operands):
        return False
    existing_guard = op.guard
    if existing_guard is not None and not _value_available_before(existing_guard, target_block, insertion_point):
        return False
    region_guard = guard_builder()
    guard = region_guard if existing_guard is None else _insert_and_i1_before(target_block, insertion_point, region_guard, existing_guard)
    guarded = StateUpdateOp(op.state, op.value, index=op.index, guard=guard, result_type=op.out.type, lanes=_state_update_lanes(op))
    guarded.out.name_hint = op.out.name_hint
    target_block.insert_op_before(guarded, insertion_point)
    op.out.replace_all_uses_with(guarded.out)
    source_block.erase_op(op)
    return True


def _can_hoist_op(op: Operation) -> bool:
    """Return whether an op is allowed to move speculatively.

    Role:
    Decide which operations can be moved out of structured `scf.if` /
    `scf.index_switch` regions when all operands already dominate the insertion
    point.

    Goal:
    Hoist every typed operation that declares the xDSL `Pure` trait, rather than
    maintaining a fragile per-dialect allowlist.  Region/successor operations and
    operations without results remain blocked; value-semantic state updates keep
    their separate guarded if-conversion path because they need branch predicates.
    """

    if op.regions or op.successors:
        return False
    if not op.results:
        return False
    return op.has_trait(Pure, value_if_unregistered=False)


def _value_available_before(value: SSAValue, block: Block, insertion_point: Operation) -> bool:
    """Return whether `value` dominates insertion before `insertion_point`."""

    if isinstance(value, BlockArgument):
        return _block_argument_visible_in_block(value, block)
    owner = value.owner
    if not isinstance(owner, Operation):
        return False
    if owner.parent is not block:
        return _ancestor_operation_dominates_block(owner, block)
    return block.get_operation_index(owner) < block.get_operation_index(insertion_point)


def _block_argument_visible_in_block(arg: BlockArgument, block: Block) -> bool:
    """Return whether a block argument is visible from a nested block."""

    current: Block | None = block
    while current is not None:
        if arg.block is current:
            return True
        parent_op = current.parent_op()
        current = parent_op.parent if parent_op is not None else None
    return False


def _ancestor_operation_dominates_block(owner: Operation, block: Block) -> bool:
    """Return whether `owner` is before the ancestor op enclosing `block`."""

    current: Block | None = block
    while current is not None:
        parent_op = current.parent_op()
        if parent_op is None:
            return False
        parent_block = parent_op.parent
        if parent_block is None:
            return False
        if owner.parent is parent_block:
            return parent_block.get_operation_index(owner) < parent_block.get_operation_index(parent_op)
        current = parent_block
    return False


def _lower_run_function(model: IssModel, instructions: Mapping[str, ExecutableInstructionOp]) -> func.FuncOp:
    """Build `rv32i_run`-style function with explicit `scf.while` control.

    Role:
    Emit a bounded `scf.while` loop that carries `(step, trapped)` and executes
    one fetch/decode/dispatch step only while `step < max_steps && !trapped`.

    Goal:
    Make the global simulator loop visible as structured control while keeping
    the decode tree separate and reusable through `_decode_tree_value`.
    """

    state_values = _state_value_types(model)
    state_types = [state_type for _, state_type in state_values]
    entry = Block(arg_types=[IndexType(), *state_types])
    max_steps = entry.args[0]
    initial_states = list(entry.args[1:])
    initial_step = _index_const(entry, 0)
    step_increment = _index_const(entry, 1)
    initial_trap = _bool_const(entry, False)

    before = Block(arg_types=[IndexType(), i1, *state_types])
    step_arg = before.args[0]
    trap_arg = before.args[1]
    before_states = list(before.args[2:])
    in_bounds = _index_cmp(before, step_arg, max_steps, "ult")
    active = _and_i1(before, in_bounds, _not_i1(before, trap_arg))
    before.add_op(scf.ConditionOp(active, step_arg, trap_arg, *before_states))

    after = Block(arg_types=[IndexType(), i1, *state_types])
    after_step = after.args[0]
    after_trap = after.args[1]
    after_states = list(after.args[2:])
    instr = _rv32i_fetch_from_threaded_state(after, model, after_states)
    state_names = tuple(state.name for state in model.state)
    pc_state_index = state_names.index(model.pc_name)
    step_result = _decode_tree_value(after, instr, model.instructions, model.instruction_width, after_states, instructions, pc_state_index)
    matched = step_result.matched
    decode_miss = _not_i1(after, matched)
    next_trap = _or_i1(after, after_trap, decode_miss)
    next_step = _index_add(after, after_step, step_increment)
    after.add_op(scf.YieldOp(next_step, next_trap, *step_result.state_values))

    loop = scf.WhileOp([initial_step, initial_trap, *initial_states], [IndexType(), i1, *state_types], Region(before), Region(after))
    entry.add_op(loop)
    entry.add_op(func.ReturnOp(loop.results[1], *loop.results[2:]))
    return func.FuncOp.from_region(_run_symbol(model), (IndexType(), *state_types), (i1, *state_types), Region(entry))


def _rv32i_fetch_from_threaded_state(block: Block, model: IssModel, state_values: Sequence[SSAValue]) -> SSAValue:
    """Fetch one little-endian instruction word from threaded CoreDSL state.

    Role:
    Implement the structured ISS equivalent of the CoreDSL `rv32i_fetch` helper
    using the current SSA values for architectural `PC` and byte-addressed `MEM`.

    Goal:
    Keep fetch visible in the typed structured artifact instead of emitting an
    opaque external `func.call @rv32i_fetch`.  This mirrors the helper body in the
    RV32I CoreDSL fixture: read bytes at `PC + 0..3` and concatenate them into one
    little-endian instruction value.
    """

    state_by_name = dict(zip((state.name for state in model.state), state_values, strict=True))
    pc = state_by_name.get(model.pc_name)
    mem = state_by_name.get("MEM")
    if pc is None or mem is None:
        raise CoreDSLLoweringError("structured RV32I fetch requires PC and MEM state")
    if not isinstance(pc.type, IntegerType):
        raise CoreDSLLoweringError("structured RV32I fetch requires integer PC state")
    if not isinstance(mem.type, VectorType):
        raise CoreDSLLoweringError("structured RV32I fetch requires vector MEM state")
    if model.instruction_width % 8 != 0:
        raise CoreDSLLoweringError("structured RV32I fetch requires byte-multiple instruction width")

    byte_count = model.instruction_width // 8
    byte_type = mem.type.element_type
    read_type = VectorType(byte_type, [byte_count])
    fetch = StateReadOp(mem, read_type, index=pc, lanes=byte_count)
    fetch.value.name_hint = "fetch_bytes"
    block.add_op(fetch)
    bytes_le: list[SSAValue] = []
    for offset in range(byte_count):
        extract = vector.ExtractOp(fetch.value, [offset], byte_type)
        extract.result.name_hint = f"fetch_b{offset}"
        block.add_op(extract)
        bytes_le.append(extract.result)
    if len(bytes_le) == 1:
        return bytes_le[0]
    concat = comb.ConcatOp(list(reversed(bytes_le)), IntegerType(model.instruction_width))
    block.add_op(concat)
    return concat.result


def _rv32i_fetch_byte(block: Block, mem: SSAValue, pc: SSAValue, offset: int, byte_type: Attribute) -> SSAValue:
    """Read one instruction byte at `PC + offset` from CoreDSL `MEM` state.

    Role:
    Build the typed address arithmetic and `coredsl.state.read` needed by the
    structured ISS fetch path.

    Goal:
    Share the exact byte-addressed memory convention used by the RV32I CoreDSL
    helper without recovering addresses from printed IR text.
    """

    address = pc
    if offset:
        offset_const = _int_const(block, offset, pc.type)
        add = arith.AddiOp(pc, offset_const, pc.type)
        block.add_op(add)
        address = add.result
    read = StateReadOp(mem, byte_type, index=address)
    read.value.name_hint = f"fetch_b{offset}"
    block.add_op(read)
    return read.value


def _decode_tree_value(
    block: Block,
    instr: SSAValue,
    instructions: Sequence[InstructionSpec],
    instruction_width: int,
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
    pc_state_index: int,
) -> DecodeStepResult:
    """Append a nested switch/if decode tree and return match plus state.

    Role:
    Recursively split candidate instructions by fixed, discriminating encoding
    bits and emit `scf.index_switch` for each split.

    Goal:
    Preserve exact mask/match correctness at leaves while making the high-level
    opcode/funct dispatch structure explicit in MLIR.
    """

    if not instructions:
        return DecodeStepResult(_bool_const(block, False), tuple(state_values))
    if len(instructions) == 1:
        return _decode_leaf_value(block, instr, instructions[0], state_values, executable_instructions, pc_state_index)

    switch_mask = _select_decode_switch_mask(instructions, instruction_width)
    if switch_mask is None:
        return _decode_linear_value(block, instr, instructions, state_values, executable_instructions, pc_state_index)

    selector, groups = _switch_selector_and_groups(block, instr, instructions, switch_mask)
    case_values: list[int] = []
    case_regions: list[Region] = []
    case_mnemonics: list[tuple[str, ...]] = []
    for key, group in sorted(groups.items()):
        case_values.append(key)
        case_mnemonics.append(tuple(instruction.instruction.name for instruction in group))
        case_regions.append(_decode_tree_region(instr, tuple(group), instruction_width, state_values, executable_instructions, pc_state_index))

    result_types = [i1, *(value.type for value in state_values)]
    switch = scf.IndexSwitchOp(
        selector,
        DenseArrayBase.from_list(i64, case_values),
        _yield_step_region(False, state_values),
        case_regions,
        result_types,
        {_SWITCH_CASE_MNEMONICS_ATTR: _case_mnemonics_attr(case_mnemonics)},
    )
    block.add_op(switch)
    return DecodeStepResult(switch.results[0], tuple(switch.results[1:]))


def _decode_tree_region(
    instr: SSAValue,
    instructions: Sequence[InstructionSpec],
    instruction_width: int,
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
    pc_state_index: int,
) -> Region:
    """Build one switch case region that yields match and state values."""

    block = Block()
    result = _decode_tree_value(block, instr, instructions, instruction_width, state_values, executable_instructions, pc_state_index)
    block.add_op(scf.YieldOp(result.matched, *result.state_values))
    return Region(block)


def _decode_linear_value(
    block: Block,
    instr: SSAValue,
    instructions: Sequence[InstructionSpec],
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
    pc_state_index: int,
) -> DecodeStepResult:
    """Append an exact-match fallback if-chain and return match plus state.

    Role:
    Handle unusual decode groups where no bit is fixed across every candidate and
    therefore no switch key can safely split the group.

    Goal:
    Keep the MLIR lowering complete and explicit without dropping any instruction
    or changing decode-miss behavior.
    """

    if not instructions:
        return DecodeStepResult(_bool_const(block, False), tuple(state_values))
    first, *rest = instructions
    exact = _decode_predicate(block, instr, first)
    true_region = _dispatch_region(instr, first, state_values, executable_instructions, pc_state_index)
    false_region = _decode_tree_region(
        instr,
        tuple(rest),
        instr.type.width.data if isinstance(instr.type, IntegerType) else 32,
        state_values,
        executable_instructions,
        pc_state_index,
    )
    result_types = [i1, *(value.type for value in state_values)]
    if_op = scf.IfOp(exact, result_types, true_region, false_region)
    block.add_op(if_op)
    return DecodeStepResult(if_op.results[0], tuple(if_op.results[1:]))


def _decode_leaf_value(
    block: Block,
    instr: SSAValue,
    instruction: InstructionSpec,
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
    pc_state_index: int,
) -> DecodeStepResult:
    """Append one exact leaf check and inline one executable instruction."""

    exact = _decode_predicate(block, instr, instruction)
    result_types = [i1, *(value.type for value in state_values)]
    dispatch = scf.IfOp(
        exact,
        result_types,
        _dispatch_region(instr, instruction, state_values, executable_instructions, pc_state_index),
        _yield_step_region(False, state_values),
    )
    block.add_op(dispatch)
    return DecodeStepResult(dispatch.results[0], tuple(dispatch.results[1:]))


def _dispatch_region(
    instr: SSAValue,
    instruction: InstructionSpec,
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
    pc_state_index: int,
) -> Region:
    """Build a matched leaf region by inlining the executable instruction body."""

    block = Block()
    fields = [_extract_logical_field(block, instr, field) for field in instruction.encoding.fields]
    inlined = _inline_executable_instruction(block, instruction, fields, state_values, executable_instructions)
    next_states = _apply_implicit_pc_advance(block, instruction, state_values, inlined.state_values, inlined.pc_written, pc_state_index)
    block.add_op(scf.YieldOp(_bool_const(block, True), *next_states))
    return Region(block)


def _apply_implicit_pc_advance(
    block: Block,
    instruction: InstructionSpec,
    input_states: Sequence[SSAValue],
    output_states: Sequence[SSAValue],
    pc_written: SSAValue,
    pc_state_index: int,
) -> tuple[SSAValue, ...]:
    """Expose one instruction's implicit fall-through PC update as CoreDSL MLIR.

    Role:
    Insert `coredsl.pc.advance` after a decoded instruction body has produced its
    explicit state results and PC-write predicate.

    Goal:
    Avoid hiding default `PC += encoding_width / 8` in simulator backend code.  The
    op records the matched instruction width, so mixed 16/32-bit ISA fall-through
    can be represented without changing instruction behavior bodies.
    """

    if instruction.encoding.width % 8 != 0:
        raise CoreDSLLoweringError(f"instruction '{instruction.instruction.name}' has non-byte encoding width {instruction.encoding.width}")
    updated = list(output_states)
    advance = PcAdvanceOp(input_states[pc_state_index], output_states[pc_state_index], pc_written, width_bytes=instruction.encoding.width // 8)
    advance.result.name_hint = "PC"
    block.add_op(advance)
    updated[pc_state_index] = advance.result
    return tuple(updated)


def _inline_executable_instruction(
    block: Block,
    instruction: InstructionSpec,
    fields: Sequence[SSAValue],
    state_values: Sequence[SSAValue],
    executable_instructions: Mapping[str, ExecutableInstructionOp],
) -> InlinedInstructionResult:
    """Clone one executable instruction body into a decoded switch leaf.

    Role:
    Replace the previous `coredsl.exec_dispatch` placeholder with the concrete
    executable operations from the matching `coredsl.exec_instruction` body.

    Goal:
    Keep the structured ISS self-contained: decode leaves directly execute and
    yield updated state SSA values plus the explicit PC-write predicate, while
    field and state operands are wired through typed xDSL value mapping.
    """

    name = instruction.instruction.name
    executable = executable_instructions.get(name)
    if executable is None:
        raise CoreDSLLoweringError(f"structured ISS missing executable body for instruction '{name}'")
    entry = executable.body.block
    expected_args = len(fields) + len(state_values)
    if len(entry.args) != expected_args:
        raise CoreDSLLoweringError(
            f"structured ISS cannot inline '{name}': executable body expects {len(entry.args)} arguments "
            f"but decode provides {expected_args}"
        )

    value_map: dict[SSAValue, SSAValue] = dict(zip(entry.args, [*fields, *state_values], strict=True))
    for op in entry.ops:
        if isinstance(op, ExecutableYieldOp):
            yielded = tuple(value_map.get(arg, arg) for arg in op.arguments)
            expected_yields = len(state_values) + 1
            if len(yielded) != expected_yields:
                raise CoreDSLLoweringError(
                    f"structured ISS cannot inline '{name}': executable body yields {len(yielded)} values "
                    f"but decode expects {expected_yields} state/PC-write values"
                )
            return InlinedInstructionResult(tuple(yielded[:-1]), yielded[-1])
        cloned = op.clone(value_mapper=value_map)
        block.add_op(cloned)
    raise CoreDSLLoweringError(f"structured ISS executable body for '{name}' has no coredsl.exec_yield")


def _select_decode_switch_mask(instructions: Sequence[InstructionSpec], instruction_width: int) -> int | None:
    """Choose fixed encoding bits that split the current decode group."""

    if len(instructions) < 2:
        return None
    all_bits = (1 << instruction_width) - 1
    common_fixed_mask = all_bits
    for instruction in instructions:
        common_fixed_mask &= instruction.encoding.mask

    varying_mask = 0
    bit = 1
    while bit <= all_bits:
        if common_fixed_mask & bit:
            values = {instruction.encoding.match & bit for instruction in instructions}
            if len(values) > 1:
                varying_mask |= bit
        bit <<= 1
    if varying_mask == 0:
        return None
    groups = _group_by_masked_match(instructions, varying_mask)
    return varying_mask if len(groups) > 1 else None


def _group_by_masked_match(instructions: Sequence[InstructionSpec], mask: int) -> dict[int, list[InstructionSpec]]:
    """Group instruction specs by one typed switch-key mask."""

    groups: dict[int, list[InstructionSpec]] = {}
    for instruction in instructions:
        groups.setdefault(instruction.encoding.match & mask, []).append(instruction)
    return groups


def _switch_selector_and_groups(
    block: Block,
    instr: SSAValue,
    instructions: Sequence[InstructionSpec],
    switch_mask: int,
) -> tuple[SSAValue, dict[int, list[InstructionSpec]]]:
    """Return an index switch selector and matching case groups.

    Role:
    Choose a compact typed representation for decode dispatch keys: contiguous
    fixed-bit masks become `comb.extract` values, while unusual non-contiguous
    masks keep the exact masked-instruction key.

    Goal:
    Avoid emitting shift/mask-looking decode selectors for normal opcode/funct
    fields without changing the `scf.index_switch` case semantics.
    """

    runs = _mask_runs(switch_mask)
    selector = _packed_mask_index(block, instr, runs)
    groups: dict[int, list[InstructionSpec]] = {}
    for instruction in instructions:
        key = _pack_masked_match(instruction.encoding.match, runs)
        groups.setdefault(key, []).append(instruction)
    return selector, groups


def _extracted_index(block: Block, instr: SSAValue, low: int, high: int) -> SSAValue:
    """Return `index_cast(comb.extract instr[low, high))` for switch keys.

    Role:
    Materialize contiguous decode selector fields in the same typed form used for
    instruction field extraction.

    Goal:
    Keep structured ISS decode artifacts readable and avoid arithmetic masks when
    a precise bit extraction represents the selected key.
    """

    if not isinstance(instr.type, IntegerType):
        raise CoreDSLLoweringError("switch-loop decode requires integer instruction values")
    extract = comb.ExtractOp(instr, IntegerAttr(low, i32), IntegerType(high - low))
    block.add_op(extract)
    cast = arith.IndexCastOp(extract.result, IndexType())
    block.add_op(cast)
    return cast.result


def _packed_mask_index(block: Block, instr: SSAValue, runs: Sequence[tuple[int, int]]) -> SSAValue:
    """Return an index selector for possibly non-contiguous mask runs.

    Role:
    Represent decode switch keys as bit-structural IR by extracting every
    contiguous run selected by the mask and concatenating multiple runs into a
    dense key.

    Goal:
    Avoid arithmetic `instr & mask` selectors even for split decode masks while
    preserving exact `scf.index_switch` grouping semantics.
    """

    if len(runs) == 1:
        low, high = runs[0]
        return _extracted_index(block, instr, low, high)
    packed = _packed_mask_value(block, instr, runs)
    cast = arith.IndexCastOp(packed, IndexType())
    block.add_op(cast)
    return cast.result


def _packed_mask_value(block: Block, instr: SSAValue, runs: Sequence[tuple[int, int]]) -> SSAValue:
    """Return dense selected bits for a possibly non-contiguous mask.

    Role:
    Extract all selected contiguous runs from an instruction value and concatenate
    them into a packed low-width integer.

    Goal:
    Share one typed bit-packing representation between switch selectors and exact
    decode predicates, keeping sparse `instr & mask` arithmetic out of the
    structured ISS.
    """

    if len(runs) == 1:
        low, high = runs[0]
        return _extract_bits(block, instr, low, high - low)
    chunks = [_extract_bits(block, instr, low, high - low) for low, high in sorted(runs, reverse=True)]
    width = sum(high - low for low, high in runs)
    concat = comb.ConcatOp(chunks, IntegerType(width))
    block.add_op(concat)
    return concat.result


def _pack_masked_match(match: int, runs: Sequence[tuple[int, int]]) -> int:
    """Pack selected match bits into the same dense key as `_packed_mask_index`.

    Role:
    Convert typed instruction match values into `scf.index_switch` case labels for
    the extract/concat selector representation.

    Goal:
    Keep case labels synchronized with the selector without relying on textual
    mask arithmetic or sparse original bit positions.
    """

    key = 0
    for low, high in sorted(runs, reverse=True):
        width = high - low
        key = (key << width) | ((match >> low) & ((1 << width) - 1))
    return key


def _decode_predicate(block: Block, instr: SSAValue, instruction: InstructionSpec) -> SSAValue:
    """Emit an exact decode check for one instruction.

    Role:
    Convert typed mask/match encodings into readable bit-structural predicates by
    first materializing the fixed instruction bits selected by the mask, then
    matching against the packed case values.

    Goal:
    Preserve exact decode semantics without emitting sparse `instr & mask` compare
    patterns in the structured ISS artifact.  Even contiguous masks are expressed
    as `comb.extract` field values so later decode-HW outlining can expose
    instruction-field input ports instead of passing the entire fetched word.
    """

    if not isinstance(instr.type, IntegerType):
        raise CoreDSLLoweringError("switch-loop decode requires integer instruction values")
    runs = _mask_runs(instruction.encoding.mask)
    key = _packed_mask_value(block, instr, runs)
    match_low = 0
    match_high = sum(high - low for low, high in runs)
    value = _pack_masked_match(instruction.encoding.match, runs)
    case = DecodeCaseAttr.get(value, [instruction.instruction.name])
    match = ExtractMatchAnyOp(key, match_low, match_high, [case])
    block.add_op(match)
    return match.result


def _contiguous_mask_range(mask: int) -> tuple[int, int] | None:
    """Return MLIR-style `[low, high)` if a mask is one contiguous bit range."""

    if mask <= 0:
        return None
    low = 0
    while (mask & (1 << low)) == 0:
        low += 1
    shifted = mask >> low
    width = shifted.bit_length()
    if shifted != (1 << width) - 1:
        return None
    return low, low + width


def _mask_runs(mask: int) -> tuple[tuple[int, int], ...]:
    """Return all contiguous one-bit runs in a positive bit mask.

    Role:
    Decompose typed decode masks into extractable `[low, high)` ranges.

    Goal:
    Share the same half-open bit range convention used by `comb.extract` and
    `coredsl.extract_match_any` while handling both opcode-like contiguous masks
    and split funct masks.
    """

    if mask <= 0:
        raise CoreDSLLoweringError("decode switch mask must be positive")
    runs: list[tuple[int, int]] = []
    bit = 0
    while mask >> bit:
        if (mask & (1 << bit)) == 0:
            bit += 1
            continue
        low = bit
        while mask & (1 << bit):
            bit += 1
        runs.append((low, bit))
    return tuple(runs)


def _extract_logical_field(block: Block, instr: SSAValue, field: FieldSpec) -> SSAValue:
    """Extract one typed logical instruction field from physical segments.

    Role:
    Use `comb.extract` for each physical instruction segment and `comb.concat`
    for split fields, inserting explicit zero chunks for declared logical holes.

    Goal:
    Keep instruction-field reconstruction visible as bit-structural MLIR instead
    of shift/mask/or arithmetic sequences.
    """

    if not isinstance(instr.type, IntegerType):
        raise CoreDSLLoweringError("field extraction requires integer instruction values")
    chunks: list[SSAValue] = []
    next_high = field.width - 1
    for segment in sorted(field.segments, key=lambda item: item.logical_high, reverse=True):
        if next_high > segment.logical_high:
            chunks.append(_int_const(block, 0, IntegerType(next_high - segment.logical_high)))
        piece = _extract_bits(block, instr, segment.instr_low, segment.width)
        chunks.append(piece)
        next_high = segment.logical_low - 1
    if next_high >= 0:
        chunks.append(_int_const(block, 0, IntegerType(next_high + 1)))
    if len(chunks) == 1:
        return chunks[0]
    concat = comb.ConcatOp(chunks, IntegerType(field.width))
    block.add_op(concat)
    return concat.result


def _extract_bits(block: Block, value: SSAValue, low: int, width: int) -> SSAValue:
    """Extract `width` bits starting at `low` using `comb.extract`."""

    if not isinstance(value.type, IntegerType):
        raise CoreDSLLoweringError("bit extraction requires an integer value")
    extract = comb.ExtractOp(value, IntegerAttr(low, i32), IntegerType(width))
    block.add_op(extract)
    return extract.result


def _coerce_int(block: Block, value: SSAValue, target_type: IntegerType) -> SSAValue:
    """Coerce one integer SSA value to a target integer type."""

    if value.type == target_type:
        return value
    if not isinstance(value.type, IntegerType):
        raise CoreDSLLoweringError("integer coercion requires an integer value")
    if value.type.width.data < target_type.width.data:
        op = arith.ExtUIOp(value, target_type)
    else:
        op = arith.TruncIOp(value, target_type)
    block.add_op(op)
    return op.result


def _yield_step_region(matched: bool, state_values: Sequence[SSAValue]) -> Region:
    """Build a single-block SCF region yielding match status and state values."""

    block = Block()
    block.add_op(scf.YieldOp(_bool_const(block, matched), *state_values))
    return Region(block)


def _bool_const(block: Block, value: bool) -> SSAValue:
    """Append an i1 constant and return its result."""

    return _int_const(block, 1 if value else 0, i1)


def _index_const(block: Block, value: int) -> SSAValue:
    """Append an index constant and return its result."""

    const = arith.ConstantOp.from_int_and_width(value, IndexType())
    block.add_op(const)
    return const.result


def _insert_index_const_before(block: Block, insertion_point: Operation, value: int) -> SSAValue:
    """Insert an index constant before an operation and return its result."""

    const = arith.ConstantOp.from_int_and_width(value, IndexType())
    block.insert_op_before(const, insertion_point)
    return const.result


def _index_add(block: Block, lhs: SSAValue, rhs: SSAValue) -> SSAValue:
    """Append index addition and return its result."""

    op = arith.AddiOp(lhs, rhs, IndexType())
    block.add_op(op)
    return op.result


def _index_cmp(block: Block, lhs: SSAValue, rhs: SSAValue, predicate: str) -> SSAValue:
    """Append an index comparison and return its i1 result."""

    op = arith.CmpiOp(lhs, rhs, predicate)
    block.add_op(op)
    return op.result


def _insert_index_eq_before(block: Block, insertion_point: Operation, lhs: SSAValue, rhs_value: int) -> SSAValue:
    """Insert `lhs == rhs_value` before an operation."""

    decode_key = _decode_key_from_index_value(lhs)
    if decode_key is not None:
        key, width = decode_key
        match = ExtractMatchAnyOp(key, 0, width, [_decode_switch_case_attr(insertion_point, lhs, rhs_value)])
        block.insert_op_before(match, insertion_point)
        return match.result
    rhs = _insert_index_const_before(block, insertion_point, rhs_value)
    op = arith.CmpiOp(lhs, rhs, "eq")
    block.insert_op_before(op, insertion_point)
    return op.result


def _insert_index_ne_before(block: Block, insertion_point: Operation, lhs: SSAValue, rhs_value: int) -> SSAValue:
    """Insert `lhs != rhs_value` before an operation."""

    decode_key = _decode_key_from_index_value(lhs)
    if decode_key is not None:
        key, width = decode_key
        match = ExtractMatchAnyOp(key, 0, width, [_decode_switch_case_attr(insertion_point, lhs, rhs_value)])
        block.insert_op_before(match, insertion_point)
        true_value = _insert_bool_const_before(block, insertion_point, True)
        not_match = comb.XorOp([match.result, true_value], i1)
        block.insert_op_before(not_match, insertion_point)
        return not_match.result
    rhs = _insert_index_const_before(block, insertion_point, rhs_value)
    op = arith.CmpiOp(lhs, rhs, "ne")
    block.insert_op_before(op, insertion_point)
    return op.result


def _decode_key_from_index_value(value: SSAValue) -> tuple[SSAValue, int] | None:
    """Return the integer decode key behind an index-cast switch selector.

    Role:
    Recover the typed bit-structural decode key used by `scf.index_switch` after it
    has been converted to MLIR `index` for the switch operation.

    Goal:
    Let folded switch-case guards remain represented as
    `coredsl.extract_match_any` membership checks instead of degrading to generic
    index equality comparisons that later PC/update control can only combine with
    raw `comb.and`/`comb.or` trees.
    """

    owner = value.owner
    if not isinstance(owner, arith.IndexCastOp):
        return None
    key = owner.input
    if not isinstance(key.type, IntegerType):
        return None
    return key, int(key.type.width.data)


def _case_mnemonics_attr(case_mnemonics: Sequence[Sequence[str]]) -> ArrayAttr[ArrayAttr[StringAttr]]:
    """Return switch-case mnemonic metadata for an `scf.index_switch`.

    Role:
    Preserve the typed instruction group names associated with each generated switch
    case across later switch folding passes.

    Goal:
    Let reconstructed `coredsl.extract_match_any` predicates keep real instruction
    labels instead of synthetic switch-case labels.
    """

    return ArrayAttr([ArrayAttr([StringAttr(name) for name in names]) for names in case_mnemonics])


def _filtered_switch_case_attrs(op: scf.IndexSwitchOp, kept_cases: Sequence[int]) -> dict[str, ArrayAttr[ArrayAttr[StringAttr]]] | None:
    """Return case metadata for a reduced switch, if the source switch has it.

    Role:
    Preserve instruction labels when yield-only cases are folded out and a reduced
    `scf.index_switch` is cloned for the remaining cases.

    Goal:
    Ensure later guard reconstruction from the reduced switch can still build
    `coredsl.extract_match_any` with real instruction labels.
    """

    attr = op.attributes.get(_SWITCH_CASE_MNEMONICS_ATTR)
    if not isinstance(attr, ArrayAttr):
        return None
    source_cases = list(op.cases.iter_values())
    kept_indices: list[int] = []
    for case_value in kept_cases:
        try:
            kept_indices.append(source_cases.index(case_value))
        except ValueError:
            return None
    if any(index >= len(attr.data) for index in kept_indices):
        return None
    return {_SWITCH_CASE_MNEMONICS_ATTR: ArrayAttr([attr.data[index] for index in kept_indices])}


def _decode_switch_case_attr(insertion_point: Operation, selector: SSAValue, value: int) -> DecodeCaseAttr:
    """Return metadata for a folded structured switch case guard.

    Role:
    Label switch-level decode-key membership checks that are reconstructed after
    SCF switch folding.

    Goal:
    Keep `coredsl.extract_match_any` verifiable and inspectable without inventing a
    false instruction name for grouped decode cases when real instruction labels are
    available from the generated switch metadata.
    """

    names = _switch_case_mnemonics(insertion_point, selector, value)
    return DecodeCaseAttr.get(value, names if names else [f"switch_case_{value}"])


def _switch_case_mnemonics(insertion_point: Operation, selector: SSAValue, value: int) -> tuple[str, ...]:
    """Return instruction mnemonics for one generated switch case, if available."""

    if not isinstance(insertion_point, scf.IndexSwitchOp) or insertion_point.arg is not selector:
        return ()
    raw_attr = insertion_point.attributes.get(_SWITCH_CASE_MNEMONICS_ATTR)
    if not isinstance(raw_attr, ArrayAttr):
        return ()
    case_values = list(insertion_point.cases.iter_values())
    try:
        case_index = case_values.index(value)
    except ValueError:
        return ()
    if case_index >= len(raw_attr.data):
        return ()
    names_attr = raw_attr.data[case_index]
    if not isinstance(names_attr, ArrayAttr):
        return ()
    names: list[str] = []
    for name_attr in names_attr.data:
        if not isinstance(name_attr, StringAttr):
            return ()
        names.append(name_attr.data)
    return tuple(names)


def _insert_index_not_in_cases_before(block: Block, insertion_point: Operation, lhs: SSAValue, case_values: Sequence[int]) -> SSAValue:
    """Insert a predicate that selects an index-switch default region."""

    result = _insert_bool_const_before(block, insertion_point, True)
    for case_value in case_values:
        neq = _insert_index_ne_before(block, insertion_point, lhs, case_value)
        result = _insert_and_i1_before(block, insertion_point, result, neq)
    return result


def _int_const(block: Block, value: int, value_type: Attribute) -> SSAValue:
    """Append an integer constant with the requested type."""

    if not isinstance(value_type, IntegerType):
        raise CoreDSLLoweringError(f"integer constant cannot target non-integer type {value_type}")
    const = arith.ConstantOp(IntegerAttr(value, value_type, truncate_bits=True), value_type)
    block.add_op(const)
    return const.result


def _insert_bool_const_before(block: Block, insertion_point: Operation, value: bool) -> SSAValue:
    """Insert an i1 constant before an operation and return its result."""

    const = arith.ConstantOp(IntegerAttr(1 if value else 0, i1, truncate_bits=True), i1)
    block.insert_op_before(const, insertion_point)
    return const.result


def _not_i1(block: Block, value: SSAValue) -> SSAValue:
    """Append boolean NOT over an i1 value."""

    op = comb.XorOp([value, _bool_const(block, True)], i1)
    block.add_op(op)
    return op.result


def _insert_not_i1_before(block: Block, insertion_point: Operation, value: SSAValue) -> SSAValue:
    """Insert boolean NOT before an operation."""

    op = comb.XorOp([value, _insert_bool_const_before(block, insertion_point, True)], i1)
    block.insert_op_before(op, insertion_point)
    return op.result


def _or_i1(block: Block, lhs: SSAValue, rhs: SSAValue) -> SSAValue:
    """Append boolean OR over i1 values."""

    op = comb.OrOp([lhs, rhs], i1)
    block.add_op(op)
    return op.result


def _insert_and_i1_before(block: Block, insertion_point: Operation, lhs: SSAValue, rhs: SSAValue) -> SSAValue:
    """Insert boolean AND before an operation."""

    op = comb.AndOp([lhs, rhs], i1)
    block.insert_op_before(op, insertion_point)
    return op.result


def _insert_or_i1_before(block: Block, insertion_point: Operation, lhs: SSAValue, rhs: SSAValue) -> SSAValue:
    """Insert boolean OR before an operation."""

    op = comb.OrOp([lhs, rhs], i1)
    block.insert_op_before(op, insertion_point)
    return op.result


def _insert_or_many_i1_before(block: Block, insertion_point: Operation, values: Sequence[SSAValue]) -> SSAValue:
    """Insert one variadic boolean OR before an operation."""

    if not values:
        return _insert_bool_const_before(block, insertion_point, False)
    if len(values) == 1:
        return values[0]
    op = comb.OrOp(list(values), i1)
    block.insert_op_before(op, insertion_point)
    return op.result


def _and_i1(block: Block, lhs: SSAValue, rhs: SSAValue) -> SSAValue:
    """Append boolean AND over i1 values."""

    op = comb.AndOp([lhs, rhs], i1)
    block.add_op(op)
    return op.result


def _run_symbol(model: IssModel) -> str:
    """Return the simulator-loop function symbol for one ISA model."""

    return f"{_symbol_part(model.isa.name)}_run"


def _symbol_part(value: str) -> str:
    """Convert a CoreDSL name to an MLIR-safe symbol component."""

    chars = [char if char.isalnum() or char == "_" else "_" for char in value]
    return "_".join("".join(chars).split()).lower() or "unnamed"


__all__ = ["lower_source_to_switch_loop_coredsl_module"]
