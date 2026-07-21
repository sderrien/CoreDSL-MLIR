"""Slice CoreDSL structured decode/control logic into HW modules.

Role:
Find the pure combinational cones that drive structured ISS decode/control sinks
and outline those cones into dedicated `hw.module` operations.  The initial pass is
conservative and creates one module per sink so each instance can be placed exactly
where the original sink operand was consumed without violating SSA dominance.

Goal:
Expose the boundary requested for later hardware integration: decoded instruction
    instruction words and other leaf predicates enter a HW decode module as source ports, while
`coredsl.selectn` selector operands and `coredsl.state.update` write guards are
returned as output ports.  All analysis and cloning is performed on typed xDSL IR;
no MLIR text is parsed or rewritten.
"""

from __future__ import annotations

from dataclasses import dataclass

from xdsl.context import Context
from xdsl.dialects import arith, comb, func, hw, scf, vector
from xdsl.dialects.builtin import ArrayAttr, IntegerType, ModuleOp, StringAttr, SymbolRefAttr
from xdsl.ir import Attribute, Block, Operation, Region, SSAValue
from xdsl.passes import ModulePass
from xdsl.pattern_rewriter import GreedyRewritePatternApplier, PatternRewriteWalker
from xdsl.transforms.dead_code_elimination import RemoveUnusedOperations, region_dce
from xdsl.traits import Pure

from coredsl.ir.dialect import PcAdvanceOp, SelectNOp, StateReadOp, StateUpdateOp


@dataclass(frozen=True)
class _DecodeSink:
    """One operand that should be produced by a decode HW module.

    Role:
    Record the exact use to replace after outlining a pure backward slice.

    Goal:
    Avoid replacing every use of a shared SSA value; only the selected `selectn`
    control port or `state.update` write-guard use is redirected to the instance
    result.
    """

    value: SSAValue
    user: Operation
    operand_index: int
    output_name: str


@dataclass(frozen=True)
class _DecodeSlice:
    """Pure backwards slice for one or more decode sinks.

    Role:
    Carry the instruction-only source boundary and the same-block combinational ops
    needed to compute every grouped control output.

    Goal:
    Outline one shared HW module per placement group instead of one module per sink,
    while enforcing that decode/control hardware depends only on the current fetched
    instruction word.
    """

    sources: tuple[SSAValue, ...]
    operations: tuple[Operation, ...]


def slice_decode_hw_modules(module: ModuleOp) -> bool:
    """Outline decode/control slices in all structured run functions.

    Role:
    Walk `func.func` bodies, find supported decode sinks, and append generated HW
    modules to the enclosing builtin module.

    Goal:
    Produce explicit HW module/instance boundaries for select controls, update
    guards, and yielded control predicates while preserving the surrounding
    structured CoreDSL IR.
    """

    changed = False
    counter = 0
    for op in list(module.walk()):
        if not isinstance(op, func.FuncOp) or not op.sym_name.data.endswith("_run"):
            continue
        for block in op.walk_blocks():
            sinks = _decode_sinks_in_block(block)
            if not sinks:
                continue
            outlined = _outline_decode_sinks(module, block, sinks, counter)
            if outlined:
                changed = True
                counter += 1
    if changed:
        pattern = GreedyRewritePatternApplier([RemoveUnusedOperations()])
        PatternRewriteWalker(pattern, post_walk_func=region_dce).rewrite_region(module.body)
    return changed


def _decode_sinks_in_block(block: Block) -> tuple[_DecodeSink, ...]:
    """Return select-control, update-guard, and yield-control sinks.

    Role:
    Identify the exact CoreDSL operands requested as decode HW outputs.

    Goal:
    Keep source/sink discovery typed: `SelectNOp.selector` is operand 0, while a
    guarded `StateUpdateOp` uses the final flattened operand as its write guard, and
    `scf.yield` control operands expose loop/control continuation predicates to the
    same decode slicing boundary.
    """

    sinks: list[_DecodeSink] = []
    for op in block.ops:
        if isinstance(op, SelectNOp):
            if isinstance(op.selector.owner, hw.InstanceOp):
                continue
            sinks.append(_DecodeSink(op.selector, op, 0, _sink_name("sel", len(sinks))))
            continue
        if isinstance(op, StateUpdateOp) and op.guard is not None:
            if isinstance(op.guard.owner, hw.InstanceOp):
                continue
            sinks.append(_DecodeSink(op.guard, op, len(op.operands) - 1, _sink_name("we", len(sinks))))
            continue
        if isinstance(op, scf.YieldOp):
            for operand_index, value in enumerate(op.operands):
                if not _is_yield_control_sink(value, block):
                    continue
                sinks.append(_DecodeSink(value, op, operand_index, _sink_name("yield", len(sinks))))
    return tuple(sinks)


