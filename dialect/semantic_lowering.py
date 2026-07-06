"""Semantic CoreDSL lowering to executable xDSL dialects.

Role:
Lower the typed CoreDSL AST into executable xDSL operations from `func`,
`arith`, and `memref`.  This module is intentionally separate from the
structural `coredsl` dialect lowering: the structural lowering preserves the
complete source model, while this module emits operations that downstream xDSL
and OHLS passes can reason about directly.

Goal:
Provide a typed semantic path without textual fallbacks.  Supported constructs
are lowered exactly; unsupported constructs raise `CoreDSLLoweringError` with a
source location instead of being skipped or represented as opaque strings.
"""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import sys
from typing import Iterable

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.dialects import arith, cf, comb, func, memref
from xdsl.dialects.builtin import DenseIntElementsAttr, IntegerAttr, IntegerType, ModuleOp, VectorType, i1, i32
from xdsl.ir import Attribute, Block, Operation, Region, SSAValue

from coredsl.parser.ast import (
    AlwaysBlock,
    AssignmentExpr,
    BinaryExpr,
    BlockItem,
    BlockStatement,
    BoolLiteralExpr,
    BreakStatement,
    CallExpr,
    CastExpr,
    CharLiteralExpr,
    ConditionalExpr,
    ContinueStatement,
    Declaration,
    Declarator,
    DoWhileStatement,
    Expr,
    ExprInitializer,
    ExprStatement,
    FloatLiteralExpr,
    ForStatement,
    FunctionDef,
    IfStatement,
    ImportDecl,
    IndexExpr,
    Initializer,
    InstructionDef,
    IntLiteralExpr,
    IsaDef,
    ListInitializer,
    MemberExpr,
    ParameterDecl,
    ReferenceExpr,
    ReturnStatement,
    Section,
    SourceFile,
    SpawnStatement,
    Statement,
    StringLiteralExpr,
    SwitchGroup,
    SwitchLabel,
    SwitchStatement,
    TypeSpec,
    UnaryExpr,
    WhileStatement,
)


class CoreDSLLoweringError(ValueError):
    """Raised when a CoreDSL AST construct cannot be semantically lowered."""


@dataclass(frozen=True)
class FunctionSignature:
    """Typed signature used to lower calls without inferring from text."""

    inputs: tuple[Attribute, ...]
    input_signed: tuple[bool | None, ...]
    outputs: tuple[Attribute, ...]
    output_signed: bool | None


@dataclass
class SymbolBinding:
    """Current lowering-time binding for a CoreDSL symbol."""

    type: Attribute
    signed: bool | None
    value: SSAValue | None = None
    ref: SSAValue | None = None
    initialized: bool = True


@dataclass(frozen=True)
class LoweredValue:
    """SSA value plus CoreDSL signedness metadata."""

    value: SSAValue
    signed: bool | None


@dataclass(frozen=True)
class LoopContext:
    """Current CFG targets for CoreDSL loop control statements."""

    break_block: Block
    continue_block: Block


def lower_source_to_semantic_module(source: SourceFile, *, include_instructions: bool = True) -> ModuleOp:
    """Lower supported CoreDSL definitions to a builtin module of `func.func` ops.

    The function section is always lowered.  Instruction behavior is optionally
    lowered to one function per instruction, using a deterministic symbol name,
    when the behavior does not reference unresolved architectural state.
    """

    signatures = _collect_function_signatures(source)
    ops: list[Operation] = []
    for isa in source.definitions:
        for section in isa.sections:
            if section.kind == "functions":
                for item in section.items:
                    if isinstance(item, FunctionDef):
                        ops.append(_lower_function_def(item, signatures))
            elif include_instructions and section.kind == "instructions":
                for item in section.items:
                    if isinstance(item, InstructionDef):
                        ops.append(_lower_instruction_def(isa, item, signatures))
    return ModuleOp(ops)


def lower_function_to_func(function: FunctionDef, signatures: dict[str, FunctionSignature] | None = None) -> func.FuncOp:
    """Lower one CoreDSL function definition or declaration to `func.func`."""

    return _lower_function_def(function, signatures or {function.name: _signature_for_function(function)})


def lower_instruction_to_func(isa: IsaDef, instruction: InstructionDef, signatures: dict[str, FunctionSignature] | None = None) -> func.FuncOp:
    """Lower one CoreDSL instruction behavior to a deterministic `func.func`."""

    return _lower_instruction_def(isa, instruction, signatures or {})


def _collect_function_signatures(source: SourceFile) -> dict[str, FunctionSignature]:
    """Collect typed signatures from all CoreDSL function declarations."""

    signatures: dict[str, FunctionSignature] = {}
    for isa in source.definitions:
        for section in isa.sections:
            if section.kind != "functions":
                continue
            for item in section.items:
                if not isinstance(item, FunctionDef):
                    continue
                if item.name in signatures:
                    _raise(item, f"duplicate CoreDSL function signature for '{item.name}'")
                signatures[item.name] = _signature_for_function(item)
    return signatures


def _signature_for_function(function: FunctionDef) -> FunctionSignature:
    """Build a typed function signature from CoreDSL parameter and return types."""

    inputs: list[Attribute] = []
    input_signed: list[bool | None] = []
    for param in function.parameters:
        param_type, signed = _lower_type(param.type_spec)
        inputs.append(param_type)
        input_signed.append(signed)
    return_type, return_signed = _lower_type(function.return_type, allow_void=True)
    outputs: tuple[Attribute, ...] = () if return_type is None else (return_type,)
    return FunctionSignature(tuple(inputs), tuple(input_signed), outputs, return_signed)


def _lower_function_def(function: FunctionDef, signatures: dict[str, FunctionSignature]) -> func.FuncOp:
    """Lower one CoreDSL function using typed parameters and return type."""

    signature = signatures.get(function.name) or _signature_for_function(function)
    if function.body is None:
        return func.FuncOp.external(function.name, signature.inputs, signature.outputs)

    entry = Block(arg_types=signature.inputs)
    lowerer = _FunctionBodyLowerer(entry, signatures, signature.outputs, signature.output_signed)
    for index, param in enumerate(function.parameters):
        if param.declarator is None:
            _raise(param, "semantic lowering requires named parameters")
        lowerer.bind_value(param.declarator.name, entry.args[index], signature.inputs[index], signature.input_signed[index], param)
    lowerer.lower_block_items(function.body.items)
    lowerer.finish(function)
    return func.FuncOp.from_region(function.name, signature.inputs, signature.outputs, Region(lowerer.blocks))


