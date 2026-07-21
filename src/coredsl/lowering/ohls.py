"""Lower CoreDSL ISS models to untimed OHLS CPU tasks.

Role:
Build a synthesizable, full-loop CPU/ISS shape from CoreDSL instruction
descriptions.  The generated task uses `ohls.scratchpad` for architectural
state and instruction memory, decodes fetched instruction words, executes the
matching behavior under a guard, and exits with a trap flag on decode miss.

Goal:
Generate typed OHLS/xDSL IR directly.  This module does not print and reparse
MLIR and does not recover semantics from text; decode, fields, state accesses,
and guarded side effects are all constructed from typed CoreDSL AST/model nodes.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
import sys
from typing import Mapping, Sequence

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.dialects import arith, comb
from xdsl.dialects.builtin import (
    DenseIntOrFPElementsAttr,
    IndexType,
    IntAttr,
    IntegerAttr,
    IntegerType,
    ModuleOp,
    StringAttr,
    TensorType,
    VectorType,
    i1,
    i32,
)
from xdsl.ir import Attribute, Block, Operation, Region, SSAValue

from coredsl.parser.ast import (
    AssignmentExpr,
    BinaryExpr,
    BlockStatement,
    BoolLiteralExpr,
    BreakStatement,
    CallExpr,
    CastExpr,
    CharLiteralExpr,
    ConditionalExpr,
    ContinueStatement,
    DoWhileStatement,
    Expr,
    ExprStatement,
    FloatLiteralExpr,
    ForStatement,
    IfStatement,
    IndexExpr,
    InstructionDef,
    IntLiteralExpr,
    MemberExpr,
    ReferenceExpr,
    ReturnStatement,
    SliceExpr,
    SourceFile,
    SpawnStatement,
    Statement,
    StringLiteralExpr,
    SwitchStatement,
    UnaryExpr,
    WhileStatement,
)

from scheduling.ir.ohls_dialect import (
    ArrayReadOp,
    ArraySyncOp,
    ArrayUpdateOp,
    IOType,
    InterfaceOp,
    IterYieldOp,
    LoadOp as OhlsLoadOp,
    MemType,
    OutputOp,
    ScratchpadOp,
    StoreOp as OhlsStoreOp,
    TaskOp,
    UntimedLoopOp,
)

from coredsl.transforms.decode_simplification import lower_extract_match_any_in_region, merge_extract_match_any_in_region
from coredsl.ir.dialect import DecodeCaseAttr, ExtractMatchAnyOp
from coredsl.model.iss_model import FieldSpec, InstructionSpec, IssModel, StateSpec, build_iss_model
from .semantic import CoreDSLLoweringError
from coredsl.runtime.c_iss import RV32I_INSTRUCTIONS


ADDR_TYPE = i32


@dataclass
class StateHandle:
    """Storage handle and metadata for one CPU-visible state object.

    Role:
    Give CoreDSL lowering one typed record for architectural state independent of
    the selected storage representation: mutable `!ohls.mem` scratchpads in the
    production path, or loop-carried SSA vectors for array-by-value experiments.

    Goal:
    Keep instruction lowering centralized around `_load_state` / `_store_state`
    while preserving the exact element type, signedness, depth, and PC identity
    required by both the generic and RV32I emitters.
    """

    name: str
    type: Attribute
    signed: bool | None
    depth: int
    mem: SSAValue | None = None
    value: SSAValue | None = None
    is_pc: bool = False
    pending_reads: list[SSAValue] = field(default_factory=list)

    @property
    def is_array_value(self) -> bool:
        """Return whether this state is represented as a loop-carried vector."""

        return self.value is not None

    def require_mem(self) -> SSAValue:
        """Return the scratchpad memory handle or fail if this is array-value state."""

        if self.mem is None:
            raise CoreDSLLoweringError(f"state '{self.name}' is not scratchpad-backed")
        return self.mem

    def require_value(self) -> SSAValue:
        """Return the current array-value SSA state or fail if this is a scratchpad."""

        if self.value is None:
            raise CoreDSLLoweringError(f"state '{self.name}' is not array-value-backed")
        return self.value


@dataclass(frozen=True)
class LoweredValue:
    """SSA value plus signedness metadata used during behavior lowering."""

    value: SSAValue
    signed: bool | None


@dataclass(frozen=True)
class StoreTarget:
    """Resolved state write target for a CoreDSL assignment."""

    state: StateHandle
    addr: SSAValue


@dataclass(frozen=True)
class DecodeDispatchEntry:
    """Typed decode result for one candidate instruction.

    Role:
    Carry the explicit `current_match` flag produced by the instruction decoder,
    the `body_guard` used to predicate the flattened instruction body, and the
    typed field extractions consumed by that body.

    Goal:
    Make the OHLS CPU loop look like a switch-case dispatch even when the IR is
    currently emitted as a predicated flat block: only the selected case can have
    architectural side effects, and decode miss is handled separately.
    """

    instruction: InstructionSpec
    current_match: LoweredValue
    body_guard: LoweredValue
    fields: Mapping[str, LoweredValue]


@dataclass(frozen=True)
class DecodeDispatch:
    """Complete typed decode-dispatch status for one fetched instruction.

    Role:
    Bundle all per-instruction dispatch entries together with the accumulated
    `any_match` flag and the illegal-instruction `decode_miss` predicate.

    Goal:
    Keep illegal-op trap generation outside individual instruction bodies so a
    non-selected case is never treated as a trapping case.
    """

    entries: tuple[DecodeDispatchEntry, ...]
    any_match: LoweredValue
    decode_miss: LoweredValue


def lower_source_to_ohls_cpu_module(
    source: SourceFile,
    *,
    program_words: Sequence[int],
    isa_name: str | None = None,
    task_name: str | None = None,
    state_depth_overrides: Mapping[str, int] | None = None,
    array_as_value: bool = False,
) -> ModuleOp:
    """Lower a CoreDSL source file to a full-loop untimed OHLS CPU module.

    Role:
    Provide the library entrypoint used by the manifest-driven CoreDSL frontend.
    It parses no text itself; callers provide the typed CoreDSL AST and the
    finite program image that initializes the generated CPU memory.

    Goal:
    Keep CoreDSL-to-OHLS conversion on typed model objects while allowing the
    flow to override impractically large architectural memory declarations, such
    as RV32I's 4 GiB byte-addressed `MEM`, with an explicit synthesizable depth.
    """

    model = build_iss_model(source, isa_name=isa_name)
    task = lower_iss_model_to_ohls_cpu_task(
        model,
        program_words=program_words,
        task_name=task_name or f"{_symbol_part(model.isa.name)}_cpu",
        state_depth_overrides=state_depth_overrides,
        array_as_value=array_as_value,
    )
    return ModuleOp([task])


def lower_iss_model_to_ohls_cpu_task(
    model: IssModel,
    *,
    program_words: Sequence[int],
    task_name: str,
    state_depth_overrides: Mapping[str, int] | None = None,
    array_as_value: bool = False,
) -> TaskOp:
    """Build one `ohls.task` implementing a fetch/decode/execute ISS loop.

    Role:
    Convert a typed CoreDSL `IssModel` into an untimed OHLS task.  Small toy ISAs
    use the generic behavior lowerer, while the real RV32I model uses a strict
    specialized emitter because its CoreDSL behavior contains declarations,
    conditionals, traps, and memory-width operations not yet handled generically.

    Goal:
    Make unsupported ISA shapes fail explicitly rather than silently dropping
    behavior, while keeping the public lowering API stable for tests and the
    integrated `ohls-cli coredsl2ohls` target.
    """

    if not program_words:
        raise CoreDSLLoweringError("OHLS CPU lowering requires at least one program word")
    task = _build_iss_model_to_ohls_cpu_task(
        model,
        program_words=program_words,
        task_name=task_name,
        state_depth_overrides=state_depth_overrides or {},
        array_as_value=array_as_value,
    )
    return _finalize_ohls_cpu_task(task)


def _build_iss_model_to_ohls_cpu_task(
    model: IssModel,
    *,
    program_words: Sequence[int],
    task_name: str,
    state_depth_overrides: Mapping[str, int] | None = None,
    array_as_value: bool = False,
) -> TaskOp:
    """Build one raw OHLS CPU task before decode legalization runs.

    Role:
    Share the same typed CoreDSL lowering for both the finalized scheduler input
    and the pre-legalization inspection artifact.

    Goal:
    Keep one source of truth for the generated loop body while letting callers
    decide whether to preserve or legalize `coredsl.extract_match_any`.
    """

    if model.isa.name == "RV32I":
        return _lower_rv32i_model_to_ohls_cpu_task(
            model,
            program_words=program_words,
            task_name=task_name,
            state_depth_overrides=state_depth_overrides or {},
            array_as_value=array_as_value,
        )

    entry = Block()
    exit_block = Block()

    done_if = InterfaceOp("done", IOType(i1, StringAttr("out")))
    trap_if = InterfaceOp("trap", IOType(i1, StringAttr("out")))
    entry.add_op(done_if)
    entry.add_op(trap_if)

    instr_type = IntegerType(model.instruction_width)
    imem = _scratchpad(entry, "imem", instr_type, len(program_words), program_words)
    state_handles = _create_state_storage(
        entry,
        model,
        state_depth_overrides=state_depth_overrides,
        array_as_value=array_as_value,
    )
    iter_args = _state_iter_args(state_handles)
    captured_inputs = [imem.mem, *_state_captured_inputs(state_handles)]

    body = _build_cpu_loop_body(model, instr_type, state_handles, imem.mem, array_as_value=array_as_value)
    loop = UntimedLoopOp(
        successor=exit_block,
        result_types=[*[value.type for value in iter_args], i1],
        iter_args=iter_args,
        captured_inputs=captured_inputs,
        body=Region(body),
        loop_header="fetch_decode_execute",
        pipeline_enable=True,
        pipeline_ii=1,
    )
    entry.add_op(loop)

    done_true = _constant(exit_block, 1, i1).value
    exit_block.add_op(OutputOp([done_if.handle, trap_if.handle], [done_true, loop.results[-1]]))
    return TaskOp(task_name, Region([entry, exit_block]))


def _finalize_ohls_cpu_task(task: TaskOp) -> TaskOp:
    """Simplify and legalize CoreDSL decode intermediates inside an OHLS task.

    Role:
    Run the CoreDSL-specific decode merge while `coredsl.extract_match_any`
    predicates are still present, then lower those predicates to plain arithmetic.

    Goal:
    Let the CoreDSL frontend benefit from typed decode semantics without changing
    the scheduler-facing OHLS contract or requiring downstream CoreDSL dialect
    registration.
    """

    merge_extract_match_any_in_region(task.body)
    lower_extract_match_any_in_region(task.body)
    task.verify()
    return task


def _build_cpu_loop_body(
    model: IssModel,
    instr_type: IntegerType,
    state_handles: Mapping[str, StateHandle],
    imem: SSAValue,
    *,
    array_as_value: bool,
) -> Block:
    """Build the single untimed loop body for fetch/decode/execute.

    Role:
    Emit the generic CoreDSL ISS loop body while adapting block-argument layout to
    the selected state representation.

    Goal:
    Keep scratchpad mode byte-for-byte close to the original shape, but place
    array-value state in loop iter arguments so each iteration yields the updated
    vector state for the next iteration.
    """

    iter_args = _state_iter_args(state_handles)
    captured_inputs = [imem, *_state_captured_inputs(state_handles)]
    body = Block(arg_types=[*[value.type for value in iter_args], *[value.type for value in captured_inputs]])
    state_arg_count = len(iter_args) if array_as_value else len(state_handles)
    state_arg_offset = 0 if array_as_value else 1
    imem_arg = body.args[len(iter_args)] if array_as_value else body.args[0]
    body_state = _state_handles_from_body_args(
        state_handles,
        body.args[state_arg_offset : state_arg_offset + state_arg_count],
    )
    pc = body_state[model.pc_name]
    pc_value = _load_state(body, pc, _addr_const(body, 0))
    pc_addr = _coerce(body, pc_value, ADDR_TYPE, False).value
    instr = OhlsLoadOp(imem_arg, pc_addr, None, instr_type, latency=1)
    body.add_op(instr)

    dispatch = _build_decode_dispatch(body, instr.value, instr_type, model.instructions)
    for entry in dispatch.entries:
        lowerer = _InstructionBehaviorLowerer(body, body_state, entry.fields, entry.body_guard, model.pc_name)
        lowerer.lower_instruction(entry.instruction.instruction)
        if not lowerer.pc_written:
            next_pc = _add(body, pc_value, _constant(body, 1, pc_value.value.type), pc_value.signed)
            _store_state(body, pc, _addr_const(body, 0), _coerce(body, next_pc, pc.type, pc.signed), entry.body_guard)

    trap = dispatch.decode_miss
    body.add_op(IterYieldOp([dispatch.any_match.value, *_state_yield_values(body_state), trap.value]))
    return body


def _create_state_storage(
    entry: Block,
    model: IssModel,
    *,
    state_depth_overrides: Mapping[str, int] | None = None,
    state_init_overrides: Mapping[str, Sequence[int]] | None = None,
    array_as_value: bool = False,
) -> dict[str, StateHandle]:
    """Create architectural state in the requested OHLS storage form.

    Role:
    Centralize the choice between mutable scratchpad state and SSA vector state so
    the generic and RV32I emitters both receive the same `StateHandle` contract.

    Goal:
    Make array-by-value lowering an opt-in representation change without changing
    CoreDSL semantics, state depths, initial values, or explicit RV32I memory
    sizing rules.
    """

    if array_as_value:
        return _create_state_array_values(
            entry,
            model,
            state_depth_overrides=state_depth_overrides,
            state_init_overrides=state_init_overrides,
        )
    return _create_state_scratchpads(
        entry,
        model,
        state_depth_overrides=state_depth_overrides,
        state_init_overrides=state_init_overrides,
    )


def _create_state_scratchpads(
    entry: Block,
    model: IssModel,
    *,
    state_depth_overrides: Mapping[str, int] | None = None,
    state_init_overrides: Mapping[str, Sequence[int]] | None = None,
) -> dict[str, StateHandle]:
    """Create scratchpads for architectural state and synthesized PC.

    Role:
    Materialize CoreDSL architectural state as explicit OHLS local scratchpads.

    Goal:
    Preserve typed state names/types while allowing the integrated flow to make
    large abstract memories finite through manifest-provided depths and to seed
    instruction bytes into RV32I's unified `MEM` scratchpad.
    """

    state: dict[str, StateHandle] = {}
    depth_overrides = state_depth_overrides or {}
    init_overrides = state_init_overrides or {}
    for spec in model.state:
        depth = int(depth_overrides.get(spec.name, spec.depth))
        if depth <= 0:
            raise CoreDSLLoweringError(f"scratchpad '{spec.name}' depth must be positive")
        if depth < len(spec.init_values):
            raise CoreDSLLoweringError(
                f"scratchpad '{spec.name}' override depth {depth} is smaller than its initializer"
            )
        init_values = tuple(init_overrides.get(spec.name, spec.init_values))
        if len(init_values) > depth:
            raise CoreDSLLoweringError(
                f"scratchpad '{spec.name}' initializer has {len(init_values)} entries for depth {depth}"
            )
        scratch = _scratchpad(entry, spec.name, spec.type, depth, init_values)
        state[spec.name] = StateHandle(spec.name, spec.type, spec.signed, depth, mem=scratch.mem, is_pc=spec.name == model.pc_name)
    if model.pc_name not in state:
        scratch = _scratchpad(entry, model.pc_name, ADDR_TYPE, 1, [0])
        state[model.pc_name] = StateHandle(model.pc_name, ADDR_TYPE, False, 1, mem=scratch.mem, is_pc=True)
    return state


def _create_state_array_values(
    entry: Block,
    model: IssModel,
    *,
    state_depth_overrides: Mapping[str, int] | None = None,
    state_init_overrides: Mapping[str, Sequence[int]] | None = None,
) -> dict[str, StateHandle]:
    """Create vector constants for loop-carried architectural state.

    Role:
    Materialize each CoreDSL state object as a rank-1 vector value whose lanes
    correspond to the finite architectural-state depth used by the OHLS task.

    Goal:
    Provide the source SSA values consumed by `ohls.array.read/update/sync` while
    preserving explicit initializers, including the RV32I program byte image in
    `MEM`.
    """

    state: dict[str, StateHandle] = {}
    depth_overrides = state_depth_overrides or {}
    init_overrides = state_init_overrides or {}
    for spec in model.state:
        depth = int(depth_overrides.get(spec.name, spec.depth))
        init_values = tuple(init_overrides.get(spec.name, spec.init_values))
        value = _array_value(entry, spec.name, spec.type, depth, init_values)
        state[spec.name] = StateHandle(spec.name, spec.type, spec.signed, depth, value=value, is_pc=spec.name == model.pc_name)
    if model.pc_name not in state:
        value = _array_value(entry, model.pc_name, ADDR_TYPE, 1, [0])
        state[model.pc_name] = StateHandle(model.pc_name, ADDR_TYPE, False, 1, value=value, is_pc=True)
    return state


def _state_iter_args(state_handles: Mapping[str, StateHandle]) -> list[SSAValue]:
    """Return array-value state seeds in deterministic model-state order."""

    return [handle.require_value() for handle in state_handles.values() if handle.is_array_value]


def _state_captured_inputs(state_handles: Mapping[str, StateHandle]) -> list[SSAValue]:
    """Return scratchpad state captures in deterministic model-state order."""

    return [handle.require_mem() for handle in state_handles.values() if not handle.is_array_value]


def _state_yield_values(state_handles: Mapping[str, StateHandle]) -> list[SSAValue]:
    """Return current array-value states that must feed the next loop iteration."""

    return [handle.require_value() for handle in state_handles.values() if handle.is_array_value]


def _state_handles_from_body_args(
    state_handles: Mapping[str, StateHandle],
    args: Sequence[SSAValue],
) -> dict[str, StateHandle]:
    """Rebuild state handles around loop body block arguments.

    Role:
    Translate entry-block state handles into body-local handles whose storage SSA
    values are the block arguments supplied by `ohls.untimed.loop`.

    Goal:
    Let the same instruction emitters update body-local array-value handles while
    leaving the entry-block seed handles unchanged for loop construction.
    """

    if len(args) != len(state_handles):
        raise CoreDSLLoweringError("internal CoreDSL lowering error: state argument arity mismatch")
    out: dict[str, StateHandle] = {}
    for arg, (name, handle) in zip(args, state_handles.items()):
        if handle.is_array_value:
            arg.name_hint = _array_state_hint(handle.name)
            out[name] = StateHandle(handle.name, handle.type, handle.signed, handle.depth, value=arg, is_pc=handle.is_pc)
        else:
            arg.name_hint = _symbol_part(handle.name)
            out[name] = StateHandle(handle.name, handle.type, handle.signed, handle.depth, mem=arg, is_pc=handle.is_pc)
    return out


def _lower_rv32i_model_to_ohls_cpu_task(
    model: IssModel,
    *,
    program_words: Sequence[int],
    task_name: str,
    state_depth_overrides: Mapping[str, int],
    array_as_value: bool,
) -> TaskOp:
    """Build a strict typed OHLS CPU task for the pinned base RV32I model.

    Role:
    Lower the full Seal5/CoreDSL `InstructionSet RV32I` shape into one untimed
    fetch/decode/execute loop.  This path exists because the generic CoreDSL
    behavior lowerer is intentionally small and does not yet support the local
    declarations, conditionals, and extern trap calls used by real RV32I bodies.

    Goal:
    Support all base RV32I instructions from the typed model without parsing
    CoreDSL text or silently skipping unsupported behavior.  The manifest must
    supply a finite `MEM` depth so the abstract 4 GiB CoreDSL memory becomes a
    concrete OHLS scratchpad.
    """

    _validate_rv32i_ohls_model(model)
    memory_depth = _rv32i_memory_depth(model, state_depth_overrides)
    program_bytes = _program_words_to_le_bytes(program_words)
    if len(program_bytes) > memory_depth:
        raise CoreDSLLoweringError(
            f"RV32I program image uses {len(program_bytes)} bytes but MEM depth is {memory_depth}"
        )

    entry = Block()
    exit_block = Block()
    done_if = InterfaceOp("done", IOType(i1, StringAttr("out")))
    trap_if = InterfaceOp("trap", IOType(i1, StringAttr("out")))
    entry.add_op(done_if)
    entry.add_op(trap_if)

    overrides = dict(state_depth_overrides)
    overrides["MEM"] = memory_depth
    state_handles = _create_state_storage(
        entry,
        model,
        state_depth_overrides=overrides,
        state_init_overrides={"MEM": program_bytes},
        array_as_value=array_as_value,
    )
    iter_args = _state_iter_args(state_handles)
    captured_inputs = _state_captured_inputs(state_handles)
    body = _build_rv32i_loop_body(model, state_handles, memory_depth)
    loop = UntimedLoopOp(
        successor=exit_block,
        result_types=[*[value.type for value in iter_args], i1],
        iter_args=iter_args,
        captured_inputs=captured_inputs,
        body=Region(body),
        loop_header="rv32i_fetch_decode_execute",
        pipeline_enable=True,
        pipeline_ii=1,
    )
    entry.add_op(loop)

    done_true = _constant(exit_block, 1, i1).value
    exit_block.add_op(OutputOp([done_if.handle, trap_if.handle], [done_true, loop.results[-1]]))
    return TaskOp(task_name, Region([entry, exit_block]))


def _validate_rv32i_ohls_model(model: IssModel) -> None:
    """Reject CoreDSL models that are not the supported base RV32I contract.

    Role:
    Keep the integrated RV32I frontend honest by checking the typed model before
    any OHLS is emitted.

    Goal:
    Fail explicitly if the source selects an extension ISA, omits a required
    instruction/state object, or changes XLEN/RFS in a way the specialized RV32I
    emitter does not implement.
    """

    if model.isa.name != "RV32I":
        raise CoreDSLLoweringError(f"RV32I OHLS lowering supports ISA 'RV32I', got '{model.isa.name}'")
    if model.instruction_width != 32:
        raise CoreDSLLoweringError(f"RV32I OHLS lowering requires 32-bit instructions, got {model.instruction_width}")
    if model.constants.get("XLEN") != 32 or model.constants.get("RFS") != 32:
        raise CoreDSLLoweringError("RV32I OHLS lowering requires XLEN = 32 and RFS = 32")
    state_by_name = {state.name: state for state in model.state}
    for required in ("X", "PC", "MEM"):
        if required not in state_by_name:
            raise CoreDSLLoweringError(f"RV32I OHLS model is missing architectural state '{required}'")
    if state_by_name["X"].depth != 32:
        raise CoreDSLLoweringError(f"RV32I OHLS lowering requires X depth 32, got {state_by_name['X'].depth}")
    instruction_names = {instruction.instruction.name for instruction in model.instructions}
    missing = sorted(RV32I_INSTRUCTIONS - instruction_names)
    unsupported = sorted(instruction_names - RV32I_INSTRUCTIONS)
    if missing:
        raise CoreDSLLoweringError(f"RV32I OHLS model is missing instructions: {', '.join(missing)}")
    if unsupported:
        raise CoreDSLLoweringError(f"RV32I OHLS lowering does not support instructions: {', '.join(unsupported)}")


def _rv32i_memory_depth(model: IssModel, state_depth_overrides: Mapping[str, int]) -> int:
    """Return the explicit finite RV32I `MEM` depth requested by the flow.

    Role:
    Bridge CoreDSL's architectural memory declaration and OHLS's finite local
    scratchpad requirement.

    Goal:
    Avoid silently shrinking or materializing RV32I's declared 4 GiB memory; the
    user-facing manifest must state the intended synthesizable memory depth.
    """

    if "MEM" not in state_depth_overrides:
        mem_state = next((state for state in model.state if state.name == "MEM"), None)
        declared = mem_state.depth if mem_state is not None else "unknown"
        raise CoreDSLLoweringError(
            "RV32I OHLS lowering requires explicit coredsl_memory_depth for MEM "
            f"because the CoreDSL declaration depth is {declared}"
        )
    depth = int(state_depth_overrides["MEM"])
    if depth < 4:
        raise CoreDSLLoweringError("RV32I coredsl_memory_depth must be at least 4 bytes")
    if depth > 0x7FFFFFFF:
        raise CoreDSLLoweringError("RV32I coredsl_memory_depth must fit the OHLS i32 depth attribute")
    return depth


def _program_words_to_le_bytes(program_words: Sequence[int]) -> tuple[int, ...]:
    """Convert 32-bit instruction words to a little-endian byte image.

    Role:
    Seed RV32I's unified byte-addressed `MEM` scratchpad from the manifest's
    word-oriented program list.

    Goal:
    Keep the user-facing manifest compact while preserving RISC-V's instruction
    fetch byte order in the generated OHLS memory initialization.
    """

    data: list[int] = []
    for index, word in enumerate(program_words):
        value = int(word)
        if value < 0 or value > 0xFFFFFFFF:
            raise CoreDSLLoweringError(f"RV32I program word {index} is outside uint32 range: {word}")
        data.extend(
            [
                value & 0xFF,
                (value >> 8) & 0xFF,
                (value >> 16) & 0xFF,
                (value >> 24) & 0xFF,
            ]
        )
    return tuple(data)


def _build_rv32i_loop_body(
    model: IssModel,
    state_handles: Mapping[str, StateHandle],
    memory_depth: int,
) -> Block:
    """Build the RV32I byte-fetch/decode/execute loop body.

    Role:
    Create the loop region captured by the RV32I `ohls.untimed.loop` operation.

    Goal:
    Evaluate fetch errors and decode misses in the same S0 loop body and guard
    all architectural writes by typed decode predicates so unsupported or trapped
    instructions cannot commit spurious side effects.
    """

    state_args = [*_state_iter_args(state_handles), *_state_captured_inputs(state_handles)]
    body = Block(arg_types=[value.type for value in state_args])
    body_state = _state_handles_from_body_args(state_handles, body.args)
    pc = body_state[model.pc_name]
    mem = body_state["MEM"]
    pc_value = _coerce(body, _load_state(body, pc, _addr_const(body, 0)), i32, False)
    instr, fetch_ok = _rv32i_fetch_instruction(body, mem, pc_value, memory_depth)

    dispatch = _build_decode_dispatch(body, instr.value, i32, model.instructions, active_guard=fetch_ok)
    trap = _not_i1(body, fetch_ok)
    for entry in dispatch.entries:
        lowerer = _RV32IInstructionLowerer(body, body_state, entry.fields, entry.body_guard, pc_value, memory_depth)
        trap = _or_i1(body, trap, lowerer.lower(entry.instruction.instruction.name))

    trap = _or_i1(body, trap, dispatch.decode_miss)
    dpc = body_state.get("DPC")
    if dpc is not None:
        _store_state(body, dpc, _addr_const(body, 0), _coerce(body, pc_value, dpc.type, dpc.signed), trap)
    body.add_op(IterYieldOp([_not_i1(body, trap).value, *_state_yield_values(body_state), trap.value]))
    return body


class _RV32IInstructionLowerer:
    """Emit OHLS operations for one decoded base RV32I instruction.

    Role:
    Encapsulate the hardcoded base RV32I semantics needed by the integrated
    CoreDSL frontend while still consuming typed `InstructionSpec` field layout.

    Goal:
    Keep the specialized emitter strict and readable: each supported instruction
    name maps to explicit arithmetic, memory, register, PC, and trap operations;
    an unknown name is an error, not a skipped behavior.
    """

    def __init__(
        self,
        block: Block,
        state: Mapping[str, StateHandle],
        fields: Mapping[str, LoweredValue],
        guard: LoweredValue,
        pc_value: LoweredValue,
        memory_depth: int,
    ) -> None:
        self.block = block
        self.state = state
        self.fields = fields
        self.guard = guard
        self.pc_value = pc_value
        self.memory_depth = memory_depth

    def lower(self, name: str) -> LoweredValue:
        """Lower one supported RV32I instruction and return its trap guard."""

        if name == "LUI":
            self.write_rd(self.field_i32("imm"))
            return self.finish_linear()
        if name == "AUIPC":
            self.write_rd(_add(self.block, self.pc_value, self.field_i32("imm"), False))
            return self.finish_linear()
        if name == "JAL":
            return self.lower_jal()
        if name == "JALR":
            return self.lower_jalr()
        if name in {"BEQ", "BNE", "BLT", "BGE", "BLTU", "BGEU"}:
            return self.lower_branch(name)
        if name in {"LB", "LH", "LW", "LBU", "LHU"}:
            return self.lower_load(name)
        if name in {"SB", "SH", "SW"}:
            return self.lower_store(name)
        if name in {"ADDI", "SLTI", "SLTIU", "XORI", "ORI", "ANDI"}:
            return self.lower_alu_imm(name)
        if name in {"SLLI", "SRLI", "SRAI"}:
            return self.lower_shift_imm(name)
        if name in {"ADD", "SUB", "SLL", "SLT", "SLTU", "XOR", "SRL", "SRA", "OR", "AND"}:
            return self.lower_alu_reg(name)
        if name == "FENCE":
            return self.lower_fence()
        if name in {"ECALL", "EBREAK", "MRET"}:
            return self.guard
        if name == "WFI":
            return self.finish_linear()
        raise CoreDSLLoweringError(f"RV32I OHLS lowering does not implement instruction '{name}'")

    def field_i32(self, name: str) -> LoweredValue:
        """Return one decoded field as an unsigned i32 value."""

        if name not in self.fields:
            raise CoreDSLLoweringError(f"RV32I instruction is missing field '{name}'")
        return _coerce(self.block, self.fields[name], i32, False)

    def imm_signed(self, bits: int) -> LoweredValue:
        """Return the decoded `imm` field sign-extended to i32."""

        return _sign_extend_i32(self.block, self.fields["imm"], bits)

    def reg(self, field_name: str) -> LoweredValue:
        """Load an RV32I integer register selected by a decoded field."""

        return _load_state(self.block, self.state["X"], self.field_i32(field_name).value, self.guard)

    def write_rd(self, value: LoweredValue, guard: LoweredValue | None = None) -> None:
        """Store a value to `rd` while preserving the hardwired x0 contract."""

        rd = self.field_i32("rd")
        rd_nonzero = _cmp(self.block, rd, _constant(self.block, 0, i32), "ne")
        write_guard = _and_i1(self.block, guard or self.guard, rd_nonzero)
        _store_state(
            self.block,
            self.state["X"],
            rd.value,
            _coerce(self.block, value, self.state["X"].type, self.state["X"].signed),
            write_guard,
        )

    def store_pc(self, value: LoweredValue, guard: LoweredValue) -> None:
        """Store the next byte-addressed PC under an explicit guard."""

        pc = self.state["PC"]
        _store_state(self.block, pc, _addr_const(self.block, 0), _coerce(self.block, value, pc.type, pc.signed), guard)

    def finish_linear(self, trap: LoweredValue | None = None) -> LoweredValue:
        """Commit the default `PC += 4` transition unless this instruction traps."""

        trap_guard = trap or _constant(self.block, 0, i1)
        pc_guard = _and_i1(self.block, self.guard, _not_i1(self.block, trap_guard))
        self.store_pc(_add(self.block, self.pc_value, _constant(self.block, 4, i32), False), pc_guard)
        return trap_guard

    def lower_jal(self) -> LoweredValue:
        """Lower JAL, including target alignment trap handling."""

        offset = self.imm_signed(21)
        target = _add(self.block, self.pc_value, offset, False)
        trap = _and_i1(self.block, self.guard, _misaligned_i32(self.block, target))
        commit_guard = _and_i1(self.block, self.guard, _not_i1(self.block, trap))
        self.write_rd(_add(self.block, self.pc_value, _constant(self.block, 4, i32), False), commit_guard)
        self.store_pc(target, commit_guard)
        return trap

    def lower_jalr(self) -> LoweredValue:
        """Lower JALR, including bit-zero clearing and alignment traps."""

        base = self.reg("rs1")
        raw_target = _add(self.block, base, self.imm_signed(12), False)
        target = _and(self.block, raw_target, _constant(self.block, ~1, i32), False)
        trap = _and_i1(self.block, self.guard, _misaligned_i32(self.block, target))
        commit_guard = _and_i1(self.block, self.guard, _not_i1(self.block, trap))
        self.write_rd(_add(self.block, self.pc_value, _constant(self.block, 4, i32), False), commit_guard)
        self.store_pc(target, commit_guard)
        return trap

    def lower_branch(self, name: str) -> LoweredValue:
        """Lower one RV32I conditional branch instruction."""

        lhs = self.reg("rs1")
        rhs = self.reg("rs2")
        predicate = {
            "BEQ": "eq",
            "BNE": "ne",
            "BLT": "slt",
            "BGE": "sge",
            "BLTU": "ult",
            "BGEU": "uge",
        }[name]
        taken = _cmp(self.block, lhs, rhs, predicate)
        target = _add(self.block, self.pc_value, self.imm_signed(13), False)
        taken_and_bad = _and_i1(self.block, taken, _misaligned_i32(self.block, target))
        trap = _and_i1(self.block, self.guard, taken_and_bad)
        pc_plus4 = _add(self.block, self.pc_value, _constant(self.block, 4, i32), False)
        next_pc = _select(self.block, taken, target, pc_plus4, False)
        pc_guard = _and_i1(self.block, self.guard, _not_i1(self.block, trap))
        self.store_pc(next_pc, pc_guard)
        return trap

    def lower_load(self, name: str) -> LoweredValue:
        """Lower RV32I little-endian byte/half/word loads."""

        base = self.reg("rs1")
        addr = _add(self.block, base, self.imm_signed(12), False)
        width = {"LB": 1, "LBU": 1, "LH": 2, "LHU": 2, "LW": 4}[name]
        access_ok = _memory_access_ok(self.block, addr, width, self.memory_depth)
        trap = _and_i1(self.block, self.guard, _not_i1(self.block, access_ok))
        read_guard = _and_i1(self.block, self.guard, access_ok)
        value = _rv32i_load_bytes(self.block, self.state["MEM"], addr, width, access_ok)
        if name == "LB":
            value = _sign_extend_i32(self.block, value, 8)
        elif name == "LH":
            value = _sign_extend_i32(self.block, value, 16)
        self.write_rd(value, read_guard)
        return self.finish_linear(trap)

    def lower_store(self, name: str) -> LoweredValue:
        """Lower RV32I little-endian byte/half/word stores."""

        base = self.reg("rs1")
        addr = _add(self.block, base, self.imm_signed(12), False)
        width = {"SB": 1, "SH": 2, "SW": 4}[name]
        access_ok = _memory_access_ok(self.block, addr, width, self.memory_depth)
        trap = _and_i1(self.block, self.guard, _not_i1(self.block, access_ok))
        store_guard = _and_i1(self.block, self.guard, access_ok)
        _rv32i_store_bytes(self.block, self.state["MEM"], addr, self.reg("rs2"), width, access_ok, store_guard)
        return self.finish_linear(trap)

    def lower_alu_imm(self, name: str) -> LoweredValue:
        """Lower RV32I register-immediate arithmetic and comparisons."""

        lhs = self.reg("rs1")
        imm = self.imm_signed(12)
        if name == "ADDI":
            value = _add(self.block, lhs, imm, False)
        elif name == "SLTI":
            value = _coerce(self.block, _cmp(self.block, lhs, imm, "slt"), i32, False)
        elif name == "SLTIU":
            value = _coerce(self.block, _cmp(self.block, lhs, imm, "ult"), i32, False)
        elif name == "XORI":
            value = _xor(self.block, lhs, imm, False)
        elif name == "ORI":
            value = _or(self.block, lhs, imm, False)
        elif name == "ANDI":
            value = _and(self.block, lhs, imm, False)
        else:  # pragma: no cover - guarded by caller dispatch
            raise CoreDSLLoweringError(f"unsupported RV32I immediate op '{name}'")
        self.write_rd(value)
        return self.finish_linear()

    def lower_shift_imm(self, name: str) -> LoweredValue:
        """Lower RV32I immediate shift operations."""

        lhs = self.reg("rs1")
        shamt = self.field_i32("shamt")
        if name == "SLLI":
            value = _shli(self.block, lhs, shamt, False)
        elif name == "SRLI":
            value = _shrui(self.block, lhs, shamt, False)
        elif name == "SRAI":
            op = arith.ShRSIOp(lhs.value, shamt.value, i32)
            self.block.add_op(op)
            value = LoweredValue(op.result, False)
        else:  # pragma: no cover - guarded by caller dispatch
            raise CoreDSLLoweringError(f"unsupported RV32I shift immediate op '{name}'")
        self.write_rd(value)
        return self.finish_linear()

    def lower_alu_reg(self, name: str) -> LoweredValue:
        """Lower RV32I register-register arithmetic and comparisons."""

        lhs = self.reg("rs1")
        rhs = self.reg("rs2")
        shamt = _and(self.block, rhs, _constant(self.block, 31, i32), False)
        if name == "ADD":
            value = _add(self.block, lhs, rhs, False)
        elif name == "SUB":
            value = _sub(self.block, lhs, rhs, False)
        elif name == "SLL":
            value = _shli(self.block, lhs, shamt, False)
        elif name == "SLT":
            value = _coerce(self.block, _cmp(self.block, lhs, rhs, "slt"), i32, False)
        elif name == "SLTU":
            value = _coerce(self.block, _cmp(self.block, lhs, rhs, "ult"), i32, False)
        elif name == "XOR":
            value = _xor(self.block, lhs, rhs, False)
        elif name == "SRL":
            value = _shrui(self.block, lhs, shamt, False)
        elif name == "SRA":
            op = arith.ShRSIOp(lhs.value, shamt.value, i32)
            self.block.add_op(op)
            value = LoweredValue(op.result, False)
        elif name == "OR":
            value = _or(self.block, lhs, rhs, False)
        elif name == "AND":
            value = _and(self.block, lhs, rhs, False)
        else:  # pragma: no cover - guarded by caller dispatch
            raise CoreDSLLoweringError(f"unsupported RV32I register op '{name}'")
        self.write_rd(value)
        return self.finish_linear()

    def lower_fence(self) -> LoweredValue:
        """Lower FENCE as the CoreDSL-visible FENCE state update."""

        fence_state = self.state.get("FENCE")
        if fence_state is not None:
            value = _or(
                self.block,
                _shli(self.block, self.field_i32("pred"), _constant(self.block, 4, i32), False),
                self.field_i32("succ"),
                False,
            )
            _store_state(self.block, fence_state, _addr_const(self.block, 0), _coerce(self.block, value, fence_state.type, fence_state.signed), self.guard)
        return self.finish_linear()


def _rv32i_fetch_instruction(
    block: Block,
    mem: StateHandle,
    pc_value: LoweredValue,
    memory_depth: int,
) -> tuple[LoweredValue, LoweredValue]:
    """Fetch one little-endian RV32I instruction word from byte memory.

    Role:
    Implement the typed fetch side of RV32I's unified instruction/data memory.

    Goal:
    Produce both the fetched i32 word and an S0-valid fetch guard so decode and
    architectural writes are suppressed when PC alignment or bounds checks fail.
    """

    max_pc = memory_depth - 4
    pc_in_range = _cmp(block, pc_value, _constant(block, max_pc, i32), "ule")
    pc_aligned = _cmp(
        block,
        _and(block, pc_value, _constant(block, 3, i32), False),
        _constant(block, 0, i32),
        "eq",
    )
    fetch_ok = _and_i1(block, pc_in_range, pc_aligned)
    safe_pc = _select(block, fetch_ok, pc_value, _constant(block, 0, i32), False)
    return _rv32i_load_bytes(block, mem, safe_pc, 4, _constant(block, 1, i1)), fetch_ok


def _rv32i_load_bytes(
    block: Block,
    mem: StateHandle,
    addr: LoweredValue,
    width: int,
    access_ok: LoweredValue,
) -> LoweredValue:
    """Load a little-endian 1/2/4-byte unsigned value from RV32I `MEM`.

    Role:
    Materialize RV32I byte-addressed memory reads using OHLS scratchpad loads.

    Goal:
    Keep all memory semantics typed and guard-safe by selecting address zero when
    an access has already been classified as invalid.
    """

    safe_base = _select(block, access_ok, addr, _constant(block, 0, i32), False)
    value = _constant(block, 0, i32)
    for offset in range(width):
        byte_addr = _add(block, safe_base, _constant(block, offset, i32), False)
        byte = _load_state(block, mem, byte_addr.value)
        byte_i32 = _coerce(block, LoweredValue(byte.value, False), i32, False)
        if offset:
            byte_i32 = _shli(block, byte_i32, _constant(block, offset * 8, i32), False)
        value = _or(block, value, byte_i32, False)
    return value


def _rv32i_store_bytes(
    block: Block,
    mem: StateHandle,
    addr: LoweredValue,
    value: LoweredValue,
    width: int,
    access_ok: LoweredValue,
    guard: LoweredValue,
) -> None:
    """Store a little-endian 1/2/4-byte value to RV32I `MEM`.

    Role:
    Materialize byte-addressed RV32I stores with one guarded OHLS store per byte.

    Goal:
    Preserve the side-effect contract: invalid accesses trap and do not commit;
    valid stores write only under the decoded instruction guard.
    """

    safe_base = _select(block, access_ok, addr, _constant(block, 0, i32), False)
    for offset in range(width):
        byte_addr = _add(block, safe_base, _constant(block, offset, i32), False)
        shifted = value if offset == 0 else _shrui(block, value, _constant(block, offset * 8, i32), False)
        byte = _coerce(block, _and(block, shifted, _constant(block, 0xFF, i32), False), mem.type, False)
        _store_state(block, mem, byte_addr.value, byte, guard)


def _memory_access_ok(block: Block, addr: LoweredValue, width: int, memory_depth: int) -> LoweredValue:
    """Return whether an RV32I memory access fits in the finite OHLS memory.

    Role:
    Translate the manifest-provided finite memory depth into explicit access
    predicates consumed by RV32I load/store lowering.

    Goal:
    Make out-of-range accesses visible as traps instead of relying on backend
    undefined behavior or silently clipping addresses.
    """

    if width <= 0:
        raise CoreDSLLoweringError("RV32I memory access width must be positive")
    max_addr = memory_depth - width
    if max_addr < 0:
        return _constant(block, 0, i1)
    return _cmp(block, addr, _constant(block, max_addr, i32), "ule")


def _misaligned_i32(block: Block, value: LoweredValue) -> LoweredValue:
    """Return whether an RV32I control-flow target violates 4-byte alignment."""

    low = _and(block, value, _constant(block, 3, i32), False)
    return _cmp(block, low, _constant(block, 0, i32), "ne")


def _sign_extend_i32(block: Block, value: LoweredValue, bits: int) -> LoweredValue:
    """Sign-extend a decoded RV32I field or memory value to i32."""

    if bits <= 0 or bits > 32:
        raise CoreDSLLoweringError(f"cannot sign-extend {bits} bits to i32")
    coerced = _coerce(block, value, i32, False)
    if bits == 32:
        return LoweredValue(coerced.value, True)
    shift = 32 - bits
    shifted = _shli(block, coerced, _constant(block, shift, i32), False)
    op = arith.ShRSIOp(shifted.value, _constant(block, shift, i32).value, i32)
    block.add_op(op)
    return LoweredValue(op.result, True)


def _select(
    block: Block,
    cond: LoweredValue,
    when_true: LoweredValue,
    when_false: LoweredValue,
    signed: bool | None,
) -> LoweredValue:
    """Append a typed integer select operation."""

    lhs, rhs, _ = _match_values(block, when_true, when_false, cond)
    op = arith.SelectOp(cond.value, lhs.value, rhs.value)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _cmp(block: Block, lhs: LoweredValue, rhs: LoweredValue, predicate: str) -> LoweredValue:
    """Append an integer comparison after matching operand widths."""

    lhs, rhs, _ = _match_values(block, lhs, rhs, predicate)
    op = arith.CmpiOp(lhs.value, rhs.value, predicate)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _and_i1(block: Block, lhs: LoweredValue, rhs: LoweredValue) -> LoweredValue:
    """Append boolean AND over i1 values."""

    op = arith.AndIOp(lhs.value, rhs.value, i1)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _not_i1(block: Block, value: LoweredValue) -> LoweredValue:
    """Append boolean NOT over an i1 value."""

    return _xor_i1(block, value, _constant(block, 1, i1))


def _scratchpad(block: Block, name: str, value_type: Attribute, depth: int, init_values: Sequence[int]) -> ScratchpadOp:
    """Append an OHLS scratchpad with optional dense integer initialization.

    Role:
    Emit the typed `ohls.scratchpad` operation used for CoreDSL architectural
    state and local instruction/data memory.

    Goal:
    Avoid materializing large all-zero dense tensors.  A missing `init` attribute
    denotes the same zero-initialized scratchpad contract while keeping RV32I
    memory depths practical for the integrated flow.
    """

    if depth <= 0:
        raise CoreDSLLoweringError(f"scratchpad '{name}' depth must be positive")
    needs_init = any(int(value) != 0 for value in init_values)
    mem_type = MemType.new(
        [
            StringAttr(_symbol_part(name)),
            ADDR_TYPE,
            value_type,
            StringAttr("local"),
            IntAttr(1024 if depth == 1 else 2),
            IntAttr(1),
            IntAttr(1),
            IntAttr(0),
            IntAttr(1),
            IntAttr(1),
        ]
    )
    init = None
    if needs_init:
        values = list(init_values[:depth]) + [0] * max(0, depth - len(init_values))
        init = DenseIntOrFPElementsAttr.from_list(TensorType(value_type, [depth]), values)
    scratch = ScratchpadOp(mem_type, depth, init=init)
    scratch.mem.name_hint = _symbol_part(name)
    block.add_op(scratch)
    return scratch


def _array_value(block: Block, name: str, value_type: Attribute, depth: int, init_values: Sequence[int]) -> SSAValue:
    """Append a dense vector constant for one array-by-value state object.

    Role:
    Seed loop-carried CoreDSL architectural state when array-by-value mode is
    selected.  The vector lanes match the same finite depth used by scratchpad
    lowering.

    Goal:
    Preserve explicit non-zero initializers while keeping all-zero state compact
    through MLIR dense splat encoding instead of emitting a large literal list.
    """

    if depth <= 0:
        raise CoreDSLLoweringError(f"array-value state '{name}' depth must be positive")
    if len(init_values) > depth:
        raise CoreDSLLoweringError(
            f"array-value state '{name}' initializer has {len(init_values)} entries for depth {depth}"
        )
    values = list(init_values[:depth]) + [0] * max(0, depth - len(init_values))
    dense_values = values if any(int(value) != 0 for value in values) else [0]
    vector_type = VectorType(value_type, [depth])
    init = DenseIntOrFPElementsAttr.from_list(vector_type, dense_values)
    const = arith.ConstantOp(init, vector_type)
    const.result.name_hint = _array_state_hint(name)
    block.add_op(const)
    return const.result


class _InstructionBehaviorLowerer:
    """Lower one instruction behavior into predicated OHLS state operations."""

    def __init__(
        self,
        block: Block,
        state: Mapping[str, StateHandle],
        fields: Mapping[str, LoweredValue],
        guard: LoweredValue,
        pc_name: str,
    ) -> None:
        self.block = block
        self.state = state
        self.fields = fields
        self.guard = guard
        self.pc_name = pc_name
        self.pc_written = False

    def lower_instruction(self, instruction: InstructionDef) -> None:
        """Lower an instruction body and stop at CoreDSL `return` if present."""

        if instruction.behavior is None:
            _raise(instruction, f"instruction '{instruction.name}' has no behavior")
        self.lower_statement(instruction.behavior)

    def lower_statement(self, stmt: Statement) -> bool:
        """Lower supported instruction statements; return True after `return`."""

        if isinstance(stmt, BlockStatement):
            for item in stmt.items:
                if not isinstance(item, Statement):
                    _raise(item, "local declarations inside instruction behavior are not supported in CPU lowering yet")
                if self.lower_statement(item):
                    return True
            return False
        if isinstance(stmt, ExprStatement):
            self.lower_expr(stmt.expr)
            return False
        if isinstance(stmt, ReturnStatement):
            if stmt.expr is not None:
                self.lower_expr(stmt.expr)
            return True
        unsupported = (
            IfStatement,
            WhileStatement,
            DoWhileStatement,
            ForStatement,
            SwitchStatement,
            BreakStatement,
            ContinueStatement,
            SpawnStatement,
        )
        if isinstance(stmt, unsupported):
            _raise(stmt, f"CPU lowering does not yet support instruction statement '{type(stmt).__name__}'")
        _raise(stmt, f"unsupported instruction statement '{type(stmt).__name__}'")

    def lower_expr(self, expr: Expr) -> LoweredValue:
        """Lower supported instruction behavior expressions."""

        if isinstance(expr, IntLiteralExpr):
            return _constant(self.block, expr.value, IntegerType(max(1, expr.width)))
        if isinstance(expr, BoolLiteralExpr):
            return _constant(self.block, 1 if expr.value else 0, i1)
        if isinstance(expr, CharLiteralExpr):
            return _constant(self.block, expr.value, IntegerType(8))
        if isinstance(expr, ReferenceExpr):
            return self.lower_reference(expr)
        if isinstance(expr, IndexExpr):
            return self.lower_index(expr)
        if isinstance(expr, AssignmentExpr):
            return self.lower_assignment(expr)
        if isinstance(expr, BinaryExpr):
            return self.lower_binary(expr.op, expr.lhs, expr.rhs, expr)
        if isinstance(expr, UnaryExpr):
            return self.lower_unary(expr)
        if isinstance(expr, ConditionalExpr):
            cond = _as_bool(self.block, self.lower_expr(expr.cond))
            lhs, rhs, signed = _match_values(self.block, self.lower_expr(expr.then_expr), self.lower_expr(expr.else_expr), expr)
            op = arith.SelectOp(cond.value, lhs.value, rhs.value)
            self.block.add_op(op)
            return LoweredValue(op.result, signed)
        if isinstance(expr, CastExpr):
            value = self.lower_expr(expr.operand)
            if expr.target_type is None:
                return LoweredValue(value.value, expr.signed)
            _raise(expr, "typed casts in instruction behavior are not supported in CPU lowering yet")
        if isinstance(expr, SliceExpr):
            return self.lower_slice(expr)
        unsupported = (FloatLiteralExpr, StringLiteralExpr, MemberExpr, CallExpr)
        if isinstance(expr, unsupported):
            _raise(expr, f"CPU lowering does not yet support expression '{type(expr).__name__}'")
        _raise(expr, f"unsupported instruction expression '{type(expr).__name__}'")

    def lower_reference(self, expr: ReferenceExpr) -> LoweredValue:
        """Lower a field or scalar architectural-state reference."""

        if expr.name in self.fields:
            return self.fields[expr.name]
        state = self.state.get(expr.name)
        if state is None:
            _raise(expr, f"unknown instruction symbol '{expr.name}'")
        if state.depth != 1:
            _raise(expr, f"state array '{expr.name}' must be indexed")
        return _load_state(self.block, state, _addr_const(self.block, 0), self.guard)

    def lower_index(self, expr: IndexExpr) -> LoweredValue:
        """Lower a register-file style state read."""

        if not isinstance(expr.base, ReferenceExpr):
            _raise(expr, "only direct state-array indexing is supported")
        state = self.state.get(expr.base.name)
        if state is None:
            _raise(expr.base, f"unknown state array '{expr.base.name}'")
        if state.depth <= 1:
            _raise(expr, f"scalar state '{state.name}' cannot be indexed")
        addr = _coerce(self.block, self.lower_expr(expr.index), ADDR_TYPE, False).value
        return _load_state(self.block, state, addr, self.guard)

    def lower_assignment(self, expr: AssignmentExpr) -> LoweredValue:
        """Lower scalar or indexed state assignment to a guarded OHLS store."""

        target = self.resolve_store_target(expr.lhs)
        value = self.lower_expr(expr.rhs)
        if expr.op != "=":
            current = _load_state(self.block, target.state, target.addr, self.guard)
            value = self.lower_binary(expr.op[:-1], _ValueExpr(current), expr.rhs, expr)
        value = _coerce(self.block, value, target.state.type, target.state.signed)
        _store_state(self.block, target.state, target.addr, value, self.guard)
        if target.state.name == self.pc_name:
            self.pc_written = True
        return value

    def resolve_store_target(self, lhs: Expr) -> StoreTarget:
        """Resolve a CoreDSL assignment left-hand side to state memory+address."""

        if isinstance(lhs, ReferenceExpr):
            state = self.state.get(lhs.name)
            if state is None:
                _raise(lhs, f"unknown assignable state '{lhs.name}'")
            if state.depth != 1:
                _raise(lhs, f"state array '{lhs.name}' must be indexed for assignment")
            return StoreTarget(state, _addr_const(self.block, 0))
        if isinstance(lhs, IndexExpr) and isinstance(lhs.base, ReferenceExpr):
            state = self.state.get(lhs.base.name)
            if state is None:
                _raise(lhs.base, f"unknown assignable state '{lhs.base.name}'")
            if state.depth <= 1:
                _raise(lhs, f"scalar state '{state.name}' cannot be indexed")
            addr = _coerce(self.block, self.lower_expr(lhs.index), ADDR_TYPE, False).value
            return StoreTarget(state, addr)
        _raise(lhs, "CPU lowering only supports assignment to scalar or indexed state")

    def lower_unary(self, expr: UnaryExpr) -> LoweredValue:
        """Lower pure integer unary operations."""

        value = self.lower_expr(expr.operand)
        if expr.op == "+":
            return value
        if expr.op == "-":
            return _sub(self.block, _constant(self.block, 0, value.value.type), value, value.signed)
        if expr.op == "~":
            return _xor(self.block, value, _constant(self.block, -1, value.value.type), value.signed)
        if expr.op == "!":
            return _cmp_zero(self.block, value, "eq")
        _raise(expr, f"CPU lowering does not yet support unary operator '{expr.op}'")

    def lower_binary(self, op_text: str, lhs_expr: Expr | _ValueExpr, rhs_expr: Expr, node: object) -> LoweredValue:
        """Lower supported integer binary operations."""

        lhs_value = lhs_expr.value if isinstance(lhs_expr, _ValueExpr) else self.lower_expr(lhs_expr)
        rhs_value = self.lower_expr(rhs_expr)
        return _lower_binary_op(self.block, op_text, lhs_value, rhs_value, node)

    def lower_slice(self, expr: SliceExpr) -> LoweredValue:
        """Lower constant bit slicing from an integer expression."""

        left = _const_expr(expr.left)
        right = _const_expr(expr.right) if expr.right is not None else left
        low = min(left, right)
        width = abs(left - right) + 1
        return _extract_bits(self.block, self.lower_expr(expr.base), low, width)


@dataclass(frozen=True)
class _ValueExpr:
    """Adapter that lets compound assignment reuse binary lowering."""

    value: LoweredValue


def _build_decode_dispatch(
    block: Block,
    instr: SSAValue,
    instr_type: IntegerType,
    instructions: Sequence[InstructionSpec],
    *,
    active_guard: LoweredValue | None = None,
) -> DecodeDispatch:
    """Build explicit typed decode flags for a flat switch-case dispatch.

    Role:
    Compute one `current_match` flag per instruction from its typed mask/match
    encoding, derive the per-body guard used to predicate the flattened case
    body, and accumulate an `any_match` flag over the raw decode result.

    Goal:
    Keep decode failure visible as a dedicated illegal-instruction predicate
    (`decode_miss`) instead of making individual non-selected instruction bodies
    responsible for trapping.  The optional `active_guard` gates dispatch after
    an earlier condition such as RV32I fetch success without changing the raw
    instruction match flags.
    """

    any_match: LoweredValue | None = None
    entries: list[DecodeDispatchEntry] = []
    for instruction in instructions:
        match_name = _symbol_part(instruction.instruction.name)
        current_match = _decode_predicate(block, instr, instruction)
        current_match.value.name_hint = f"{match_name}_match"
        if any_match is None:
            any_match = current_match
        else:
            any_match = _or_i1(block, any_match, current_match)
            any_match.value.name_hint = "any_decode_match"
        body_guard = current_match
        if active_guard is not None:
            body_guard = _and_i1(block, active_guard, current_match)
            body_guard.value.name_hint = f"{match_name}_selected"
        fields = _extract_fields(block, instr, instr_type, instruction)
        entries.append(DecodeDispatchEntry(instruction, current_match, body_guard, fields))

    if any_match is None:
        any_match = _constant(block, 0, i1)
        any_match.value.name_hint = "any_decode_match"
    decode_miss = _not_i1(block, any_match)
    if active_guard is not None:
        decode_miss = _and_i1(block, active_guard, decode_miss)
    decode_miss.value.name_hint = "decode_miss"
    return DecodeDispatch(tuple(entries), any_match, decode_miss)


def _decode_predicate(block: Block, instr: SSAValue, instruction: InstructionSpec) -> LoweredValue:
    """Emit a typed CoreDSL decode predicate for one instruction.

    Role:
    Convert the instruction's fixed mask/match encoding into one or more
    `coredsl.extract_match_any` predicates over contiguous fixed bit ranges.

    Goal:
    Give CoreDSL-specific simplification a semantic decode operation to merge
    before final OHLS legalization lowers the predicate back to `arith` ops.
    """

    ranges = _fixed_mask_ranges(instruction.encoding.mask)
    if not ranges:
        return _constant(block, 1, i1)

    predicate: LoweredValue | None = None
    for low, high in ranges:
        value = (instruction.encoding.match >> low) & ((1 << (high - low)) - 1)
        case = DecodeCaseAttr.get(value, [instruction.instruction.name])
        match = ExtractMatchAnyOp(instr, low, high, [case])
        block.add_op(match)
        part = LoweredValue(match.result, False)
        predicate = part if predicate is None else _and_i1(block, predicate, part)
    if predicate is None:
        return _constant(block, 1, i1)
    return predicate


def _fixed_mask_ranges(mask: int) -> tuple[tuple[int, int], ...]:
    """Return contiguous fixed-bit runs as MLIR-style `[low, high)` ranges.

    Role:
    Split arbitrary CoreDSL instruction fixed masks into exact contiguous ranges
    accepted by `coredsl.extract_match_any`.

    Goal:
    Preserve exact non-contiguous decode semantics by ANDing independent range
    membership predicates instead of falling back to opaque text or dropping bits.
    """

    ranges: list[tuple[int, int]] = []
    bit = 0
    while mask:
        if mask & 1:
            low = bit
            while mask & 1:
                bit += 1
                mask >>= 1
            ranges.append((low, bit))
            continue
        bit += 1
        mask >>= 1
    return tuple(ranges)


def _extract_fields(
    block: Block,
    instr: SSAValue,
    instr_type: IntegerType,
    instruction: InstructionSpec,
) -> dict[str, LoweredValue]:
    """Extract all named instruction fields from the fetched instruction word."""

    fields: dict[str, LoweredValue] = {}
    for field in instruction.encoding.fields:
        fields[field.name] = _extract_logical_field(block, LoweredValue(instr, False), field)
    return fields


def _extract_logical_field(block: Block, instr: LoweredValue, field: FieldSpec) -> LoweredValue:
    """Assemble one logical CoreDSL field from its physical instruction segments.

    RISC-V encodings split immediates across the instruction word.  The CoreDSL
    field declaration names logical bit positions, so extraction must concatenate
    physical segments in logical high-to-low order and leave any missing low bits
    as explicit zeros.  Simple contiguous fields naturally reduce to one extract.
    """

    chunks: list[SSAValue] = []
    next_high = field.width - 1
    for segment in sorted(field.segments, key=lambda item: item.logical_high, reverse=True):
        if next_high > segment.logical_high:
            chunks.append(_constant(block, 0, IntegerType(next_high - segment.logical_high)).value)
        piece = _extract_bits(block, instr, segment.instr_low, segment.width)
        chunks.append(piece.value)
        next_high = segment.logical_low - 1
    if next_high >= 0:
        chunks.append(_constant(block, 0, IntegerType(next_high + 1)).value)
    if len(chunks) == 1:
        return LoweredValue(chunks[0], False)
    concat = comb.ConcatOp(chunks, IntegerType(field.width))
    block.add_op(concat)
    return LoweredValue(concat.result, False)


def _extract_bits(block: Block, value: LoweredValue, low: int, width: int) -> LoweredValue:
    """Extract `width` bits starting at `low` using `comb.extract`."""

    if not isinstance(value.value.type, IntegerType):
        raise CoreDSLLoweringError("bit extraction requires an integer value")
    extract = comb.ExtractOp(value.value, IntegerAttr(low, i32), IntegerType(width))
    block.add_op(extract)
    return LoweredValue(extract.result, False)


def _load_state(
    block: Block,
    state: StateHandle,
    addr: SSAValue,
    guard: LoweredValue | None = None,
) -> LoweredValue:
    """Emit a typed read from architectural state storage.

    Role:
    Provide the single typed load builder used by both generic CoreDSL behavior
    lowering and the specialized RV32I CPU emitter.

    Goal:
    Preserve existing scratchpad loads in baseline mode while letting the
    array-by-value experiment represent the same read as `ohls.array.read` over
    loop-carried vector state.
    """

    if state.is_array_value:
        passthru = _constant(block, 0, state.type).value if guard is not None else None
        read = ArrayReadOp(
            state.require_value(),
            addr,
            state.type,
            guard=guard.value if guard is not None else None,
            passthru=passthru,
        )
        read.value.name_hint = f"{_symbol_part(state.name)}_read"
        block.add_op(read)
        state.pending_reads.append(read.value)
        return LoweredValue(read.value, state.signed)

    load = OhlsLoadOp(state.require_mem(), addr, guard.value if guard is not None else None, state.type, latency=1)
    block.add_op(load)
    return LoweredValue(load.value, state.signed)


def _store_state(block: Block, state: StateHandle, addr: SSAValue, value: LoweredValue, guard: LoweredValue) -> None:
    """Emit a guarded write to architectural state storage.

    Role:
    Provide the single typed store/update builder used by all CoreDSL CPU
    lowering paths.

    Goal:
    Preserve side-effecting scratchpad stores in baseline mode while modeling the
    same guarded write as a pure SSA vector update in array-by-value mode.  A
    preceding `ohls.array.sync` records WAR dependencies from reads that observed
    the previous state value.
    """

    if state.is_array_value:
        current = state.require_value()
        if state.pending_reads:
            sync = ArraySyncOp(current, list(state.pending_reads), result_type=current.type)
            sync.out.name_hint = _array_state_hint(state.name)
            block.add_op(sync)
            current = sync.out
            state.value = current
            state.pending_reads.clear()
        update = ArrayUpdateOp(current, addr, value.value, guard=guard.value, result_type=current.type)
        update.out.name_hint = _array_state_hint(state.name)
        block.add_op(update)
        state.value = update.out
        return

    store = OhlsStoreOp(state.require_mem(), addr, value.value, guard.value)
    block.add_op(store)


def _lower_binary_op(block: Block, op_text: str, lhs: LoweredValue, rhs: LoweredValue, node: object) -> LoweredValue:
    """Lower arithmetic, bitwise, logical, and comparison binary operators."""

    if op_text in {"&&", "||"}:
        lhs_b = _as_bool(block, lhs)
        rhs_b = _as_bool(block, rhs)
        return _and(block, lhs_b, rhs_b, False) if op_text == "&&" else _or_i1(block, lhs_b, rhs_b)
    lhs, rhs, signed = _match_values(block, lhs, rhs, node)
    if op_text in {"==", "!=", "<", "<=", ">", ">="}:
        pred = _comparison_predicate(op_text, signed)
        op = arith.CmpiOp(lhs.value, rhs.value, pred)
        block.add_op(op)
        return LoweredValue(op.result, False)
    if op_text == "+":
        return _add(block, lhs, rhs, signed)
    if op_text == "-":
        return _sub(block, lhs, rhs, signed)
    if op_text == "*":
        op = arith.MuliOp(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "/":
        op = (arith.DivSIOp if signed else arith.DivUIOp)(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "%":
        op = (arith.RemSIOp if signed else arith.RemUIOp)(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "&":
        op = arith.AndIOp(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "|":
        op = arith.OrIOp(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "^":
        op = arith.XOrIOp(lhs.value, rhs.value, lhs.value.type)
    elif op_text == "<<":
        op = arith.ShLIOp(lhs.value, rhs.value, lhs.value.type)
    elif op_text == ">>":
        op = (arith.ShRSIOp if signed else arith.ShRUIOp)(lhs.value, rhs.value, lhs.value.type)
    else:
        _raise(node, f"CPU lowering does not yet support binary operator '{op_text}'")
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _match_values(block: Block, lhs: LoweredValue, rhs: LoweredValue, node: object) -> tuple[LoweredValue, LoweredValue, bool | None]:
    """Coerce two integer values to a common operation type."""

    if not isinstance(lhs.value.type, IntegerType) or not isinstance(rhs.value.type, IntegerType):
        _raise(node, "CPU lowering currently supports only integer behavior values")
    signed = lhs.signed if lhs.signed is not None else rhs.signed
    width = max(lhs.value.type.width.data, rhs.value.type.width.data)
    target = IntegerType(width)
    return _coerce(block, lhs, target, signed), _coerce(block, rhs, target, signed), signed


def _coerce(block: Block, value: LoweredValue, target_type: Attribute, target_signed: bool | None) -> LoweredValue:
    """Coerce an integer value to the requested integer type."""

    if value.value.type == target_type:
        return LoweredValue(value.value, target_signed if target_signed is not None else value.signed)
    if not isinstance(value.value.type, IntegerType) or not isinstance(target_type, IntegerType):
        raise CoreDSLLoweringError(f"cannot coerce {value.value.type} to {target_type}")
    source_width = value.value.type.width.data
    target_width = target_type.width.data
    if source_width < target_width:
        op = arith.ExtSIOp(value.value, target_type) if value.signed else arith.ExtUIOp(value.value, target_type)
    else:
        op = arith.TruncIOp(value.value, target_type)
    block.add_op(op)
    return LoweredValue(op.result, target_signed if target_signed is not None else value.signed)


def _constant(block: Block, value: int, value_type: Attribute) -> LoweredValue:
    """Append an integer constant with the requested type."""

    if not isinstance(value_type, IntegerType):
        raise CoreDSLLoweringError(f"integer constant cannot target non-integer type {value_type}")
    op = arith.ConstantOp(IntegerAttr(value, value_type, truncate_bits=True), value_type)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _addr_const(block: Block, value: int) -> SSAValue:
    """Append an address-typed integer constant."""

    return _constant(block, value, ADDR_TYPE).value


def _add(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append integer add."""

    op = arith.AddiOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _sub(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append integer subtract."""

    op = arith.SubiOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _and(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append integer bitwise and."""

    op = arith.AndIOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _or(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append integer bitwise or."""

    op = arith.OrIOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _xor(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append integer bitwise xor."""

    op = arith.XOrIOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _shrui(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append logical right shift."""

    op = arith.ShRUIOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _shli(block: Block, lhs: LoweredValue, rhs: LoweredValue, signed: bool | None) -> LoweredValue:
    """Append logical left shift."""

    op = arith.ShLIOp(lhs.value, rhs.value, lhs.value.type)
    block.add_op(op)
    return LoweredValue(op.result, signed)


def _or_i1(block: Block, lhs: LoweredValue, rhs: LoweredValue) -> LoweredValue:
    """Append boolean OR over i1 values."""

    op = arith.OrIOp(lhs.value, rhs.value, i1)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _xor_i1(block: Block, lhs: LoweredValue, rhs: LoweredValue) -> LoweredValue:
    """Append boolean XOR over i1 values."""

    op = arith.XOrIOp(lhs.value, rhs.value, i1)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _as_bool(block: Block, value: LoweredValue) -> LoweredValue:
    """Convert integer truth semantics to i1."""

    if value.value.type == i1:
        return LoweredValue(value.value, False)
    return _cmp_zero(block, value, "ne")


def _cmp_zero(block: Block, value: LoweredValue, predicate: str) -> LoweredValue:
    """Compare an integer value against zero."""

    zero = _constant(block, 0, value.value.type)
    op = arith.CmpiOp(value.value, zero.value, predicate)
    block.add_op(op)
    return LoweredValue(op.result, False)


def _comparison_predicate(op_text: str, signed: bool | None) -> str:
    """Map CoreDSL comparison operator to `arith.cmpi` predicate."""

    if op_text == "==":
        return "eq"
    if op_text == "!=":
        return "ne"
    prefix = "s" if signed else "u"
    return {"<": f"{prefix}lt", "<=": f"{prefix}le", ">": f"{prefix}gt", ">=": f"{prefix}ge"}[op_text]


def _const_expr(expr: Expr) -> int:
    """Evaluate integer constants used by bit-slice bounds."""

    if isinstance(expr, IntLiteralExpr):
        return expr.value
    if isinstance(expr, BoolLiteralExpr):
        return 1 if expr.value else 0
    _raise(expr, "bit-slice bounds must be integer constants")


def _symbol_part(value: str) -> str:
    """Convert a CoreDSL name to an OHLS-safe symbol component."""

    chars = [char if char.isalnum() or char == "_" else "_" for char in value]
    return "_".join("".join(chars).split()) or "unnamed"


def _array_state_hint(name: str) -> str:
    """Return a stable SSA name hint for one CoreDSL array-value state.

    Role:
    Attach source-state identity to vector SSA values so later typed passes, such
    as array-value-to-memory lowering, can recover memory resource metadata from
    xDSL value hints rather than from printed MLIR text.

    Goal:
    Keep aliases simple: the `abv_` prefix is intentionally recognized by the
    existing mutable-memory lowering pass and maps back to the original state
    name.
    """

    return f"abv_{_symbol_part(name)}"


def _raise(node: object, message: str) -> None:
    """Raise a source-located CPU lowering diagnostic."""

    span = getattr(node, "span", None)
    if span is None:
        raise CoreDSLLoweringError(message)
    path = f"{span.path}:" if span.path is not None else ""
    raise CoreDSLLoweringError(f"{path}{span.line}:{span.column}: {message}")


__all__ = [
    "lower_iss_model_to_ohls_cpu_task",
    "lower_source_to_ohls_cpu_module",
]