def _is_yield_control_sink(value: SSAValue, block: Block) -> bool:
    """Return whether one `scf.yield` operand should be outlined as control.

    Role:
    Select only same-block one-bit combinational values, such as decode-miss or
    loop-trap predicates, from the operands yielded by structured SCF regions.

    Goal:
    Avoid treating architectural state values, constants, pass-through block
    arguments, or already-outlined instance outputs as new hardware-control sinks.
    """

    if not _is_i1(value):
        return False
    owner = value.owner
    if isinstance(owner, hw.InstanceOp):
        return False
    if not isinstance(owner, Operation) or owner.parent_block() is not block:
        return False
    if isinstance(owner, arith.ConstantOp):
        return False
    return _is_slice_operation(owner)


def _outline_decode_sinks(module: ModuleOp, block: Block, sinks: tuple[_DecodeSink, ...], index: int) -> bool:
    """Outline eligible sinks in one block into one HW module instance.

    Role:
    Build one shared instruction-only slice for all compatible sink operands in a
    block, then replace each exact sink use with one output of the generated
    instance.

    Goal:
    Keep decode/control hardware grouped and instruction-driven.  Sinks that require
    architectural data or any non-instruction source are skipped rather than
    expanding the HW module interface.
    """

    grouped: list[_DecodeSink] = []
    sources: list[SSAValue] = []
    operations: list[Operation] = []
    operation_set: set[Operation] = set()
    for sink in sinks:
        decode_slice = _collect_instruction_only_slice(block, sink.value)
        if decode_slice is None:
            continue
        grouped.append(sink)
        for source in decode_slice.sources:
            if not any(source is existing for existing in sources):
                sources.append(source)
        for op in decode_slice.operations:
            if op in operation_set:
                continue
            operation_set.add(op)
            operations.append(op)
    if not grouped:
        return False
    decode_slice = _DecodeSlice(tuple(sources), tuple(operations))
    insertion_point = min((sink.user for sink in grouped), key=block.get_operation_index)
    if not all(_value_available_before_source(source, block, insertion_point) for source in decode_slice.sources):
        return False
    symbol = f"coredsl_decode_{index}"
    hw_module = _build_hw_module(symbol, tuple(grouped), decode_slice)
    module.body.block.add_op(hw_module)
    instance = hw.InstanceOp(
        f"{symbol}_inst",
        SymbolRefAttr(symbol),
        [(f"in{source_index}", source) for source_index, source in enumerate(decode_slice.sources)],
        [(sink.output_name, sink.value.type) for sink in grouped],
    )
    block.insert_op_before(instance, insertion_point)
    for sink, replacement in zip(grouped, instance.outputs, strict=True):
        sink.value.replace_uses_with_if(replacement, lambda use, sink=sink: use.operation is sink.user and use.index == sink.operand_index)
    return True


def _collect_instruction_only_slice(block: Block, sink: SSAValue) -> _DecodeSlice | None:
    """Return a pure slice if every source is the fetched instruction word.

    Role:
    Recursively collect same-block pure operations that define one control sink,
    stopping only at the packed fetched instruction word.

    Goal:
    Enforce the revised decode/control HW contract: outlined modules receive the
    current instruction as their only input and do not accept architectural data,
    dynamic predicates, block arguments, or state-operation results as ports.
    """

    decode_slice = _collect_slice(block, sink)
    if decode_slice is None:
        return None
    if not decode_slice.sources or any(not _is_fetched_instruction_value(source, block) for source in decode_slice.sources):
        return None
    return decode_slice