def _lower_instruction_def(isa: IsaDef, instruction: InstructionDef, signatures: dict[str, FunctionSignature]) -> func.FuncOp:
    """Lower one instruction behavior as a zero-argument `func.func`.

    Instruction field and architectural-state binding is deliberately not
    invented here.  If behavior refers to such names, reference lowering emits a
    precise unresolved-symbol diagnostic.
    """

    if instruction.behavior is None:
        _raise(instruction, f"instruction '{instruction.name}' has no behavior to lower")
    entry = Block()
    lowerer = _FunctionBodyLowerer(entry, signatures, None, None)
    lowerer.lower_statement(instruction.behavior)
    inferred_outputs = lowerer.inferred_outputs
    lowerer.finish(instruction)
    name = f"{_symbol_part(isa.name)}__{_symbol_part(instruction.name)}"
    return func.FuncOp.from_region(name, (), inferred_outputs, Region(lowerer.blocks))


def _symbol_part(value: str) -> str:
    """Convert a CoreDSL identifier to a conservative xDSL symbol component."""

    chars = [char if char.isalnum() or char == "_" else "_" for char in value]
    return "_".join("".join(chars).split()) or "unnamed"


def _lower_type(type_spec: TypeSpec, *, allow_void: bool = False) -> tuple[Attribute | None, bool | None]:
    """Lower supported CoreDSL types to xDSL types plus signedness metadata."""

    if type_spec.kind == "void":
        if allow_void:
            return None, None
        _raise(type_spec, "void is not a value type in semantic lowering")
    if type_spec.ptr is not None:
        _raise(type_spec, "pointer and reference types require an explicit memory ABI")
    if type_spec.kind == "bool":
        return i1, False
    if type_spec.kind == "int":
        if isinstance(type_spec.width, Expr):
            _raise(type_spec, "expression-sized integer types are not yet supported semantically")
        width = int(type_spec.width or 32)
        if width <= 0:
            _raise(type_spec, f"integer width must be positive, got {width}")
        return IntegerType(width), type_spec.signed
    _raise(type_spec, f"semantic lowering does not yet support CoreDSL type '{type_spec.kind}'")


