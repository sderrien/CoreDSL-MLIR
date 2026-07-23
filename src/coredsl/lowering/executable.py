"""Executable CoreDSL MLIR lowering.

Role:
Lower the typed CoreDSL AST/model into an inspectable CoreDSL-container MLIR
module whose instruction behavior regions contain executable xDSL operations
instead of recursive CoreDSL expression attributes.

Goal:
Bridge the gap between the structural `coredsl` dialect dump and the OHLS ISS
lowering: instruction bodies keep the CoreDSL ISA/instruction nesting, while
expressions, variable accesses, architectural-state accesses, and structured
control flow are represented with typed `arith`, `memref`, `func`, and `scf`
operations.  `cf` remains available only for source constructs whose semantics
cannot be represented structurally yet.  The lowering is deliberately strict:
unsupported CoreDSL constructs produce a source-located diagnostic rather than
being skipped or converted from text.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from math import prod
from pathlib import Path
import sys
from typing import Mapping, Sequence

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.dialects import arith, comb, func, memref, scf, vector
from xdsl.dialects.builtin import (
    DenseArrayBase,
    DenseIntOrFPElementsAttr,
    IndexType,
    IntegerAttr,
    IntegerType,
    MemRefType,
    ModuleOp,
    StringAttr,
    TensorType,
    UnitAttr,
    VectorType,
    i1,
    i32,
    i64,
)
from xdsl.ir import Attribute, Block, Operation, Region, SSAValue
from xdsl.traits import IsTerminator

from coredsl.parser.ast import (
    AssignmentExpr,
    BinaryExpr,
    BlockItem,
    BlockStatement,
    BoolLiteralExpr,
    BreakStatement,
    CallExpr,
    CastExpr,
    CharLiteralExpr,
    Declaration,
    Declarator,
    Expr,
    ExprStatement,
    FunctionDef,
    IfStatement,
    IndexExpr,
    InstructionDef,
    IntLiteralExpr,
    ReferenceExpr,
    ReturnStatement,
    SliceExpr,
    SourceFile,
    Statement,
    SwitchGroup,
    SwitchLabel,
    SwitchStatement,
    TypeSpec,
    UnaryExpr,
)

from coredsl.ir.dialect import ExecutableInstructionOp, ExecutableYieldOp, ImportOp, IsaOp, ProgramOp, SectionOp, StateReadOp, StateUpdateOp
from coredsl.model.iss_model import InstructionSpec, IssModel, StateSpec, build_iss_model, with_state_depth_overrides
from .structural import _lower_attribute, _lower_encoding
from .semantic import (
    CoreDSLLoweringError,
    FunctionSignature,
    LoweredValue,
    SymbolBinding,
    _FunctionBodyLowerer,
)


@dataclass(frozen=True)
class StateGlobal:
    """Typed SSA state metadata used for one CoreDSL state object.

    Role:
    Keep the source state object and the SSA value type together so instruction
    bodies can bind state references without relying on printed MLIR names.

    Goal:
    Make architectural-state access explicit and typed through
    `coredsl.state.read/update` while preserving the declared state shape,
    including very large memories such as RV32I `MEM`.
    """

    state: StateSpec
    type: Attribute

    @property
    def is_array(self) -> bool:
        """Return whether this state is represented as an SSA array value."""

        return isinstance(self.type, VectorType)


@dataclass
class StateValueBinding(SymbolBinding):
    """Current executable binding for one value-semantic state object.

    Role:
    Extend the generic semantic symbol binding with read-dependency tracking for
    CoreDSL architectural state represented as SSA values.

    Goal:
    Let reads emit `coredsl.state.read` and writes emit `coredsl.state.update`;
    array state uses an explicit index, while scalar state does not.
    """

    pending_reads: list[SSAValue] = field(default_factory=list)


BUILTIN_CALL_SIGNATURES: Mapping[str, FunctionSignature] = {
    "raise": FunctionSignature((i32, i32), (False, False), (), None),
    "leave": FunctionSignature((i32,), (False,), (), None),
    "wait": FunctionSignature((i32,), (False,), (), None),
}


def lower_source_to_executable_coredsl_module(
    source: SourceFile,
    *,
    isa_name: str | None = None,
    state_depth_overrides: Mapping[str, int] | None = None,
) -> ModuleOp:
    """Lower a CoreDSL source file to executable CoreDSL MLIR.

    Role:
    Build the typed ISS model, bind every architectural state object as an SSA
    value, and lower each instruction behavior into a `coredsl.exec_instruction`
    body containing executable operations.

    Goal:
    Provide an AST-derived CoreDSL MLIR artifact whose executable bodies are free
    of `coredsl.expr_stmt` operations and `#coredsl.expr` attributes while still
    retaining the CoreDSL ISA/instruction structure for inspection.
    """

    model = with_state_depth_overrides(build_iss_model(source, isa_name=isa_name), state_depth_overrides)
    state_globals = tuple(_lower_state_global(state) for state in model.state)
    state_global_by_name = {global_state.state.name: global_state for global_state in state_globals}
    inline_functions = _collect_inline_functions(model)
    used_builtins: dict[str, FunctionSignature] = {}

    instruction_ops = [
        _lower_instruction(model, instruction, state_global_by_name, inline_functions, used_builtins)
        for instruction in model.instructions
    ]
    arch_section = SectionOp(kind="architectural_state", attrs=[], body=_region_from_ops())
    instruction_section = SectionOp(kind="instructions", attrs=[], body=_region_from_ops(instruction_ops))
    isa_op = IsaOp(
        kind=model.isa.kind,
        isa_name=model.isa.name,
        related=model.isa.related,
        body=_region_from_ops([arch_section, instruction_section]),
    )
    program = ProgramOp(_region_from_ops([*(_lower_import(uri) for uri in source.imports), isa_op]))

    extern_ops = [_lower_builtin_external(name, used_builtins[name]) for name in sorted(used_builtins)]
    return ModuleOp([*extern_ops, program])


def _region_from_ops(ops: Sequence[Operation] = ()) -> Region:
    """Create a single-block CoreDSL container region.

    Role:
    Share the no-terminator region construction used by structural CoreDSL ops.

    Goal:
    Keep ISA and section containers simple while instruction bodies use explicit
    executable regions when behavior contains control flow.
    """

    return Region(Block(list(ops)))


def _lower_import(import_decl: object) -> ImportOp:
    """Lower one source import into the executable CoreDSL container.

    Role:
    Preserve imported source provenance in the executable artifact without using
    import text for semantic recovery.

    Goal:
    Let the executable dump retain the same top-level model context as the
    structural CoreDSL dump.
    """

    uri = getattr(import_decl, "uri", None)
    if not isinstance(uri, str):
        raise CoreDSLLoweringError("expected a typed CoreDSL import declaration")
    return ImportOp(uri)


def _lower_state_global(state: StateSpec) -> StateGlobal:
    """Build the typed symbol metadata for one architectural-state object.

    Role:
    Convert scalar state to its declared scalar type and one-dimensional state to
    declared rank-1 vectors, without applying manifest memory-depth overrides.

    Goal:
    The executable CoreDSL MLIR reflects the CoreDSL model's declared state shape;
    large memories are represented by vector type, not by dense zero initializers.
    """

    shape = _state_shape(state)
    state_type: Attribute = VectorType(state.type, shape) if shape else state.type
    return StateGlobal(state=state, type=state_type)


def _collect_inline_functions(model: IssModel) -> dict[str, FunctionDef]:
    """Return non-extern CoreDSL functions available for executable inlining.

    Role:
    Inspect the flattened ISA sections so derived ISA function definitions can
    override inherited extern declarations such as the RV32I runtime helpers.

    Goal:
    Inline helper behavior from typed CoreDSL AST bodies instead of leaving opaque
    `func.call` operations in executable and structured ISS artifacts.
    """

    functions: dict[str, FunctionDef] = {}
    for section in model.isa.sections:
        if section.kind != "functions":
            continue
        for item in section.items:
            if not isinstance(item, FunctionDef) or item.extern or item.body is None:
                continue
            functions[item.name] = item
    return functions


def _lower_builtin_external(name: str, signature: FunctionSignature) -> func.FuncOp:
    """Emit one external declaration for a CoreDSL built-in behavior call.

    Role:
    Give `func.call` operations a typed symbol declaration for side-effecting
    CoreDSL runtime operations such as `raise`, `leave`, and `wait`.

    Goal:
    Preserve these calls as explicit side effects instead of deleting them or
    encoding them as opaque expression attributes.
    """

    return func.FuncOp.external(name, signature.inputs, signature.outputs)


def _lower_instruction(
    model: IssModel,
    instruction: InstructionSpec,
    state_globals: Mapping[str, StateGlobal],
    inline_functions: Mapping[str, FunctionDef],
    used_builtins: dict[str, FunctionSignature],
) -> ExecutableInstructionOp:
    """Lower one typed instruction behavior into an executable CoreDSL op.

    Role:
    Create one entry block argument per decoded field and lower the behavior AST
    into executable operations inside a `coredsl.exec_instruction` region.

    Goal:
    Retain CoreDSL instruction metadata while making behavior semantics visible
    through typed xDSL operations and structured control-flow ops.
    """

    behavior = instruction.instruction.behavior
    if behavior is None:
        _raise(instruction.instruction, f"instruction '{instruction.instruction.name}' has no behavior")
    field_types = tuple(IntegerType(max(1, field.width)) for field in instruction.encoding.fields)
    value_states = tuple(state_globals.values())
    entry = Block(arg_types=[*field_types, *(state.type for state in value_states)])
    lowerer = _ExecutableInstructionLowerer(
        entry,
        constants=model.constants,
        state_globals=state_globals,
        pc_name=model.pc_name,
        inline_functions=inline_functions,
        used_builtins=used_builtins,
    )
    lowerer.bind_state_globals(instruction.instruction, entry.args[len(field_types) :])
    for arg, field, field_type in zip(entry.args[: len(field_types)], instruction.encoding.fields, field_types, strict=True):
        lowerer.bind_value(field.name, arg, field_type, False, instruction.instruction)
    lowerer.lower_statement(behavior)
    lowerer.finish(instruction.instruction)
    return ExecutableInstructionOp(
        instruction_name=instruction.instruction.name,
        attrs=[_lower_attribute(attr) for attr in instruction.instruction.attributes],
        encoding=[_lower_encoding(entry) for entry in instruction.instruction.encoding],
        mnemonic=instruction.instruction.mnemonic,
        assembly=instruction.instruction.assembly,
        body=Region(lowerer.blocks),
    )


class _ExecutableInstructionLowerer(_FunctionBodyLowerer):
    """Stateful lowerer for one executable instruction body.

    Role:
    Reuse typed expression lowering from semantic lowering,
    but bind CoreDSL instruction fields and architectural state instead of plain
    function parameters.

    Goal:
    Keep the executable CoreDSL lowering small and consistent with existing
    `arith`/`memref` behavior while adding structured `scf` control flow and the
    ISA-specific lvalue forms needed by RV32I instruction bodies.
    """

    def __init__(
        self,
        block: Block,
        *,
        constants: Mapping[str, int],
        state_globals: Mapping[str, StateGlobal],
        pc_name: str,
        inline_functions: Mapping[str, FunctionDef],
        used_builtins: dict[str, FunctionSignature],
    ) -> None:
        super().__init__(block, signatures={}, return_types=(), return_signed=None)
        self.constants = constants
        self.state_globals = state_globals
        self.pc_name = pc_name
        self.inline_functions = inline_functions
        self.used_builtins = used_builtins
        self.state_value_names = tuple(state_globals)
        self.pc_written = self._bool_constant(False)

    def bind_state_globals(self, node: object, state_args: Sequence[SSAValue]) -> None:
        """Bind architectural-state objects to SSA values.

        Role:
        Make scalar and array state references available through entry block SSA
        arguments before structured behavior regions are created.

        Goal:
        Ensure all state values dominate branch bodies and are represented by
        typed SSA values rather than by names recovered from text.
        """

        if len(state_args) != len(self.state_value_names):
            _raise(node, "internal executable lowering error: state argument arity mismatch")
        state_arg_by_name = dict(zip(self.state_value_names, state_args, strict=True))
        for state_global in self.state_globals.values():
            state = state_global.state
            if state.name in self.symbols:
                _raise(node, f"duplicate CoreDSL symbol '{state.name}'")
            state_value = state_arg_by_name[state.name]
            state_value.name_hint = _array_state_hint(state.name) if state_global.is_array else _symbol_part(state.name)
            if state_value.type != state_global.type:
                _raise(node, f"state '{state.name}' block argument type mismatch")
            self.symbols[state.name] = StateValueBinding(
                type=state.type,
                signed=state.signed,
                value=state_value,
                initialized=True,
            )

    def clone_symbols(self, symbols: dict[str, SymbolBinding]) -> dict[str, SymbolBinding]:
        """Clone local symbol metadata, preserving value-semantic state bindings.

        Role:
        Build branch-local symbol tables for SCF regions without losing the
        current vector SSA value or pending read dependencies for array state.

        Goal:
        Keep structured branch lowering typed and side-effect-free for arrays.
        """

        cloned: dict[str, SymbolBinding] = {}
        for name, binding in symbols.items():
            if isinstance(binding, StateValueBinding):
                cloned[name] = StateValueBinding(
                    type=binding.type,
                    signed=binding.signed,
                    value=binding.value,
                    ref=None,
                    initialized=binding.initialized,
                    pending_reads=list(binding.pending_reads),
                )
                continue
            cloned[name] = SymbolBinding(
                type=binding.type,
                signed=binding.signed,
                value=binding.value,
                ref=binding.ref,
                initialized=binding.initialized,
            )
        return cloned

    def current_state_values(self, symbols: dict[str, SymbolBinding] | None = None) -> list[SSAValue]:
        """Return current state SSA values in deterministic state order."""

        source = self.symbols if symbols is None else symbols
        values: list[SSAValue] = []
        for name in self.state_value_names:
            binding = source[name]
            if not isinstance(binding, StateValueBinding) or binding.value is None:
                raise CoreDSLLoweringError(f"state '{name}' has no current SSA value")
            values.append(binding.value)
        return values

    def state_result_types(self) -> list[Attribute]:
        """Return SCF result types used to thread state and PC-write status."""

        return [value.type for value in self.current_state_values()] + [i1]

    def current_thread_values(self, symbols: dict[str, SymbolBinding] | None = None, pc_written: SSAValue | None = None) -> list[SSAValue]:
        """Return current architectural state values plus the PC-write flag."""

        return [*self.current_state_values(symbols), self.pc_written if pc_written is None else pc_written]

    def _bool_constant(self, value: bool) -> SSAValue:
        """Append one i1 constant and return its SSA value."""

        op = arith.ConstantOp.from_int_and_width(1 if value else 0, 1)
        self.append(op)
        return op.result

    def install_state_results(self, results: Sequence[SSAValue]) -> None:
        """Update outer state bindings and PC-write status from SCF results."""

        if len(results) != len(self.state_value_names) + 1:
            raise CoreDSLLoweringError("internal executable lowering error: state result arity mismatch")
        state_results = results[:-1]
        for name, result in zip(self.state_value_names, state_results, strict=True):
            binding = self.symbols[name]
            if not isinstance(binding, StateValueBinding):
                raise CoreDSLLoweringError(f"symbol '{name}' is not value-semantic state")
            result.name_hint = _array_state_hint(name) if isinstance(result.type, VectorType) else _symbol_part(name)
            binding.value = result
            binding.pending_reads.clear()
        self.pc_written = results[-1]
        self.pc_written.name_hint = "pc_written"

    def lower_block_items(self, items: Sequence[BlockItem]) -> None:
        """Lower instruction block declarations and statements in source order.

        Role:
        Keep local declarations as explicit `memref.alloca` storage while using
        structured SCF machinery for statements.

        Goal:
        Preserve CoreDSL execution order without needing expression statements or
        expression attributes in the generated CoreDSL dialect body.
        """

        super().lower_block_items(items)

    def lower_statement(self, stmt: Statement) -> None:
        """Lower one instruction statement into executable operations.

        Role:
        Handle CoreDSL expression-statement calls as side-effecting `func.call`
        operations and reject CoreDSL returns inside instruction behaviors.

        Goal:
        Avoid emitting `func.return`, whose verifier requires a `func.func`
        parent, inside `coredsl.exec_instruction` regions.
        """

        if isinstance(stmt, ExprStatement) and isinstance(stmt.expr, CallExpr):
            self.lower_call_statement(stmt.expr)
            return
        if isinstance(stmt, ReturnStatement):
            _raise(stmt, "executable instruction lowering does not support return statements")
        super().lower_statement(stmt)

    def lower_if(self, stmt: IfStatement) -> None:
        """Lower a CoreDSL if/else chain to structured `scf.if`.

        Role:
        Prefer structured SCF control flow for statement-level conditionals.  The
        inherited expression lowering already maps value-level ternary
        conditionals to `arith.select`, so this method is only for side-effecting
        statement bodies.

        Goal:
        Avoid `cf.cond_br` for structured CoreDSL `if` statements while preserving
        memref-backed local/state side effects and conservative local
        initialization tracking.
        """

        self.lower_structured_if(stmt.branches, stmt.else_stmt, stmt)

    def lower_structured_if(self, branches: Sequence[tuple[Expr, Statement]], else_stmt: Statement | None, node: object) -> None:
        """Lower one if/else-if/else chain recursively as nested `scf.if` ops.

        Role:
        Convert CoreDSL else-if chains into nested `scf.if` operations in the
        false region of the previous branch.

        Goal:
        Preserve source control-flow structure without creating raw CFG blocks
        unless a future unsupported construct has to fall back to `cf` lowering.
        """

        if not branches:
            if else_stmt is not None:
                self.lower_statement(else_stmt)
            return

        cond_expr, then_stmt = branches[0]
        cond = self.as_bool(self.lower_expr(cond_expr), node)
        before_initialized = {name: binding.initialized for name, binding in self.symbols.items()}
        saved_symbols = self.symbols

        then_region, then_initialized = self.lower_scf_statement_region(then_stmt, saved_symbols, node)
        if len(branches) > 1:
            nested_else = IfStatement(getattr(node, "span"), list(branches[1:]), else_stmt)
            else_region, else_initialized = self.lower_scf_statement_region(nested_else, saved_symbols, node)
        elif else_stmt is not None:
            else_region, else_initialized = self.lower_scf_statement_region(else_stmt, saved_symbols, node)
        else:
            else_region = None
            else_initialized = dict(before_initialized)

        self.symbols = saved_symbols
        if_op = scf.IfOp(cond.value, self.state_result_types(), then_region, else_region)
        self.append(if_op)
        self.install_state_results(list(if_op.results))
        self.merge_structured_initialization(before_initialized, [then_initialized, else_initialized])
        self.has_return = False

    def lower_switch(self, stmt: SwitchStatement) -> None:
        """Lower a CoreDSL switch to `scf.index_switch` when it is structured.

        Role:
        Prefer SCF for switch statements that do not rely on C-style fallthrough.
        Fallthrough switches are the case where the structured SCF operation
        cannot represent the source semantics directly, so the inherited `cf`
        switch lowering remains the last-resort path.

        Goal:
        Use `scf.index_switch` whenever it is semantics-preserving and keep the
        `cf.switch` fallback explicit for unstructured fallthrough behavior.
        """

        if not self.switch_is_scf_structured(stmt):
            super().lower_switch(stmt)
            return

        selector = self.as_index(self.lower_expr(stmt.cond), stmt.cond)
        before_initialized = {name: binding.initialized for name, binding in self.symbols.items()}
        saved_symbols = self.symbols
        case_values: list[int] = []
        case_regions: list[Region] = []
        case_initialization: list[dict[str, bool]] = []
        default_region: Region | None = None
        default_initialization: dict[str, bool] | None = None

        for group in stmt.groups:
            body = self.switch_group_without_final_break(group)
            labels = group.labels
            if any(label.kind == "default" for label in labels):
                default_region, default_initialization = self.lower_scf_statement_list_region(body, saved_symbols, stmt)
            for label in labels:
                if label.kind == "default":
                    continue
                value = self.constant_switch_case_value(label)
                if value in case_values:
                    _raise(label, f"duplicate switch case value {value}")
                region, initialized = self.lower_scf_statement_list_region(body, saved_symbols, stmt)
                case_values.append(value)
                case_regions.append(region)
                case_initialization.append(initialized)

        if default_region is None:
            default_region, default_initialization = self.empty_scf_region(saved_symbols)

        self.symbols = saved_symbols
        self.append(
            switch_op := scf.IndexSwitchOp(
                selector,
                DenseArrayBase.from_list(i64, case_values),
                default_region,
                case_regions,
                self.state_result_types(),
            )
        )
        self.install_state_results(list(switch_op.results))
        assert default_initialization is not None
        self.merge_structured_initialization(before_initialized, [*case_initialization, default_initialization])
        self.has_return = False

    def lower_scf_statement_region(self, stmt: Statement, saved_symbols: dict[str, SymbolBinding], node: object) -> tuple[Region, dict[str, bool]]:
        """Lower one statement into a single-block SCF region.

        Role:
        Temporarily redirect emission into a detached block owned by an SCF op,
        then restore the surrounding instruction-body state.

        Goal:
        Reuse the same typed expression and side-effect lowering inside SCF
        regions without adding those blocks to the outer executable instruction
        region block list.
        """

        return self.lower_scf_block_items_region(_statement_items(stmt), saved_symbols, node)

    def lower_scf_statement_list_region(self, statements: Sequence[Statement], saved_symbols: dict[str, SymbolBinding], node: object) -> tuple[Region, dict[str, bool]]:
        """Lower a switch-group statement list into one SCF region."""

        return self.lower_scf_block_items_region(list(statements), saved_symbols, node)

    def lower_scf_block_items_region(self, items: Sequence[BlockItem], saved_symbols: dict[str, SymbolBinding], node: object) -> tuple[Region, dict[str, bool]]:
        """Lower block items into one single-block SCF region and append yield.

        Role:
        Provide the common region-building path for `scf.if` branches and
        `scf.index_switch` cases.

        Goal:
        Keep SCF regions verifier-valid while preserving conservative local
        initialization metadata for symbols visible outside the region.
        """

        saved_block = self.block
        saved_has_return = self.has_return
        saved_current_symbols = self.symbols
        saved_pc_written = self.pc_written
        block = Block()
        self.block = block
        self.has_return = False
        self.symbols = self.clone_symbols(saved_symbols)
        self.pc_written = saved_pc_written
        for item in items:
            if isinstance(item, Declaration):
                self.lower_declaration(item)
            else:
                self.lower_statement(item)
            if self.has_return:
                _raise(item, "structured SCF lowering does not support branch-local unstructured control transfer yet")
        if block.last_op is None or not block.last_op.has_trait(IsTerminator):
            block.add_op(scf.YieldOp(*self.current_thread_values()))
        elif not isinstance(block.last_op, scf.YieldOp):
            _raise(node, f"structured SCF region ended with unsupported terminator '{block.last_op.name}'")
        initialized = {name: binding.initialized for name, binding in self.symbols.items() if name in saved_symbols}
        self.block = saved_block
        self.has_return = saved_has_return
        self.symbols = saved_current_symbols
        self.pc_written = saved_pc_written
        return Region(block), initialized

    def empty_scf_region(self, saved_symbols: dict[str, SymbolBinding]) -> tuple[Region, dict[str, bool]]:
        """Create an empty SCF region that yields immediately."""

        block = Block()
        block.add_op(scf.YieldOp(*self.current_thread_values(saved_symbols)))
        return Region(block), {name: binding.initialized for name, binding in saved_symbols.items()}

    def merge_structured_initialization(self, before_initialized: dict[str, bool], branch_states: Sequence[dict[str, bool]]) -> None:
        """Merge definite-initialization state after a structured SCF op.

        Role:
        Account for memref-backed locals that may be initialized on all structured
        control-flow paths.

        Goal:
        Preserve existing use-before-initialization diagnostics after replacing
        CFG branch blocks with structured SCF regions.
        """

        for name, was_initialized in before_initialized.items():
            binding = self.symbols[name]
            binding.initialized = was_initialized or all(state.get(name, was_initialized) for state in branch_states)

    def switch_is_scf_structured(self, stmt: SwitchStatement) -> bool:
        """Return whether a switch can be represented by `scf.index_switch`.

        Role:
        Accept only switch groups whose fallthrough behavior is equivalent to a
        single selected region: every non-final group must end with a plain
        `break`, and no group may contain another break in the region body.

        Goal:
        Preserve CoreDSL switch semantics and use `cf.switch` only when C-style
        fallthrough requires unstructured CFG.
        """

        if not stmt.groups:
            return True
        for index, group in enumerate(stmt.groups):
            has_trailing_break = bool(group.statements and isinstance(group.statements[-1], BreakStatement))
            if index + 1 < len(stmt.groups) and not has_trailing_break:
                return False
            body = group.statements[:-1] if has_trailing_break else group.statements
            if any(isinstance(statement, BreakStatement) for statement in body):
                return False
        return True

    def switch_group_without_final_break(self, group: SwitchGroup) -> Sequence[Statement]:
        """Return switch group statements with a structured trailing break removed."""

        if group.statements and isinstance(group.statements[-1], BreakStatement):
            return group.statements[:-1]
        return group.statements

    def constant_switch_case_value(self, label: SwitchLabel) -> int:
        """Evaluate one typed switch case label value."""

        if label.value is None:
            _raise(label, "case label is missing its value")
        return _constant_int_expr(label.value, self.constants)

    def lower_declaration(self, decl: Declaration) -> None:
        """Lower one local scalar declaration to stack-like memref storage.

        Role:
        Support CoreDSL integer widths that reference ISA constants such as
        `XLEN`, then reuse the existing declarator lowering for local storage.

        Goal:
        Keep locals explicit and easy to simplify later with mem2reg-style
        passes while preserving the typed CoreDSL width semantics.
        """

        if decl.storage:
            _raise(decl, f"executable instruction lowering does not support declaration storage {decl.storage!r}")
        value_type, signed = _lower_type_with_constants(decl.type_spec, self.constants)
        assert value_type is not None
        for declarator in decl.declarators:
            self.lower_declarator(declarator, value_type, signed)

    def lower_declarator(self, declarator: Declarator, value_type: Attribute, signed: bool | None) -> None:
        """Lower one scalar local declarator.

        Role:
        Bind initialized scalar locals directly to SSA values, while preserving
        the inherited memref-backed fallback for declarations that still need
        assignable storage.

        Goal:
        Avoid generating stack slots for simple CoreDSL temporaries such as RV32I
        `load_address` and `res`; keep unsupported local storage forms explicit
        instead of silently turning them into malformed or partial memory accesses.
        """

        if declarator.name in self.symbols:
            _raise(declarator, f"duplicate CoreDSL symbol '{declarator.name}'")
        if declarator.dimensions:
            _raise(declarator, "array declarators require an explicit local aggregate ABI")
        if declarator.initializer is None:
            super().lower_declarator(declarator, value_type, signed)
            return
        value = self.lower_initializer(declarator.initializer)
        value = self.coerce(value, value_type, signed, declarator)
        self.symbols[declarator.name] = SymbolBinding(value_type, signed, value=value.value, initialized=True)

    def lower_expr(self, expr: Expr) -> LoweredValue:
        """Lower one instruction expression to an SSA value.

        Role:
        Extend the generic semantic expression lowering with CoreDSL indexed
        state reads such as `X[rd]` and `MEM[address]`.

        Goal:
        Represent register-file and memory reads as typed `memref.load`
        operations instead of opaque expression attributes.
        """

        if isinstance(expr, IndexExpr):
            return self.lower_index_expr(expr)
        if isinstance(expr, SliceExpr):
            return self.lower_slice_expr(expr)
        return super().lower_expr(expr)

    def lower_reference(self, expr: ReferenceExpr) -> LoweredValue:
        """Lower a local, field, state-scalar, or constant reference.

        Role:
        Resolve names through the typed instruction symbol table first, then
        through the typed ISA constant table.

        Goal:
        Bind fields and state through SSA/memref values while still allowing
        CoreDSL constants such as `XLEN` and trap cause codes in expressions.
        """

        binding = self.symbols.get(expr.name)
        if binding is not None:
            if isinstance(binding, StateValueBinding):
                if isinstance(binding.value.type, VectorType):
                    _raise(expr, f"array state '{expr.name}' must be accessed with an index")
                read = StateReadOp(binding.value, binding.type)
                read.value.name_hint = f"{_symbol_part(expr.name)}_read"
                self.append(read)
                binding.pending_reads.append(read.value)
                return LoweredValue(read.value, binding.signed)
            if binding.value is not None:
                return LoweredValue(binding.value, binding.signed)
            if binding.ref is None:
                _raise(expr, f"CoreDSL symbol '{expr.name}' has no value or storage")
            if _memref_rank(binding.ref) != 0:
                _raise(expr, f"array state '{expr.name}' must be accessed with an index")
            if not binding.initialized:
                _raise(expr, f"CoreDSL symbol '{expr.name}' is used before initialization")
            load = memref.LoadOp.get(binding.ref, [])
            self.append(load)
            return LoweredValue(load.res, binding.signed)
        if expr.name in self.constants:
            return self.constant_int(self.constants[expr.name], expr)
        _raise(expr, f"unknown CoreDSL symbol '{expr.name}'")

    def lower_index_expr(self, expr: IndexExpr) -> LoweredValue:
        """Lower an indexed CoreDSL lvalue in rvalue context.

        Role:
        Convert integer CoreDSL indices to MLIR `index` values and load the
        selected element from a rank-1 memref.

        Goal:
        Make array state reads directly visible as typed `memref.load` operations.
        """

        array_lvalue = self.lower_array_lvalue(expr)
        if array_lvalue is not None:
            binding, index, value_type, signed = array_lvalue
            read = StateReadOp(binding.value, value_type, index=index)
            read.value.name_hint = f"{_symbol_part(expr.base.name if isinstance(expr.base, ReferenceExpr) else 'array')}_read"
            self.append(read)
            binding.pending_reads.append(read.value)
            return LoweredValue(read.value, signed)

        ref, indices, value_type, signed = self.lower_lvalue(expr)
        load = memref.LoadOp.get(ref, indices)
        self.append(load)
        return LoweredValue(load.res, signed)

    def lower_assignment(self, expr: AssignmentExpr) -> LoweredValue:
        """Lower assignment to local/state scalar or indexed state storage.

        Role:
        Support both `PC = ...` and `X[rd] = ...` style writes with typed memref
        stores, including compound integer assignments through the inherited
        binary lowering.

        Goal:
        Preserve CoreDSL side effects as explicit memory writes rather than
        opaque assignment expression attributes.
        """

        if isinstance(expr.lhs, SliceExpr):
            return self.lower_array_slice_assignment(expr)

        array_lvalue = self.lower_array_lvalue(expr.lhs)
        if array_lvalue is not None:
            binding, index, value_type, signed = array_lvalue
            if expr.op == "=":
                value = self.lower_expr(expr.rhs)
            else:
                value = self.lower_binary(expr.op[:-1], expr.lhs, expr.rhs, expr)
            if self.try_update_vector_array_lvalue(binding, index, value.value, expr):
                self.mark_lvalue_initialized(expr.lhs)
                return value
            value = self.coerce(value, value_type, signed, expr)
            self.update_array_lvalue(binding, index, value.value)
            self.mark_lvalue_initialized(expr.lhs)
            return value

        if isinstance(expr.lhs, ReferenceExpr):
            binding = self.symbols.get(expr.lhs.name)
            if isinstance(binding, StateValueBinding) and binding.value is not None and not isinstance(binding.value.type, VectorType):
                if expr.op == "=":
                    value = self.lower_expr(expr.rhs)
                else:
                    value = self.lower_binary(expr.op[:-1], expr.lhs, expr.rhs, expr)
                value = self.coerce(value, binding.type, binding.signed, expr)
                binding.pending_reads.clear()
                update = StateUpdateOp(binding.value, value.value, result_type=binding.value.type)
                update.out.name_hint = _symbol_part(expr.lhs.name)
                self.append(update)
                binding.value = update.out
                binding.initialized = True
                if expr.lhs.name == self.pc_name:
                    self.pc_written = self._bool_constant(True)
                return value

        ref, indices, value_type, signed = self.lower_lvalue(expr.lhs)
        if expr.op == "=":
            value = self.lower_expr(expr.rhs)
        else:
            value = self.lower_binary(expr.op[:-1], expr.lhs, expr.rhs, expr)
        value = self.coerce(value, value_type, signed, expr)
        self.append(memref.StoreOp.get(value.value, ref, indices))
        self.mark_lvalue_initialized(expr.lhs)
        return value

    def lower_slice_expr(self, expr: SliceExpr) -> LoweredValue:
        """Extract a statically selected bit range from one integer rvalue.

        Role:
        Make CoreDSL vector-lane expressions such as `V[vs1][15:8]` available to
        executable and SpecHLS lowering as a typed `comb.extract` value.

        Goal:
        Preserve the source-declared packed-SIMD lane width instead of widening a
        vector register to a host integer representation before lane arithmetic.
        """

        value = self.lower_expr(expr.base)
        if not isinstance(value.value.type, IntegerType):
            _raise(expr, "bit slicing requires an integer value")
        if isinstance(expr.left, IntLiteralExpr) and (expr.right is None or isinstance(expr.right, IntLiteralExpr)):
            low, width = self._static_slice_range(expr)
            if low + width > int(value.value.type.width.data):
                _raise(expr, "bit slice exceeds its integer source width")
            extract = comb.ExtractOp(value.value, IntegerAttr(low, i32), IntegerType(width))
            self.append(extract)
            return LoweredValue(extract.result, value.signed)

        dynamic = self._dynamic_slice_range(expr)
        if dynamic is None:
            _raise(expr, "dynamic bit slice must have the form base[low + constant:low]")
        low_expr, width = dynamic
        shift = self.coerce(self.lower_expr(low_expr), value.value.type, False, low_expr)
        shifted = arith.ShRUIOp(value.value, shift.value)
        self.append(shifted)
        lane_type = IntegerType(width)
        lane = arith.TruncIOp(shifted.result, lane_type)
        self.append(lane)
        return LoweredValue(lane.result, value.signed)

    def lower_array_slice_assignment(self, expr: AssignmentExpr) -> LoweredValue:
        """Lower a static slice write to one array element as a read-modify-write.

        Role:
        Translate packed-SIMD updates such as `V[vd][31:0] = ...` into one read
        of the selected vector register, a replacement of its specified bit range,
        and one normal value-semantic architectural array update.

        Goal:
        Retain untouched vector lanes exactly while presenting the final full-width
        register write through the existing `coredsl.state.update` representation.
        """

        if expr.op != "=":
            _raise(expr, "compound assignment to an architectural vector slice is not supported")
        if not isinstance(expr.lhs.base, IndexExpr):
            _raise(expr.lhs, "bit-slice assignment requires an indexed architectural array element")
        array_lvalue = self.lower_array_lvalue(expr.lhs.base)
        if array_lvalue is None:
            _raise(expr.lhs, "bit-slice assignment requires value-semantic architectural array state")
        binding, index, element_type, signed = array_lvalue
        if not isinstance(element_type, IntegerType):
            _raise(expr.lhs, "bit-slice assignment requires an integer array element type")
        low, width = self._static_slice_range(expr.lhs)
        total_width = int(element_type.width.data)
        if low + width > total_width:
            _raise(expr.lhs, "bit-slice assignment exceeds its architectural element width")

        # Read the unmodified register once, then splice the new lane between its
        # high and low preserved ranges in most-significant to least-significant order.
        current = self.lower_index_expr(expr.lhs.base)
        replacement = self.coerce(self.lower_expr(expr.rhs), IntegerType(width), signed, expr)
        pieces: list[SSAValue] = []
        high_width = total_width - (low + width)
        if high_width:
            high = comb.ExtractOp(current.value, IntegerAttr(low + width, i32), IntegerType(high_width))
            self.append(high)
            pieces.append(high.result)
        pieces.append(replacement.value)
        if low:
            low_bits = comb.ExtractOp(current.value, IntegerAttr(0, i32), IntegerType(low))
            self.append(low_bits)
            pieces.append(low_bits.result)
        if len(pieces) == 1:
            updated = pieces[0]
        else:
            concat = comb.ConcatOp(pieces, element_type)
            self.append(concat)
            updated = concat.result
        self.update_array_lvalue(binding, index, updated)
        self.mark_lvalue_initialized(expr.lhs.base)
        return replacement

    def _static_slice_range(self, expr: SliceExpr) -> tuple[int, int]:
        """Return the low bit and width for one source-level constant slice.

        Role:
        Convert inclusive CoreDSL ranges like `[31:16]` to the low-bit plus width
        convention used by `comb.extract` and the slice update reconstruction.

        Goal:
        Reject dynamic or malformed ranges early because variable part-selects do
        not have a direct fixed-width CoreDSL executable lowering yet.
        """

        if not isinstance(expr.left, IntLiteralExpr):
            _raise(expr.left, "bit slice bounds must be integer literals")
        right_expr = expr.right if expr.right is not None else expr.left
        if not isinstance(right_expr, IntLiteralExpr):
            _raise(right_expr, "bit slice bounds must be integer literals")
        left = int(expr.left.value)
        right = int(right_expr.value)
        if left < 0 or right < 0:
            _raise(expr, "bit slice bounds must be non-negative")
        return min(left, right), abs(left - right) + 1

    def _dynamic_slice_range(self, expr: SliceExpr) -> tuple[Expr, int] | None:
        """Recognize a fixed-width dynamic part-select expressed from its low bit.

        Role:
        Support the SIMD128 shuffle source syntax `value[low + 31:low]` without
        introducing a variable-width IR operation.

        Goal:
        Lower a dynamic lane selection to shift-plus-truncate while retaining a
        statically known result width required by typed MLIR operations.
        """

        if expr.right is None or not isinstance(expr.left, BinaryExpr) or expr.left.op != "+":
            return None
        if not self._same_slice_expression(expr.left.lhs, expr.right) or not isinstance(expr.left.rhs, IntLiteralExpr):
            return None
        high_offset = int(expr.left.rhs.value)
        if high_offset < 0:
            return None
        return expr.right, high_offset + 1

    def _same_slice_expression(self, lhs: Expr, rhs: Expr) -> bool:
        """Compare the limited index-expression shapes accepted by dynamic slices.

        Role:
        Match separately parsed source expressions such as the two occurrences of
        `imm[1:0] * 32` in a shuffle part-select without relying on source-location
        identity carried by the AST nodes.

        Goal:
        Ensure `base[low + constant:low]` really uses the same dynamic low bound
        on both sides before replacing it with shift-plus-truncate operations.
        """

        if isinstance(lhs, IntLiteralExpr) and isinstance(rhs, IntLiteralExpr):
            return lhs.value == rhs.value
        if isinstance(lhs, ReferenceExpr) and isinstance(rhs, ReferenceExpr):
            return lhs.name == rhs.name
        if isinstance(lhs, IndexExpr) and isinstance(rhs, IndexExpr):
            return self._same_slice_expression(lhs.base, rhs.base) and self._same_slice_expression(lhs.index, rhs.index)
        if isinstance(lhs, SliceExpr) and isinstance(rhs, SliceExpr):
            return (
                self._same_slice_expression(lhs.base, rhs.base)
                and self._same_slice_expression(lhs.left, rhs.left)
                and ((lhs.right is None and rhs.right is None) or (lhs.right is not None and rhs.right is not None and self._same_slice_expression(lhs.right, rhs.right)))
            )
        if isinstance(lhs, BinaryExpr) and isinstance(rhs, BinaryExpr):
            return lhs.op == rhs.op and self._same_slice_expression(lhs.lhs, rhs.lhs) and self._same_slice_expression(lhs.rhs, rhs.rhs)
        return False

    def lower_lvalue(self, expr: Expr) -> tuple[SSAValue, list[SSAValue], Attribute, bool | None]:
        """Return the memref, indices, element type, and signedness for an lvalue.

        Role:
        Centralize assignable CoreDSL forms so reads and writes agree on the same
        typed memory representation.

        Goal:
        Fail clearly for non-assignable fields, constants, or unsupported local
        aggregate forms.
        """

        if isinstance(expr, ReferenceExpr):
            binding = self.symbols.get(expr.name)
            if binding is None or binding.ref is None:
                _raise(expr, f"CoreDSL symbol '{expr.name}' is not assignable storage")
            if _memref_rank(binding.ref) != 0:
                _raise(expr, f"array state '{expr.name}' must be assigned through an index")
            return binding.ref, [], binding.type, binding.signed
        if isinstance(expr, IndexExpr):
            if not isinstance(expr.base, ReferenceExpr):
                _raise(expr.base, "indexed assignment requires a named array state base")
            binding = self.symbols.get(expr.base.name)
            if isinstance(binding, StateValueBinding):
                _raise(expr.base, f"array state '{expr.base.name}' is represented by value and must use array update lowering")
            if binding is None or binding.ref is None:
                _raise(expr.base, f"CoreDSL symbol '{expr.base.name}' is not indexable storage")
            if _memref_rank(binding.ref) != 1:
                _raise(expr.base, f"CoreDSL symbol '{expr.base.name}' is not rank-1 array storage")
            index = self.as_index(self.lower_expr(expr.index), expr.index)
            return binding.ref, [index], binding.type, binding.signed
        _raise(expr, f"unsupported assignment target '{type(expr).__name__}'")

    def lower_array_lvalue(self, expr: Expr) -> tuple[StateValueBinding, SSAValue, Attribute, bool | None] | None:
        """Return array-state binding details for an indexed array expression.

        Role:
        Identify CoreDSL architectural arrays represented as SSA vectors and
        convert their typed index expression to an MLIR `index` value.

        Goal:
        Keep array-by-value reads and updates separate from legacy memref-backed
        scalar/local lvalue lowering.
        """

        if not isinstance(expr, IndexExpr) or not isinstance(expr.base, ReferenceExpr):
            return None
        binding = self.symbols.get(expr.base.name)
        if not isinstance(binding, StateValueBinding) or binding.value is None or not isinstance(binding.value.type, VectorType):
            return None
        index = self.as_index(self.lower_expr(expr.index), expr.index)
        return binding, index, binding.type, binding.signed

    def update_array_lvalue(self, binding: StateValueBinding, index: SSAValue, value: SSAValue, guard: SSAValue | None = None) -> None:
        """Append one generic state update for one array-by-value write.

        Role:
        Append an optional-guard `coredsl.state.update` over the current SSA vector
        carrying the architectural array.

        Goal:
        Keep executable CoreDSL MLIR uniform across scalar and array state by using
        the generic state operation with an explicit array index.
        """

        if binding.value is None:
            raise CoreDSLLoweringError("array state has no current value")
        current = binding.value
        binding.pending_reads.clear()
        update = StateUpdateOp(current, value, index=index, guard=guard, result_type=current.type)
        update.out.name_hint = getattr(current, "name_hint", None)
        self.append(update)
        binding.value = update.out

    def try_update_vector_array_lvalue(self, binding: StateValueBinding, index: SSAValue, value: SSAValue, node: object, guard: SSAValue | None = None) -> bool:
        """Write a wider integer through one contiguous vector state update.

        Role:
        Recognize byte-array stores where the assigned value spans several adjacent
        lanes, such as RV32I halfword/word stores into `MEM`.

        Goal:
        Represent 16/32-bit memory writes as one `coredsl.state.update` in vector
        mode instead of truncating to one byte or emitting independent lane updates.
        """

        if binding.value is None or not isinstance(binding.value.type, VectorType):
            return False
        array_type = binding.value.type
        element_type = array_type.element_type
        if not isinstance(element_type, IntegerType) or not isinstance(value.type, IntegerType):
            return False
        element_width = int(element_type.width.data)
        value_width = int(value.type.width.data)
        if value_width <= element_width or value_width % element_width != 0:
            return False
        lanes = value_width // element_width
        vector_type = VectorType(element_type, [lanes])
        zero = arith.ConstantOp(DenseIntOrFPElementsAttr.from_list(vector_type, [0] * lanes), vector_type)
        self.append(zero)
        packed = zero.result
        for offset in range(lanes):
            byte = comb.ExtractOp(value, IntegerAttr(offset * element_width, i32), element_type)
            self.append(byte)
            insert = vector.InsertOp(byte.result, packed, [offset], vector_type)
            self.append(insert)
            packed = insert.result
        current = binding.value
        binding.pending_reads.clear()
        update = StateUpdateOp(current, packed, index=index, guard=guard, result_type=current.type, lanes=lanes)
        update.out.name_hint = getattr(current, "name_hint", None)
        self.append(update)
        binding.value = update.out
        return True

    def mark_lvalue_initialized(self, expr: Expr) -> None:
        """Update definite-initialization metadata after a store.

        Role:
        Preserve the generic semantic lowerer's local initialization checks for
        scalar locals while treating architectural state as already initialized.

        Goal:
        Catch use-before-initialization bugs in local variables without blocking
        valid state writes.
        """

        if isinstance(expr, ReferenceExpr) and expr.name in self.symbols:
            self.symbols[expr.name].initialized = True

    def lower_cast(self, expr: CastExpr) -> LoweredValue:
        """Lower a CoreDSL cast with constant-dependent target widths.

        Role:
        Support casts such as `signed int[XLEN]` by evaluating the target width
        from the typed ISA constant table.

        Goal:
        Keep signedness and width conversion explicit through `arith.ext*` or
        `arith.trunci` operations.
        """

        if expr.target_type is None:
            value = self.lower_expr(expr.operand)
            return LoweredValue(value.value, expr.signed)
        target_type, signed = _lower_type_with_constants(expr.target_type, self.constants)
        assert target_type is not None
        vector_read = self.try_lower_vector_array_read_cast(expr.operand, target_type, signed, expr)
        if vector_read is not None:
            return vector_read
        value = self.lower_expr(expr.operand)
        return self.coerce(value, target_type, signed, expr)

    def try_lower_vector_array_read_cast(self, operand: Expr, target_type: Attribute, signed: bool | None, node: object) -> LoweredValue | None:
        """Read a wider integer from contiguous byte-array state in vector mode.

        Role:
        Recognize casts from indexed byte-addressed state to wider integer types,
        such as RV32I halfword/word loads from `MEM`.

        Goal:
        Emit one vector-mode `coredsl.state.read`, then explicitly unpack the lanes
        into a little-endian integer with `vector.extract` and `comb.concat`.
        """

        if not isinstance(operand, IndexExpr) or not isinstance(target_type, IntegerType):
            return None
        array_lvalue = self.lower_array_lvalue(operand)
        if array_lvalue is None:
            return None
        binding, index, value_type, _element_signed = array_lvalue
        if binding.value is None or not isinstance(binding.value.type, VectorType):
            return None
        if not isinstance(value_type, IntegerType):
            return None
        element_width = int(value_type.width.data)
        target_width = int(target_type.width.data)
        if target_width <= element_width or target_width % element_width != 0:
            return None
        lanes = target_width // element_width
        read_type = VectorType(value_type, [lanes])
        read = StateReadOp(binding.value, read_type, index=index, lanes=lanes)
        read.value.name_hint = f"{_symbol_part(operand.base.name if isinstance(operand.base, ReferenceExpr) else 'array')}_read_vec"
        self.append(read)
        binding.pending_reads.append(read.value)
        elements: list[SSAValue] = []
        for offset in range(lanes):
            extract = vector.ExtractOp(read.value, [offset], value_type)
            self.append(extract)
            elements.append(extract.result)
        concat = comb.ConcatOp(list(reversed(elements)), target_type)
        self.append(concat)
        return LoweredValue(concat.result, signed)

    def lower_call_statement(self, expr: CallExpr) -> None:
        """Lower or inline a side-effecting CoreDSL function call.

        Role:
        Inline known CoreDSL function definitions, falling back to `func.call` only
        for extern built-ins that have no typed body in the selected ISA.

        Goal:
        Preserve helper side effects as explicit state read/update operations in
        executable MLIR rather than hiding them inside `#coredsl.expr` attributes.
        """

        inline_function = self.inline_functions.get(expr.callee)
        if inline_function is not None:
            self.inline_function_call(expr, inline_function)
            return
        signature = BUILTIN_CALL_SIGNATURES.get(expr.callee)
        if signature is None:
            _raise(expr, f"executable instruction lowering does not support call to '{expr.callee}'")
        if len(signature.inputs) != len(expr.args):
            _raise(expr, f"call to '{expr.callee}' expects {len(signature.inputs)} argument(s), got {len(expr.args)}")
        args: list[SSAValue] = []
        for arg_expr, arg_type, arg_signed in zip(expr.args, signature.inputs, signature.input_signed, strict=True):
            args.append(self.coerce(self.lower_expr(arg_expr), arg_type, arg_signed, arg_expr).value)
        self.append(func.CallOp(expr.callee, args, signature.outputs))
        existing = self.used_builtins.get(expr.callee)
        if existing is not None and existing != signature:
            _raise(expr, f"inconsistent built-in call signature for '{expr.callee}'")
        self.used_builtins[expr.callee] = signature

    def inline_function_call(self, expr: CallExpr, function: FunctionDef) -> None:
        """Inline one void CoreDSL helper function call into the current block.

        Role:
        Bind function parameters to already-lowered call operands in a temporary
        symbol scope, lower the function body with the same state-value bindings as
        the caller, then propagate updated architectural state back to the caller.

        Goal:
        Remove opaque helper `func.call` operations from executable/structured ISS
        artifacts while preserving the typed CoreDSL source semantics.
        """

        if function.body is None or function.extern:
            _raise(expr, f"cannot inline extern CoreDSL function '{function.name}'")
        if function.return_type.kind != "void":
            _raise(expr, f"executable lowering only inlines void function '{function.name}'")
        if len(function.parameters) != len(expr.args):
            _raise(expr, f"call to '{function.name}' expects {len(function.parameters)} argument(s), got {len(expr.args)}")
        lowered_args: list[tuple[FunctionDef, object, Attribute, bool | None, LoweredValue]] = []
        for parameter, arg_expr in zip(function.parameters, expr.args, strict=True):
            if parameter.declarator is None:
                _raise(parameter, f"function '{function.name}' has unnamed parameter")
            if parameter.declarator.dimensions:
                _raise(parameter.declarator, f"function '{function.name}' array parameters are not supported for inlining")
            param_type, param_signed = _lower_type_with_constants(parameter.type_spec, self.constants)
            if param_type is None:
                _raise(parameter, f"function '{function.name}' parameter cannot have void type")
            value = self.coerce(self.lower_expr(arg_expr), param_type, param_signed, arg_expr)
            lowered_args.append((function, parameter, param_type, param_signed, value))
        saved_symbols = self.symbols
        inline_symbols = self.clone_symbols(saved_symbols)
        for _, parameter, param_type, param_signed, value in lowered_args:
            inline_symbols[parameter.declarator.name] = SymbolBinding(param_type, param_signed, value=value.value, initialized=True)
        self.symbols = inline_symbols
        self.lower_block_items(function.body.items)
        for name in self.state_value_names:
            saved_binding = saved_symbols[name]
            inline_binding = self.symbols[name]
            if not isinstance(saved_binding, StateValueBinding) or not isinstance(inline_binding, StateValueBinding):
                raise CoreDSLLoweringError(f"internal inline error: symbol '{name}' is not state")
            saved_binding.value = inline_binding.value
            saved_binding.pending_reads = list(inline_binding.pending_reads)
            saved_binding.initialized = inline_binding.initialized
        self.symbols = saved_symbols

    def lower_call(self, expr: CallExpr) -> LoweredValue:
        """Reject built-in calls used as values.

        Role:
        Keep the value-vs-side-effect distinction explicit in instruction bodies.

        Goal:
        Avoid manufacturing dummy results for void CoreDSL built-ins.
        """

        if expr.callee in BUILTIN_CALL_SIGNATURES:
            _raise(expr, f"void built-in call '{expr.callee}' cannot be used as a value")
        _raise(expr, f"executable instruction lowering does not support call to '{expr.callee}'")

    def as_index(self, value: LoweredValue, node: object) -> SSAValue:
        """Convert an integer CoreDSL value to an MLIR index value.

        Role:
        Adapt CoreDSL integer addresses and register indices to the index operands
        expected by `memref.load` and `memref.store`.

        Goal:
        Keep memory access operands typed without string-level rewrites.
        """

        if isinstance(value.value.type, IndexType):
            return value.value
        if not isinstance(value.value.type, IntegerType):
            _raise(node, f"memref index must be an integer or index value, got {value.value.type}")
        cast = arith.IndexCastOp(value.value, IndexType())
        self.append(cast)
        return cast.result

    def constant_int(self, value: int, node: object) -> LoweredValue:
        """Materialize one CoreDSL integer constant as an SSA value.

        Role:
        Give named ISA constants a concrete integer type at each use site.

        Goal:
        Allow normal arithmetic coercion to choose the final operation width while
        avoiding global constant expression attributes.
        """

        width = max(32, _required_integer_width(value))
        value_type = IntegerType(width)
        op = arith.ConstantOp(IntegerAttr(value, value_type, truncate_bits=True), value_type)
        self.append(op)
        return LoweredValue(op.result, None)

    def finish(self, node: object) -> None:
        """Finalize an instruction body without adding a function terminator.

        Role:
        Terminate normal executable CoreDSL exits with `coredsl.exec_yield`
        because the parent is `coredsl.exec_instruction`, not `func.func`.

        Goal:
        Keep the generated region verifier-valid while still avoiding
        `func.return` in non-function CoreDSL instruction regions.
        """

        last_op = self.block.last_op
        if last_op is None or not last_op.has_trait(IsTerminator):
            self.append(ExecutableYieldOp(*self.current_thread_values()))


def _state_shape(state: StateSpec) -> tuple[int, ...]:
    """Return the memref shape for a CoreDSL state declaration.

    Role:
    Distinguish scalar state from one-dimensional array state using the typed
    declarator rather than the flattened depth alone.

    Goal:
    Make scalar loads/stores rank-0 and array loads/stores rank-1 in executable
    MLIR.
    """

    return (state.depth,) if state.declarator.dimensions else ()


def _statement_items(stmt: Statement) -> Sequence[BlockItem]:
    """Return the block items represented by one CoreDSL statement.

    Role:
    Let structured SCF region construction flatten explicit CoreDSL braces while
    preserving all other statements as one item.

    Goal:
    Reuse typed AST statement objects directly and avoid any textual statement
    parsing or source reconstruction.
    """

    if isinstance(stmt, BlockStatement):
        return stmt.items
    return [stmt]


def _shape_element_count(shape: tuple[int, ...]) -> int:
    """Return the dense element count implied by a shape.

    Role:
    Decide whether a typed state initializer exactly covers the global shape.

    Goal:
    Prevent malformed dense initializers for large state objects whose values are
    intentionally omitted by model extraction.
    """

    return prod(shape) if shape else 1


def _memref_rank(value: SSAValue) -> int:
    """Return the rank of a memref SSA value.

    Role:
    Check whether a CoreDSL symbol represents scalar storage or rank-1 array
    storage before emitting loads and stores.

    Goal:
    Avoid guessing lvalue shape from source names.
    """

    if not isinstance(value.type, MemRefType):
        raise CoreDSLLoweringError(f"expected memref storage, got {value.type}")
    return value.type.get_num_dims()


def _lower_type_with_constants(type_spec: TypeSpec, constants: Mapping[str, int], *, allow_void: bool = False) -> tuple[Attribute | None, bool | None]:
    """Lower a CoreDSL type whose integer width may reference constants.

    Role:
    Convert typed CoreDSL scalar types into xDSL integer types for executable
    expression lowering.

    Goal:
    Support real RV32I widths such as `int[XLEN]` without falling back to source
    text parsing.
    """

    if type_spec.kind == "void":
        if allow_void:
            return None, None
        _raise(type_spec, "void is not a value type in executable instruction lowering")
    if type_spec.ptr is not None:
        _raise(type_spec, "pointer and reference types require an explicit executable ABI")
    if type_spec.kind == "bool":
        return i1, False
    if type_spec.kind == "int":
        width = _eval_optional_width(type_spec.width, constants)
        if width <= 0:
            _raise(type_spec, f"integer width must be positive, got {width}")
        return IntegerType(width), type_spec.signed
    _raise(type_spec, f"executable instruction lowering does not support CoreDSL type '{type_spec.kind}'")


def _eval_optional_width(width: int | Expr | None, constants: Mapping[str, int]) -> int:
    """Evaluate an optional CoreDSL integer width expression.

    Role:
    Use the typed constant-expression evaluator for width expressions in local
    declarations and casts.

    Goal:
    Keep type lowering independent from textual CoreDSL syntax.
    """

    if width is None:
        return 32
    if isinstance(width, Expr):
        return _constant_int_expr(width, constants)
    return int(width)


def _constant_int_expr(expr: Expr, constants: Mapping[str, int]) -> int:
    """Evaluate the integer-constant expression subset used by widths.

    Role:
    Resolve literals, named constants, unary operators, binary operators, and
    casts from typed AST nodes.

    Goal:
    Share the same strict constant semantics needed by executable CoreDSL type
    lowering without scanning CoreDSL source text.
    """

    if isinstance(expr, IntLiteralExpr):
        return expr.value
    if isinstance(expr, BoolLiteralExpr):
        return 1 if expr.value else 0
    if isinstance(expr, CharLiteralExpr):
        return expr.value
    if isinstance(expr, ReferenceExpr):
        if expr.name not in constants:
            _raise(expr, f"unknown integer constant '{expr.name}'")
        return constants[expr.name]
    if isinstance(expr, UnaryExpr):
        value = _constant_int_expr(expr.operand, constants)
        if expr.op == "+":
            return value
        if expr.op == "-":
            return -value
        if expr.op == "~":
            return ~value
        if expr.op == "!":
            return 0 if value else 1
        _raise(expr, f"unsupported integer constant unary operator '{expr.op}'")
    if isinstance(expr, BinaryExpr):
        return _eval_const_binary(expr, _constant_int_expr(expr.lhs, constants), _constant_int_expr(expr.rhs, constants))
    if isinstance(expr, CastExpr):
        return _constant_int_expr(expr.operand, constants)
    _raise(expr, "expected an integer constant")


def _eval_const_binary(expr: BinaryExpr, lhs: int, rhs: int) -> int:
    """Evaluate one typed binary constant expression.

    Role:
    Provide integer arithmetic, bitwise, logical, and comparison operators needed
    by CoreDSL width expressions.

    Goal:
    Reject unsupported constant forms explicitly instead of approximating them.
    """

    if expr.op == "+":
        return lhs + rhs
    if expr.op == "-":
        return lhs - rhs
    if expr.op == "*":
        return lhs * rhs
    if expr.op == "/":
        if rhs == 0:
            _raise(expr, "division by zero in integer constant")
        return int(lhs / rhs)
    if expr.op == "%":
        if rhs == 0:
            _raise(expr, "modulo by zero in integer constant")
        return lhs % rhs
    if expr.op == "<<":
        return lhs << rhs
    if expr.op == ">>":
        return lhs >> rhs
    if expr.op == "&":
        return lhs & rhs
    if expr.op == "|":
        return lhs | rhs
    if expr.op == "^":
        return lhs ^ rhs
    if expr.op == "&&":
        return 1 if lhs and rhs else 0
    if expr.op == "||":
        return 1 if lhs or rhs else 0
    if expr.op in {"==", "!=", "<", "<=", ">", ">="}:
        return 1 if _eval_const_compare(expr.op, lhs, rhs) else 0
    _raise(expr, f"unsupported integer constant operator '{expr.op}'")


def _eval_const_compare(op: str, lhs: int, rhs: int) -> bool:
    """Evaluate one integer constant comparison.

    Role:
    Keep comparison semantics explicit for constant expressions used in widths.

    Goal:
    Avoid relying on Python truthiness at call sites.
    """

    if op == "==":
        return lhs == rhs
    if op == "!=":
        return lhs != rhs
    if op == "<":
        return lhs < rhs
    if op == "<=":
        return lhs <= rhs
    if op == ">":
        return lhs > rhs
    return lhs >= rhs


def _required_integer_width(value: int) -> int:
    """Return a conservative signless integer width for a Python integer.

    Role:
    Materialize named constants with enough bits before normal operation-level
    coercion adjusts them to their users.

    Goal:
    Avoid accidental truncation of constants while keeping common constants at a
    practical default width.
    """

    if value < 0:
        return value.bit_length() + 1
    return max(1, value.bit_length())


def _symbol_part(value: str) -> str:
    """Convert a CoreDSL name to a conservative symbol component.

    Role:
    Generate module-level memref symbol names from typed CoreDSL identifiers.

    Goal:
    Keep emitted symbols stable and parseable without depending on source text
    formatting.
    """

    chars = [char if char.isalnum() or char == "_" else "_" for char in value]
    return "_".join("".join(chars).split()) or "unnamed"


def _array_state_hint(name: str) -> str:
    """Return a stable SSA name hint for one CoreDSL array-value state.

    Role:
    Preserve the source architectural-state name on vector SSA values in the
    executable CoreDSL artifact.

    Goal:
    Make array-by-value state readable and align naming with the existing OHLS
    array-by-value convention without depending on printed MLIR for semantics.
    """

    return f"abv_{_symbol_part(name)}"


def _raise(node: object, message: str) -> None:
    """Raise a source-located executable lowering diagnostic.

    Role:
    Attach CoreDSL source locations from typed AST nodes to strict lowering
    failures.

    Goal:
    Make unsupported constructs actionable without hiding them behind generated
    MLIR errors.
    """

    span = getattr(node, "span", None)
    if span is None:
        raise CoreDSLLoweringError(message)
    path = f"{span.path}:" if span.path is not None else ""
    raise CoreDSLLoweringError(f"{path}{span.line}:{span.column}: {message}")


__all__ = ["lower_source_to_executable_coredsl_module"]