def _collect_slice(block: Block, sink: SSAValue) -> _DecodeSlice | None:
    """Return a pure backwards slice rooted at one SSA sink value.

    Role:
    Recursively collect same-block pure operations that define the sink, stopping at
    fetched instruction words, data-dependent one-bit predicates, block arguments,
    state reads, state updates, pc-advance operations, or values defined outside
    the current block.

    Goal:
    Treat stopped values as explicit HW module input ports.  This allows final
    guards that depend on non-field dynamic predicates to remain exact by passing
    those predicates into the decode module rather than silently dropping them.
    """

    operations: list[Operation] = []
    operation_set: set[Operation] = set()
    sources: list[SSAValue] = []

    def add_source(value: SSAValue) -> None:
        if any(value is existing for existing in sources):
            return
        sources.append(value)

    def visit(value: SSAValue) -> None:
        if _is_fetched_instruction_value(value, block) or _is_data_predicate_source(value, block):
            add_source(value)
            return
        owner = value.owner
        if not isinstance(owner, Operation) or owner.parent_block() is not block or not _is_slice_operation(owner):
            add_source(value)
            return
        if owner in operation_set:
            return
        for operand in owner.operands:
            visit(operand)
        operation_set.add(owner)
        operations.append(owner)

    visit(sink)
    if not operations and not sources:
        return None
    return _DecodeSlice(tuple(sources), tuple(operations))


def _value_available_before_source(value: SSAValue, block: Block, insertion_point: Operation) -> bool:
    """Return whether an outlined module input dominates the instance location."""

    owner = value.owner
    return isinstance(owner, Operation) and owner.parent_block() is block and block.get_operation_index(owner) < block.get_operation_index(insertion_point)


def _is_instruction_field_value(value: SSAValue, block: Block) -> bool:
    """Return whether `value` is derived from the fetched instruction word.

    Role:
    Recognize typed `comb.extract`/`comb.concat` values derived from the packed
    fetched instruction word after structured decode has exposed mask and logical
    fields.

    Goal:
    Let dependency classification distinguish decode-field logic from architectural
    data logic.  The actual HW module source boundary is the packed instruction
    word recognized by `_is_fetched_instruction_value`, so field extraction is
    cloned into the outlined decode module.
    """

    owner = value.owner
    if not isinstance(owner, Operation) or owner.parent_block() is not block:
        return False
    if isinstance(owner, comb.ExtractOp):
        return _is_fetched_instruction_value(owner.input, block)
    if isinstance(owner, comb.ConcatOp):
        return all(_is_instruction_field_value(operand, block) or _is_constant_value(operand, block) for operand in owner.inputs)
    return False


def _is_fetched_instruction_value(value: SSAValue, block: Block) -> bool:
    """Return whether `value` is the typed packed instruction fetch word.

    Role:
    Identify the `%instr`-like `comb.concat` word assembled from four byte-wide
    values extracted from the vector-mode CoreDSL memory fetch.

    Goal:
    Use the packed instruction word as the decode HW source port, so all typed
    `comb.extract` and `comb.concat` field logic is cloned inside the HW decode
    module instead of being precomputed at the call site.
    """

    owner = value.owner
    if not isinstance(owner, comb.ConcatOp) or owner.parent_block() is not block:
        return False
    return len(owner.inputs) == 4 and all(_is_fetch_byte_value(operand, block) for operand in owner.inputs)


def _is_fetch_byte_value(value: SSAValue, block: Block) -> bool:
    """Return whether `value` is a byte produced by a CoreDSL state read."""

    owner = value.owner
    if isinstance(owner, StateReadOp):
        return owner.parent_block() is block and isinstance(value.type, IntegerType) and int(value.type.width.data) == 8
    if isinstance(owner, vector.ExtractOp) and owner.parent_block() is block and isinstance(value.type, IntegerType) and int(value.type.width.data) == 8:
        return isinstance(owner.vector.owner, StateReadOp)
    return False


def _is_constant_value(value: SSAValue, block: Block) -> bool:
    """Return whether `value` is a same-block arithmetic constant."""

    owner = value.owner
    return isinstance(owner, arith.ConstantOp) and owner.parent_block() is block


def _is_data_predicate_source(value: SSAValue, block: Block) -> bool:
    """Return whether one `i1` value should enter HW as a dynamic predicate.

    Role:
    Detect pure predicates that depend on architectural data, such as branch
    compares between register values or alignment checks involving PC/data values.

    Goal:
    Preserve exact final guards by passing those dynamic predicates into the decode
    HW module, while still cloning field-only comparisons like `rd != 0` and the
    boolean `comb` logic that combines decode and dynamic predicates.
    """

    if not _is_i1(value):
        return False
    owner = value.owner
    if isinstance(owner, (comb.AndOp, comb.OrOp, comb.XorOp)) and owner.parent_block() is block:
        return False
    return _depends_on_non_field_source(value, block, {})