class _FunctionBodyLowerer:
    """Stateful lowerer for one CoreDSL behavior/function body.

    The class owns the current xDSL block, symbol table, and return contract.
    It emits operations directly into the block in source order so SSA values and
    local `memref.alloca` storage remain explicit and typed.
    """

    def __init__(self, block: Block, signatures: dict[str, FunctionSignature], return_types: tuple[Attribute, ...] | None, return_signed: bool | None) -> None:
        self.block = block
        self.blocks: list[Block] = [block]
        self.signatures = signatures
        self.return_types = return_types
        self.return_signed = return_signed
        self.symbols: dict[str, SymbolBinding] = {}
        self.break_stack: list[Block] = []
        self.loop_stack: list[LoopContext] = []
        self.has_return = False
        self.inferred_outputs: tuple[Attribute, ...] = ()

    def bind_value(self, name: str, value: SSAValue, value_type: Attribute, signed: bool | None, node: object) -> None:
        """Bind a parameter-like immutable SSA value in the local symbol table."""

        if name in self.symbols:
            _raise(node, f"duplicate CoreDSL symbol '{name}'")
        self.symbols[name] = SymbolBinding(value_type, signed, value=value)

    def lower_block_items(self, items: Iterable[BlockItem]) -> None:
        """Lower declarations and statements in source order."""

        for item in items:
            if self.has_return:
                _raise(item, "statements after a terminating control-flow transfer are not supported in semantic lowering")
            if isinstance(item, Declaration):
                self.lower_declaration(item)
            else:
                self.lower_statement(item)

    def lower_statement(self, stmt: Statement) -> None:
        """Lower one supported CoreDSL statement."""

        if isinstance(stmt, BlockStatement):
            self.lower_block_items(stmt.items)
            return
        if isinstance(stmt, ExprStatement):
            self.lower_expr(stmt.expr)
            return
        if isinstance(stmt, ReturnStatement):
            self.lower_return(stmt)
            return
        if isinstance(stmt, IfStatement):
            self.lower_if(stmt)
            return
        if isinstance(stmt, WhileStatement):
            self.lower_while(stmt)
            return
        if isinstance(stmt, DoWhileStatement):
            self.lower_do_while(stmt)
            return
        if isinstance(stmt, ForStatement):
            self.lower_for(stmt)
            return
        if isinstance(stmt, SwitchStatement):
            self.lower_switch(stmt)
            return
        if isinstance(stmt, BreakStatement):
            self.lower_break(stmt)
            return
        if isinstance(stmt, ContinueStatement):
            self.lower_continue(stmt)
            return
        unsupported = (
            SpawnStatement,
        )
        if isinstance(stmt, unsupported):
            _raise(stmt, f"semantic lowering does not yet support '{type(stmt).__name__}'")
        _raise(stmt, f"unsupported CoreDSL statement '{type(stmt).__name__}'")

    def lower_declaration(self, decl: Declaration) -> None:
        """Lower scalar local declarations to `memref.alloca` storage."""

        if decl.storage:
            _raise(decl, f"semantic lowering does not support declaration storage {decl.storage!r}")
        value_type, signed = _lower_type(decl.type_spec)
        assert value_type is not None
        for declarator in decl.declarators:
            self.lower_declarator(declarator, value_type, signed)

    def lower_declarator(self, declarator: Declarator, value_type: Attribute, signed: bool | None) -> None:
        """Lower one scalar declarator and optional initializer."""

        if declarator.name in self.symbols:
            _raise(declarator, f"duplicate CoreDSL symbol '{declarator.name}'")
        if declarator.dimensions:
            _raise(declarator, "array declarators require an explicit memref shape contract")
        alloc = memref.AllocaOp.get(value_type, shape=[])
        self.append(alloc)
        self.symbols[declarator.name] = SymbolBinding(value_type, signed, ref=alloc.memref, initialized=False)
        if declarator.initializer is not None:
            value = self.lower_initializer(declarator.initializer)
            value = self.coerce(value, value_type, signed, declarator)
            self.append(memref.StoreOp.get(value.value, alloc.memref, []))
            self.symbols[declarator.name].initialized = True

    def lower_initializer(self, initializer: Initializer) -> LoweredValue:
        """Lower the scalar initializer form supported by executable semantics."""

        if isinstance(initializer, ExprInitializer):
            return self.lower_expr(initializer.expr)
        if isinstance(initializer, ListInitializer):
            _raise(initializer, "initializer lists require aggregate memory layout support")
        _raise(initializer, f"unsupported CoreDSL initializer '{type(initializer).__name__}'")

    def lower_return(self, stmt: ReturnStatement) -> None:
        """Lower a CoreDSL return statement to `func.return`."""

        if self.return_types is None:
            if stmt.expr is None:
                self.inferred_outputs = ()
                self.append(func.ReturnOp())
            else:
                value = self.lower_expr(stmt.expr)
                self.inferred_outputs = (value.value.type,)
                self.append(func.ReturnOp(value.value))
            self.has_return = True
            return

        if not self.return_types:
            if stmt.expr is not None:
                _raise(stmt, "void CoreDSL function cannot return a value")
            self.append(func.ReturnOp())
            self.has_return = True
            return

        if stmt.expr is None:
            _raise(stmt, "non-void CoreDSL function must return a value")
        value = self.coerce(self.lower_expr(stmt.expr), self.return_types[0], self.return_signed, stmt)
        self.append(func.ReturnOp(value.value))
        self.has_return = True

    def lower_if(self, stmt: IfStatement) -> None:
        """Lower CoreDSL if/else chains to `cf.cond_br` plus merge blocks.

        Local variables live in `memref` storage, so this first CFG lowering does
        not need SSA block arguments to merge mutated state.  Branches that return
        terminate with `func.return`; non-returning branches explicitly jump to a
        merge block.
        """

        if len(stmt.branches) != 1:
            _raise(stmt, "else-if chains require nested CFG construction and are not yet supported")
        cond_expr, then_stmt = stmt.branches[0]
        source_block = self.block
        then_block = self.new_block()
        else_block = self.new_block()
        cond = self.as_bool(self.lower_expr(cond_expr), stmt)
        self.append(cf.ConditionalBranchOp(cond.value, then_block, [], else_block, []))

        before_initialized = {name: binding.initialized for name, binding in self.symbols.items()}
        then_terminal, then_exit, then_initialized = self.lower_branch_body(then_block, then_stmt)
        else_stmt = stmt.else_stmt or BlockStatement(span=stmt.span, items=[])
        else_terminal, else_exit, else_initialized = self.lower_branch_body(else_block, else_stmt)

        if then_terminal and else_terminal:
            self.block = else_exit
            self.has_return = True
            return

        self.merge_initialization_state(before_initialized, then_initialized, then_terminal, else_initialized, else_terminal)

        merge_block = self.new_block()
        if not then_terminal:
            then_exit.add_op(cf.BranchOp(merge_block))
        if not else_terminal:
            else_exit.add_op(cf.BranchOp(merge_block))
        self.block = merge_block
        self.has_return = False
        if source_block.last_op is None:
            _raise(stmt, "internal CFG lowering error: missing conditional branch")

    def lower_while(self, stmt: WhileStatement) -> None:
        """Lower a CoreDSL while loop to condition/body/after CFG blocks."""

        cond_block = self.new_block()
        body_block = self.new_block()
        after_block = self.new_block()
        self.append(cf.BranchOp(cond_block))

        self.block = cond_block
        cond = self.as_bool(self.lower_expr(stmt.cond), stmt)
        self.append(cf.ConditionalBranchOp(cond.value, body_block, [], after_block, []))

        self.lower_loop_body(
            body_block,
            stmt.body,
            break_block=after_block,
            continue_block=cond_block,
            fallthrough_block=cond_block,
        )
        self.block = after_block
        self.has_return = False

    def lower_do_while(self, stmt: DoWhileStatement) -> None:
        """Lower a CoreDSL do-while loop with a post-body condition block."""

        body_block = self.new_block()
        cond_block = self.new_block()
        after_block = self.new_block()
        self.append(cf.BranchOp(body_block))

        self.lower_loop_body(
            body_block,
            stmt.body,
            break_block=after_block,
            continue_block=cond_block,
            fallthrough_block=cond_block,
        )

        saved_symbols = self.symbols
        self.symbols = _clone_symbols(saved_symbols)
        self.block = cond_block
        cond = self.as_bool(self.lower_expr(stmt.cond), stmt)
        self.append(cf.ConditionalBranchOp(cond.value, body_block, [], after_block, []))
        self.symbols = saved_symbols
        self.block = after_block
        self.has_return = False

    def lower_for(self, stmt: ForStatement) -> None:
        """Lower a CoreDSL for loop to init/condition/body/step/after blocks."""

        outer_symbols = self.symbols
        if stmt.init_decl is not None:
            self.symbols = _clone_symbols(outer_symbols)
            self.lower_declaration(stmt.init_decl)
        elif stmt.init_expr is not None:
            self.lower_expr(stmt.init_expr)
            self.symbols = _clone_symbols(outer_symbols)
        else:
            self.symbols = _clone_symbols(outer_symbols)

        loop_symbols = self.symbols
        cond_block = self.new_block()
        body_block = self.new_block()
        step_block = self.new_block()
        after_block = self.new_block()
        self.append(cf.BranchOp(cond_block))

        self.block = cond_block
        if stmt.cond is None:
            self.append(cf.BranchOp(body_block))
        else:
            cond = self.as_bool(self.lower_expr(stmt.cond), stmt)
            self.append(cf.ConditionalBranchOp(cond.value, body_block, [], after_block, []))

        self.lower_loop_body(
            body_block,
            stmt.body,
            break_block=after_block,
            continue_block=step_block,
            fallthrough_block=step_block,
        )

        self.symbols = loop_symbols
        self.block = step_block
        for expr in stmt.step:
            self.lower_expr(expr)
        self.append(cf.BranchOp(cond_block))

        self.symbols = outer_symbols
        self.block = after_block
        self.has_return = False

    def lower_break(self, stmt: BreakStatement) -> None:
        """Lower CoreDSL break to the innermost loop or switch exit."""

        if not self.break_stack:
            _raise(stmt, "break is only valid inside a loop or switch")
        self.append(cf.BranchOp(self.break_stack[-1]))
        self.has_return = True

    def lower_continue(self, stmt: ContinueStatement) -> None:
        """Lower CoreDSL continue to the innermost loop continue target."""

        if not self.loop_stack:
            _raise(stmt, "continue is only valid inside a loop")
        self.append(cf.BranchOp(self.loop_stack[-1].continue_block))
        self.has_return = True

    def lower_loop_body(
        self,
        block: Block,
        stmt: Statement,
        *,
        break_block: Block,
        continue_block: Block,
        fallthrough_block: Block,
    ) -> None:
        """Lower one loop body with scoped locals and loop-control targets."""

        saved_block = self.block
        saved_has_return = self.has_return
        saved_symbols = self.symbols
        self.block = block
        self.has_return = False
        self.symbols = _clone_symbols(saved_symbols)
        self.loop_stack.append(LoopContext(break_block, continue_block))
        self.break_stack.append(break_block)
        self.lower_statement(stmt)
        terminal = self.has_return
        exit_block = self.block
        self.break_stack.pop()
        self.loop_stack.pop()
        if not terminal:
            exit_block.add_op(cf.BranchOp(fallthrough_block))
        self.block = saved_block
        self.has_return = saved_has_return
        self.symbols = saved_symbols

    def lower_switch(self, stmt: SwitchStatement) -> None:
        """Lower a CoreDSL switch to `cf.switch` plus fallthrough case blocks."""

        selector = self.lower_expr(stmt.cond)
        if not isinstance(selector.value.type, IntegerType):
            _raise(stmt.cond, "switch selector must lower to an integer value")
        group_blocks = [self.new_block() for _ in stmt.groups]
        after_block = self.new_block()
        case_values: list[int] = []
        case_blocks: list[Block] = []
        default_block = after_block
        seen_default = False
        seen_cases: set[int] = set()
        for group, group_block in zip(stmt.groups, group_blocks):
            if not group.labels:
                _raise(group, "semantic switch lowering requires explicit case/default labels")
            for label in group.labels:
                if label.kind == "default":
                    if seen_default:
                        _raise(label, "duplicate default label in switch")
                    seen_default = True
                    default_block = group_block
                    continue
                value = _constant_case_value(label)
                if value in seen_cases:
                    _raise(label, f"duplicate switch case value {value}")
                seen_cases.add(value)
                case_values.append(value)
                case_blocks.append(group_block)

        case_attr = (
            DenseIntElementsAttr.from_list(VectorType(selector.value.type, (len(case_values),)), case_values)
            if case_values
            else None
        )
        self.append(
            cf.SwitchOp(
                selector.value,
                default_block,
                (),
                case_values=case_attr,
                case_blocks=case_blocks,
                case_operands=[() for _ in case_blocks],
            )
        )

        saved_block = self.block
        saved_has_return = self.has_return
        saved_symbols = self.symbols
        self.break_stack.append(after_block)
        for index, (group, group_block) in enumerate(zip(stmt.groups, group_blocks)):
            next_block = group_blocks[index + 1] if index + 1 < len(group_blocks) else after_block
            self.lower_switch_group(group, group_block, next_block, saved_symbols)
        self.break_stack.pop()
        self.block = after_block
        self.has_return = False
        self.symbols = saved_symbols
        if saved_block.last_op is None:
            _raise(stmt, "internal CFG lowering error: missing switch terminator")
        if saved_has_return:
            _raise(stmt, "internal CFG lowering error: switch started from a terminated block")

    def lower_switch_group(self, group: SwitchGroup, block: Block, fallthrough_block: Block, saved_symbols: dict[str, SymbolBinding]) -> None:
        """Lower one switch group and branch to the next group on fallthrough."""

        saved_block = self.block
        saved_has_return = self.has_return
        saved_group_symbols = self.symbols
        self.block = block
        self.has_return = False
        self.symbols = _clone_symbols(saved_symbols)
        for stmt in group.statements:
            if self.has_return:
                _raise(stmt, "statements after a terminating switch control transfer are not supported in semantic lowering")
            self.lower_statement(stmt)
        terminal = self.has_return
        exit_block = self.block
        if not terminal:
            exit_block.add_op(cf.BranchOp(fallthrough_block))
        self.block = saved_block
        self.has_return = saved_has_return
        self.symbols = saved_group_symbols

    def lower_branch_body(self, block: Block, stmt: Statement) -> tuple[bool, Block, dict[str, bool]]:
        """Lower a branch body and report whether it already terminates."""

        saved_block = self.block
        saved_has_return = self.has_return
        saved_symbols = self.symbols
        self.block = block
        self.has_return = False
        self.symbols = _clone_symbols(saved_symbols)
        self.lower_statement(stmt)
        terminal = self.has_return
        exit_block = self.block
        initialized = {name: binding.initialized for name, binding in self.symbols.items() if name in saved_symbols}
        self.block = saved_block
        self.has_return = saved_has_return
        self.symbols = saved_symbols
        return terminal, exit_block, initialized

    def merge_initialization_state(
        self,
        before_initialized: dict[str, bool],
        then_initialized: dict[str, bool],
        then_terminal: bool,
        else_initialized: dict[str, bool],
        else_terminal: bool,
    ) -> None:
        """Merge conservative definite-initialization state after an `if`."""

        for name, was_initialized in before_initialized.items():
            binding = self.symbols[name]
            if then_terminal:
                binding.initialized = else_initialized.get(name, was_initialized)
            elif else_terminal:
                binding.initialized = then_initialized.get(name, was_initialized)
            else:
                binding.initialized = was_initialized or (
                    then_initialized.get(name, was_initialized) and else_initialized.get(name, was_initialized)
                )

    def finish(self, node: object) -> None:
        """Finalize the body by checking or emitting the required return."""

        if self.has_return:
            return
        if self.return_types is None:
            self.inferred_outputs = ()
            self.append(func.ReturnOp())
            self.has_return = True
            return
        if self.return_types:
            _raise(node, "semantic lowering requires an explicit return in non-void functions")
        self.append(func.ReturnOp())
        self.has_return = True

    def lower_expr(self, expr: Expr) -> LoweredValue:
        """Lower one supported CoreDSL expression to an SSA value."""

        if isinstance(expr, IntLiteralExpr):
            width = max(1, expr.width)
            op = arith.ConstantOp.from_int_and_width(expr.value, width, truncate_bits=True)
            self.append(op)
            return LoweredValue(op.result, None)
        if isinstance(expr, BoolLiteralExpr):
            op = arith.ConstantOp.from_int_and_width(1 if expr.value else 0, 1)
            self.append(op)
            return LoweredValue(op.result, False)
        if isinstance(expr, CharLiteralExpr):
            op = arith.ConstantOp.from_int_and_width(expr.value, 8, truncate_bits=True)
            self.append(op)
            return LoweredValue(op.result, False)
        if isinstance(expr, ReferenceExpr):
            return self.lower_reference(expr)
        if isinstance(expr, UnaryExpr):
            return self.lower_unary(expr)
        if isinstance(expr, BinaryExpr):
            return self.lower_binary(expr.op, expr.lhs, expr.rhs, expr)
        if isinstance(expr, AssignmentExpr):
            return self.lower_assignment(expr)
        if isinstance(expr, ConditionalExpr):
            return self.lower_conditional(expr)
        if isinstance(expr, CastExpr):
            return self.lower_cast(expr)
        if isinstance(expr, CallExpr):
            return self.lower_call(expr)
        unsupported = (FloatLiteralExpr, StringLiteralExpr, MemberExpr, IndexExpr)
        if isinstance(expr, unsupported):
            _raise(expr, f"semantic lowering does not yet support '{type(expr).__name__}'")
        _raise(expr, f"unsupported CoreDSL expression '{type(expr).__name__}'")

    def lower_reference(self, expr: ReferenceExpr) -> LoweredValue:
        """Lower a reference by loading local storage or using a bound SSA value."""

        binding = self.symbols.get(expr.name)
        if binding is None:
            _raise(expr, f"unknown CoreDSL symbol '{expr.name}'")
        if binding.value is not None:
            return LoweredValue(binding.value, binding.signed)
        if binding.ref is None:
            _raise(expr, f"CoreDSL symbol '{expr.name}' has no value or storage")
        if not binding.initialized:
            _raise(expr, f"CoreDSL symbol '{expr.name}' is used before initialization")
        load = memref.LoadOp.get(binding.ref, [])
        self.append(load)
        return LoweredValue(load.res, binding.signed)

    def lower_unary(self, expr: UnaryExpr) -> LoweredValue:
        """Lower supported pure unary integer operators."""

        if not expr.prefix and expr.op in {"++", "--"}:
            _raise(expr, "postfix increment/decrement requires sequencing support")
        operand = self.lower_expr(expr.operand)
        if expr.op == "+":
            return operand
        if expr.op == "-":
            zero = self.constant(0, operand.value.type, operand.signed)
            op = arith.SubiOp(zero.value, operand.value, operand.value.type)
            self.append(op)
            return LoweredValue(op.result, operand.signed)
        if expr.op == "~":
            all_ones = self.constant(-1, operand.value.type, operand.signed)
            op = arith.XOrIOp(operand.value, all_ones.value, operand.value.type)
            self.append(op)
            return LoweredValue(op.result, operand.signed)
        if expr.op == "!":
            return self.compare_to_zero(operand, "eq")
        _raise(expr, f"semantic lowering does not yet support unary operator '{expr.op}'")

    def lower_binary(self, op_text: str, lhs_expr: Expr, rhs_expr: Expr, node: object) -> LoweredValue:
        """Lower supported binary integer, logical, and comparison operators."""

        if op_text in {"&&", "||"}:
            lhs = self.as_bool(self.lower_expr(lhs_expr), node)
            rhs = self.as_bool(self.lower_expr(rhs_expr), node)
            op_cls = arith.AndIOp if op_text == "&&" else arith.OrIOp
            op = op_cls(lhs.value, rhs.value, i1)
            self.append(op)
            return LoweredValue(op.result, False)

        if op_text == "%":
            lhs_raw = self.lower_expr(lhs_expr)
            rhs_raw = self.lower_expr(rhs_expr)
            if not isinstance(lhs_raw.value.type, IntegerType) or not isinstance(rhs_raw.value.type, IntegerType):
                _raise(node, "semantic lowering currently supports only integer operations")
            signed = lhs_raw.signed if lhs_raw.signed is not None else rhs_raw.signed
            simplified = _fold_range_preserving_remainder(lhs_raw, rhs_raw)
            if simplified is not None:
                return LoweredValue(simplified, signed)
            lhs, rhs, signed = self.match_values(lhs_raw, rhs_raw, node)
            power_of_two = _constant_positive_power_of_two(rhs.value)
            if not signed and power_of_two is not None:
                return LoweredValue(self.extract_unsigned_remainder(lhs.value, power_of_two), signed)
            op = (arith.RemSIOp if signed else arith.RemUIOp)(lhs.value, rhs.value, lhs.value.type)
            self.append(op)
            return LoweredValue(op.result, signed)

        if op_text == "|":
            concat = self.lower_shift_or_concat(lhs_expr, rhs_expr)
            if concat is not None:
                return concat

        if op_text in {"==", "!=", "<", "<=", ">", ">="}:
            lhs, rhs, signed = self.lower_comparison_operands(lhs_expr, rhs_expr, node)
            predicate = _comparison_predicate(op_text, signed)
            op = arith.CmpiOp(lhs.value, rhs.value, predicate)
            self.append(op)
            return LoweredValue(op.result, False)

        lhs, rhs, signed = self.lower_matching_operands(lhs_expr, rhs_expr, node)

        op_cls: type[Operation]
        if op_text == "+":
            op_cls = arith.AddiOp
        elif op_text == "-":
            op_cls = arith.SubiOp
        elif op_text == "*":
            op_cls = arith.MuliOp
        elif op_text == "/":
            op_cls = arith.DivSIOp if signed else arith.DivUIOp
        elif op_text == "%":
            op_cls = arith.RemSIOp if signed else arith.RemUIOp
        elif op_text == "&":
            op_cls = arith.AndIOp
        elif op_text == "|":
            op_cls = arith.OrIOp
        elif op_text == "^":
            op_cls = arith.XOrIOp
        elif op_text == "<<":
            op_cls = arith.ShLIOp
        elif op_text == ">>":
            op_cls = arith.ShRSIOp if signed else arith.ShRUIOp
        else:
            _raise(node, f"semantic lowering does not yet support binary operator '{op_text}'")
        op = op_cls(lhs.value, rhs.value, lhs.value.type)
        self.append(op)
        return LoweredValue(op.result, signed)

    def lower_assignment(self, expr: AssignmentExpr) -> LoweredValue:
        """Lower assignment to local scalar storage."""

        if not isinstance(expr.lhs, ReferenceExpr):
            _raise(expr, "semantic lowering only supports assignment to local scalar names")
        binding = self.symbols.get(expr.lhs.name)
        if binding is None:
            _raise(expr.lhs, f"unknown CoreDSL symbol '{expr.lhs.name}'")
        if binding.ref is None:
            _raise(expr.lhs, f"CoreDSL symbol '{expr.lhs.name}' is not assignable local storage")
        if expr.op == "=":
            value = self.lower_expr(expr.rhs)
        else:
            base_op = expr.op[:-1]
            current = self.lower_reference(expr.lhs)
            value = self.lower_binary(base_op, expr.lhs, expr.rhs, expr)
            if current.value is value.value:
                _raise(expr, "internal assignment lowering error")
        value = self.coerce(value, binding.type, binding.signed, expr)
        self.append(memref.StoreOp.get(value.value, binding.ref, []))
        binding.initialized = True
        return value

    def lower_conditional(self, expr: ConditionalExpr) -> LoweredValue:
        """Lower ternary conditionals to `arith.select`."""

        cond = self.as_bool(self.lower_expr(expr.cond), expr)
        then_value = self.lower_expr(expr.then_expr)
        else_value = self.lower_expr(expr.else_expr)
        then_value, else_value, signed = self.match_values(then_value, else_value, expr)
        op = arith.SelectOp(cond.value, then_value.value, else_value.value)
        self.append(op)
        return LoweredValue(op.result, signed)

    def lower_cast(self, expr: CastExpr) -> LoweredValue:
        """Lower integer casts with explicit width/sign conversion."""

        value = self.lower_expr(expr.operand)
        if expr.target_type is None:
            return LoweredValue(value.value, expr.signed)
        target_type, signed = _lower_type(expr.target_type)
        assert target_type is not None
        return self.coerce(value, target_type, signed, expr)

    def lower_call(self, expr: CallExpr) -> LoweredValue:
        """Lower calls to declared CoreDSL functions as `func.call`."""

        signature = self.signatures.get(expr.callee)
        if signature is None:
            _raise(expr, f"call to undeclared CoreDSL function '{expr.callee}'")
        if len(signature.inputs) != len(expr.args):
            _raise(expr, f"call to '{expr.callee}' expects {len(signature.inputs)} argument(s), got {len(expr.args)}")
        args: list[SSAValue] = []
        for arg_expr, arg_type, arg_signed in zip(expr.args, signature.inputs, signature.input_signed):
            args.append(self.coerce(self.lower_expr(arg_expr), arg_type, arg_signed, arg_expr).value)
        call = func.CallOp(expr.callee, args, signature.outputs)
        self.append(call)
        if not signature.outputs:
            _raise(expr, f"void function '{expr.callee}' cannot be used as a value")
        return LoweredValue(call.res[0], signature.output_signed)

    def lower_matching_operands(self, lhs_expr: Expr, rhs_expr: Expr, node: object) -> tuple[LoweredValue, LoweredValue, bool | None]:
        """Lower and coerce two operands to one integer type."""

        return self.match_values(self.lower_expr(lhs_expr), self.lower_expr(rhs_expr), node)

    def lower_comparison_operands(self, lhs_expr: Expr, rhs_expr: Expr, node: object) -> tuple[LoweredValue, LoweredValue, bool | None]:
        """Lower comparison operands while keeping fitting constants narrow.

        Role:
        Choose the common integer type for `arith.cmpi` predicates without
        unnecessarily widening decoded instruction fields to the default width of
        literal constants.

        Goal:
        Emit comparisons such as `rd != 0` directly at `i5` instead of building an
        `i5 -> i32` extension solely because the zero literal started life as a
        default-width CoreDSL integer or boolean constant.
        """

        lhs = self.lower_expr(lhs_expr)
        rhs = self.lower_expr(rhs_expr)
        signed = lhs.signed if lhs.signed is not None else rhs.signed
        matched = self.match_constant_to_other_width(lhs, rhs, signed, node)
        if matched is not None:
            return matched
        matched = self.match_constant_to_other_width(rhs, lhs, signed, node)
        if matched is not None:
            rhs_matched, lhs_matched, signed = matched
            return lhs_matched, rhs_matched, signed
        return self.match_values(lhs, rhs, node)

    def match_constant_to_other_width(
        self,
        constant_value: LoweredValue,
        other_value: LoweredValue,
        signed: bool | None,
        node: object,
    ) -> tuple[LoweredValue, LoweredValue, bool | None] | None:
        """Try to coerce one constant to the other operand's integer width.

        Role:
        Preserve narrow field widths for comparisons when the opposite operand is
        a literal that can be represented exactly in that field type.

        Goal:
        Avoid creating redundant extension chains before `arith.cmpi` while still
        falling back to normal widest-type matching when narrowing would change a
        constant value.
        """

        if not isinstance(other_value.value.type, IntegerType):
            _raise(node, "semantic lowering currently supports only integer operations")
        if not isinstance(constant_value.value.type, IntegerType):
            _raise(node, "semantic lowering currently supports only integer operations")
        constant = _constant_int_value(constant_value.value)
        if constant is None:
            return None
        target_type = other_value.value.type
        if not _integer_value_fits_width(constant, int(target_type.width.data)):
            return None
        narrowed = self.constant(constant, target_type, signed)
        return narrowed, LoweredValue(other_value.value, signed), signed

    def lower_shift_or_concat(self, lhs_expr: Expr, rhs_expr: Expr) -> LoweredValue | None:
        """Lower `(hi << width(lo)) | lo` as a bit concat when recognizable.

        Role:
        Detect CoreDSL bit-field assembly idioms in executable expressions, such
        as RV32I `pred << 4 | succ`, before generic arithmetic lowering can narrow
        the shift back to the high operand width.

        Goal:
        Preserve the intended packed bit value explicitly with `comb.concat` and
        avoid misleading shift/or sequences in structured ISS artifacts.
        """

        if not isinstance(lhs_expr, BinaryExpr) or lhs_expr.op != "<<":
            return None
        shift = _constant_int_expr_or_none(lhs_expr.rhs)
        if shift is None or shift < 0:
            return None
        high = self.lower_expr(lhs_expr.lhs)
        low = self.lower_expr(rhs_expr)
        if not isinstance(high.value.type, IntegerType) or not isinstance(low.value.type, IntegerType):
            return None
        low_width = int(low.value.type.width.data)
        if shift != low_width:
            return None
        concat_type = IntegerType(int(high.value.type.width.data) + low_width)
        concat = comb.ConcatOp([high.value, low.value], concat_type)
        self.append(concat)
        signed = high.signed if high.signed is not None else low.signed
        return LoweredValue(concat.result, signed)

    def match_values(self, lhs: LoweredValue, rhs: LoweredValue, node: object) -> tuple[LoweredValue, LoweredValue, bool | None]:
        """Coerce two integer values to a common type for one operation."""

        lhs_type = lhs.value.type
        rhs_type = rhs.value.type
        if not isinstance(lhs_type, IntegerType) or not isinstance(rhs_type, IntegerType):
            _raise(node, "semantic lowering currently supports only integer operations")
        signed = lhs.signed if lhs.signed is not None else rhs.signed
        width = max(lhs_type.width.data, rhs_type.width.data)
        target = IntegerType(width)
        return self.coerce(lhs, target, signed, node), self.coerce(rhs, target, signed, node), signed

    def coerce(self, value: LoweredValue, target_type: Attribute, target_signed: bool | None, node: object) -> LoweredValue:
        """Coerce an integer value to an expected xDSL integer type."""

        if value.value.type == target_type:
            return LoweredValue(value.value, target_signed if target_signed is not None else value.signed)
        if not isinstance(value.value.type, IntegerType) or not isinstance(target_type, IntegerType):
            _raise(node, f"cannot coerce {value.value.type} to {target_type}")
        source_width = value.value.type.width.data
        target_width = target_type.width.data
        if source_width == target_width:
            return LoweredValue(value.value, target_signed if target_signed is not None else value.signed)
        if source_width < target_width:
            op = arith.ExtSIOp(value.value, target_type) if value.signed else arith.ExtUIOp(value.value, target_type)
        else:
            op = arith.TruncIOp(value.value, target_type)
        self.append(op)
        return LoweredValue(op.result, target_signed if target_signed is not None else value.signed)

    def as_bool(self, value: LoweredValue, node: object) -> LoweredValue:
        """Convert an integer value to CoreDSL truth semantics as i1."""

        if value.value.type == i1:
            return LoweredValue(value.value, False)
        return self.compare_to_zero(value, "ne", node)

    def compare_to_zero(self, value: LoweredValue, predicate: str, node: object | None = None) -> LoweredValue:
        """Emit `arith.cmpi` against a zero constant."""

        zero = self.constant(0, value.value.type, value.signed)
        op = arith.CmpiOp(value.value, zero.value, predicate)
        self.append(op)
        return LoweredValue(op.result, False)

    def constant(self, value: int, value_type: Attribute, signed: bool | None) -> LoweredValue:
        """Emit an integer constant with the requested target type."""

        if not isinstance(value_type, IntegerType):
            raise CoreDSLLoweringError(f"cannot materialize integer constant for non-integer type {value_type}")
        op = arith.ConstantOp(IntegerAttr(value, value_type, truncate_bits=True), value_type)
        self.append(op)
        return LoweredValue(op.result, signed)

    def extract_unsigned_remainder(self, value: SSAValue, modulus: int) -> SSAValue:
        """Lower unsigned `% modulus` to a low-bit extract when possible.

        Role:
        Replace power-of-two unsigned remainder operations with explicit bit
        selection in the CoreDSL semantic lowering path.

        Goal:
        Avoid non-speculatable `arith.remui` in generated ISS artifacts for common
        alignment checks such as `% 4`, while preserving the original result type
        expected by surrounding arithmetic and comparisons.
        """

        if not isinstance(value.type, IntegerType):
            raise CoreDSLLoweringError(f"cannot extract unsigned remainder from non-integer type {value.type}")
        width = modulus.bit_length() - 1
        if width <= 0:
            return self.constant(0, value.type, False).value
        extract = comb.ExtractOp(value, IntegerAttr(0, i32), IntegerType(width))
        self.append(extract)
        if extract.result.type == value.type:
            return extract.result
        extend = arith.ExtUIOp(extract.result, value.type)
        self.append(extend)
        return extend.result

    def append(self, op: Operation) -> None:
        """Append one operation to the current function block."""

        self.block.add_op(op)

    def new_block(self) -> Block:
        """Create a new block owned by this function body."""

        block = Block()
        self.blocks.append(block)
        return block


def _comparison_predicate(op_text: str, signed: bool | None) -> str:
    """Map CoreDSL comparison operators to arith.cmpi predicates."""

    if op_text == "==":
        return "eq"
    if op_text == "!=":
        return "ne"
    prefix = "s" if signed else "u"
    return {
        "<": f"{prefix}lt",
        "<=": f"{prefix}le",
        ">": f"{prefix}gt",
        ">=": f"{prefix}ge",
    }[op_text]


def _fold_range_preserving_remainder(lhs: LoweredValue, rhs: LoweredValue) -> SSAValue | None:
    """Return `lhs` when typed ranges prove `lhs % rhs == lhs`.

    Role:
    Remove redundant CoreDSL modulo operations introduced by source patterns such
    as RV32I `rd % RFS`, where a decoded field has a fixed bit width and the
    modulus is a positive constant equal to the architectural register-file size.

    Goal:
    Preserve CoreDSL semantics while avoiding generated `remui`/`remsi` artifacts
    when the typed SSA value range proves the remainder operation is an identity.
    """

    modulus = _constant_positive_int(rhs.value)
    if modulus is None:
        return None
    bound = _integer_abs_bound(lhs.value, lhs.signed)
    if bound is None or bound > modulus:
        return None
    return lhs.value


def _constant_positive_int(value: SSAValue) -> int | None:
    """Return a positive integer constant value carried by one SSA value.

    Role:
    Inspect the typed defining operation of a candidate modulo divisor without
    looking at printed MLIR.

    Goal:
    Restrict remainder identity folding to explicit positive constants, avoiding
    any change to division-by-zero or data-dependent modulo behavior.
    """

    constant = _constant_int_value(value)
    return constant if constant is not None and constant > 0 else None