def _depends_on_instruction_field(value: SSAValue, block: Block, memo: dict[SSAValue, bool]) -> bool:
    """Return whether `value` transitively uses an instruction-field source."""

    if value in memo:
        return memo[value]
    if _is_instruction_field_value(value, block):
        memo[value] = True
        return True
    owner = value.owner
    if not isinstance(owner, Operation) or owner.parent_block() is not block or not _is_slice_operation(owner):
        memo[value] = False
        return False
    result = any(_depends_on_instruction_field(operand, block, memo) for operand in owner.operands)
    memo[value] = result
    return result


def _depends_on_non_field_source(value: SSAValue, block: Block, memo: dict[SSAValue, bool]) -> bool:
    """Return whether `value` transitively uses a non-field, non-constant source."""

    if value in memo:
        return memo[value]
    if _is_instruction_field_value(value, block) or _is_constant_value(value, block):
        memo[value] = False
        return False
    owner = value.owner
    if not isinstance(owner, Operation) or owner.parent_block() is not block or not _is_slice_operation(owner):
        memo[value] = True
        return True
    result = any(_depends_on_non_field_source(operand, block, memo) for operand in owner.operands)
    memo[value] = result
    return result


def _is_i1(value: SSAValue) -> bool:
    """Return whether `value` has one-bit integer type."""

    return isinstance(value.type, IntegerType) and int(value.type.width.data) == 1


def _is_slice_operation(op: Operation) -> bool:
    """Return whether an op may be cloned into a decode HW module.

    Role:
    Accept only side-effect-free, region-free, same-block combinational operations.

    Goal:
    Keep architectural state access and value-state updates outside the HW decode
    module.  Their results may be input ports, but the state operations themselves
    are not cloned into the module.
    """

    if op.regions or op.successors or not op.results:
        return False
    if isinstance(op, (PcAdvanceOp, StateReadOp, StateUpdateOp)):
        return False
    return op.has_trait(Pure, value_if_unregistered=False)


def _build_hw_module(symbol: str, sinks: tuple[_DecodeSink, ...], decode_slice: _DecodeSlice) -> hw.HWModuleOp:
    """Create one `hw.module` containing a cloned grouped decode slice.

    Role:
    Turn slice sources into HW input block arguments and the sink value into one HW
    output.

    Goal:
    Make the source/sink interface explicit and verifier-checkable with xDSL's HW
    dialect data structures.
    """

    input_ports = [hw.ModulePort(StringAttr(f"in{index}"), _port_type(source.type), hw.DirectionAttr(hw.Direction.INPUT)) for index, source in enumerate(decode_slice.sources)]
    output_ports = [hw.ModulePort(StringAttr(sink.output_name), _port_type(sink.value.type), hw.DirectionAttr(hw.Direction.OUTPUT)) for sink in sinks]
    body = Block(arg_types=[source.type for source in decode_slice.sources])
    value_map: dict[SSAValue, SSAValue] = dict(zip(decode_slice.sources, body.args, strict=True))
    for op in decode_slice.operations:
        cloned = op.clone(value_mapper=value_map)
        body.add_op(cloned)
    output_values = [value_map[sink.value] for sink in sinks]
    body.add_op(hw.OutputOp(output_values))
    module_type = hw.ModuleType(ArrayAttr([*input_ports, *output_ports]))
    return hw.HWModuleOp(StringAttr(symbol), module_type, Region(body), visibility="private")


def _port_type(attr: Attribute) -> Attribute:
    """Return an attribute suitable for an HW module port.

    Role:
    Centralize the intentionally small type adaptation used by this prototype pass.

    Goal:
    Keep the pass typed and explicit.  Current decode/control slices use integer,
    index, and vector-like xDSL type attributes directly as HW port types.
    """

    return attr


def _sink_name(prefix: str, index: int) -> str:
    """Return a deterministic output name for one outlined sink."""

    return f"{prefix}{index}"


@dataclass(frozen=True)
class CoreDSLDecodeHWSlicingPass(ModulePass):
    """Outline CoreDSL structured decode/control slices into HW modules."""

    name = "coredsl-decode-hw-slicing"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        del ctx
        slice_decode_hw_modules(op)


__all__ = [
    "CoreDSLDecodeHWSlicingPass",
    "slice_decode_hw_modules",
]