def _constant_int_value(value: SSAValue) -> int | None:
    """Return an integer constant carried by one SSA value, if present.

    Role:
    Inspect the defining operation of an SSA value to identify literal operands
    using typed xDSL operation and attribute classes.

    Goal:
    Support local, semantics-preserving simplifications without parsing printed
    MLIR or guessing from SSA names.
    """

    owner = value.owner
    if not isinstance(owner, arith.ConstantOp):
        return None
    attr = owner.value
    if not isinstance(attr, IntegerAttr):
        return None
    return int(attr.value.data)


def _integer_value_fits_width(value: int, width: int) -> bool:
    """Return whether one integer value fits exactly in a signless width.

    Role:
    Provide a conservative representability check before narrowing constants for
    comparisons.

    Goal:
    Allow common non-negative constants such as `0` to match narrow decoded fields
    while rejecting values that would require truncation.
    """

    return -(1 << (width - 1)) <= value < (1 << width)


def _constant_positive_power_of_two(value: SSAValue) -> int | None:
    """Return a positive power-of-two integer constant carried by one SSA value.

    Role:
    Identify unsigned modulo operations that can be represented as low-bit
    extraction without relying on textual MLIR patterns.

    Goal:
    Keep `% 2^n` lowering precise and avoid changing non-constant or non-power of
    two remainder semantics.
    """

    constant = _constant_positive_int(value)
    if constant is None or constant & (constant - 1):
        return None
    return constant


def _integer_abs_bound(value: SSAValue, signed: bool | None) -> int | None:
    """Return a conservative absolute bound for one integer SSA value.

    Role:
    Prove that an integer value is already smaller than a positive modulo divisor,
    including common explicit extensions from decoded bit fields.

    Goal:
    Keep modulo folding local and sound: for unsigned values the bound is the
    exclusive upper bound, and for signed values it is an inclusive absolute bound
    large enough to cover the negative endpoint.
    """

    if not isinstance(value.type, IntegerType):
        return None
    owner = value.owner
    if isinstance(owner, arith.ExtUIOp) and isinstance(owner.input.type, IntegerType):
        return 1 << int(owner.input.type.width.data)
    if isinstance(owner, arith.ExtSIOp) and isinstance(owner.input.type, IntegerType):
        return 1 << (int(owner.input.type.width.data) - 1)
    width = int(value.type.width.data)
    if signed:
        return 1 << (width - 1)
    return 1 << width


def _constant_case_value(label: SwitchLabel) -> int:
    """Evaluate the integer constant required by a CoreDSL switch case label."""

    if label.value is None:
        _raise(label, "case label is missing its value")
    return _constant_int_expr(label.value)


def _constant_int_expr_or_none(expr: Expr) -> int | None:
    """Evaluate a small integer constant expression, returning `None` on failure.

    Role:
    Support local expression-shape optimizations that should simply decline when
    a shift amount is not statically known.

    Goal:
    Avoid turning an optional simplification into a lowering error for otherwise
    valid dynamic expressions.
    """

    try:
        return _constant_int_expr(expr)
    except CoreDSLLoweringError:
        return None


def _constant_int_expr(expr: Expr) -> int:
    """Evaluate the small integer-constant subset accepted in switch labels."""

    if isinstance(expr, IntLiteralExpr):
        return expr.value
    if isinstance(expr, CharLiteralExpr):
        return expr.value
    if isinstance(expr, BoolLiteralExpr):
        return 1 if expr.value else 0
    if isinstance(expr, UnaryExpr):
        value = _constant_int_expr(expr.operand)
        if expr.op == "+":
            return value
        if expr.op == "-":
            return -value
        if expr.op == "~":
            return ~value
    _raise(expr, "switch case labels must be integer constants")


def _clone_symbols(symbols: dict[str, SymbolBinding]) -> dict[str, SymbolBinding]:
    """Clone symbol metadata for branch-local semantic analysis.

    SSA values and memref handles are intentionally shared; only mutable binding
    metadata, such as definite-initialization state, is copied per branch.
    """

    return {
        name: SymbolBinding(
            type=binding.type,
            signed=binding.signed,
            value=binding.value,
            ref=binding.ref,
            initialized=binding.initialized,
        )
        for name, binding in symbols.items()
    }


def _raise(node: object, message: str) -> None:
    """Raise a source-located semantic lowering diagnostic."""

    span = getattr(node, "span", None)
    if span is None:
        raise CoreDSLLoweringError(message)
    path = f"{span.path}:" if span.path is not None else ""
    raise CoreDSLLoweringError(f"{path}{span.line}:{span.column}: {message}")


__all__ = [
    "CoreDSLLoweringError",
    "lower_function_to_func",
    "lower_instruction_to_func",
    "lower_source_to_semantic_module",
]
