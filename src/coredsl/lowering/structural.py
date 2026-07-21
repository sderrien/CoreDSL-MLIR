"""Lower CoreDSL AST nodes to the CoreDSL xDSL dialect.

Role:
Turn the parser's typed AST into xDSL operations and attributes that preserve
the ISA description's structure and behavior semantics.

Goal:
Keep the CoreDSL frontend typed end-to-end: lowering records declarations,
encodings, expressions, and control-flow statements as CoreDSL dialect objects
instead of serializing them back to source text for later recovery.
"""

from __future__ import annotations

from pathlib import Path
import sys
from typing import Iterable

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.dialects.builtin import ArrayAttr, IntegerAttr, IntegerType, ModuleOp, NoneAttr, StringAttr, i1
from xdsl.ir import Attribute as XdslAttribute
from xdsl.ir import Block, Operation, Region

from coredsl.parser.ast import (
    AlwaysBlock,
    AssignmentExpr,
    Attribute,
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
    DesignatedInitializer,
    Designator,
    DoWhileStatement,
    EncodingEntry,
    EncodingField,
    EncodingValue,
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
    SliceExpr,
    SwitchGroup,
    SwitchLabel,
    SwitchStatement,
    TypeSpec,
    UnaryExpr,
    WhileStatement,
)

from coredsl.ir.dialect import (
    AlwaysOp,
    AttributeAttr,
    BreakOp,
    ContinueOp,
    DeclarationOp,
    DeclaratorAttr,
    DoWhileOp,
    ElseOp,
    EncodingAttr,
    ExprAttr,
    ExprStatementOp,
    ForOp,
    FunctionOp,
    IfBranchOp,
    IfOp,
    ImportOp,
    InitializerAttr,
    InstructionOp,
    IsaOp,
    ParameterAttr,
    ProgramOp,
    ReturnOp,
    SectionOp,
    SpawnOp,
    SwitchCaseOp,
    SwitchOp,
    TypeSpecAttr,
    WhileOp,
)


def lower_source_to_program(source: SourceFile) -> ProgramOp:
    """Lower one parsed CoreDSL file into a top-level `coredsl.program` op."""

    ops: list[Operation] = [_lower_import(imp) for imp in source.imports]
    ops.extend(_lower_isa(isa) for isa in source.definitions)
    return ProgramOp(_region_from_ops(ops))


def lower_source_to_module(source: SourceFile) -> ModuleOp:
    """Wrap the CoreDSL program in a builtin module for xDSL tooling."""

    return ModuleOp([lower_source_to_program(source)])


def _region_from_ops(ops: Iterable[Operation] = ()) -> Region:
    """Create a single-block no-terminator region for structural CoreDSL ops."""

    return Region(Block(list(ops)))


def _empty_region() -> Region:
    """Create an empty region for declarations without bodies."""

    return _region_from_ops()


def _optional_expr(expr: Expr | None) -> XdslAttribute | None:
    """Lower an optional expression to an optional xDSL attribute."""

    return _lower_expr(expr) if expr is not None else None


def _lower_import(imp: ImportDecl) -> ImportOp:
    """Lower one import directive."""

    return ImportOp(imp.uri)


def _lower_isa(isa: IsaDef) -> IsaOp:
    """Lower an instruction-set or core definition."""

    return IsaOp(kind=isa.kind, isa_name=isa.name, related=isa.related, body=_region_from_ops(_lower_section(section) for section in isa.sections))


def _lower_section(section: Section) -> SectionOp:
    """Lower a CoreDSL section and all of its typed entries."""

    return SectionOp(kind=section.kind, attrs=[_lower_attribute(attr) for attr in section.attributes], body=_region_from_ops(_lower_section_item(item) for item in section.items))


def _lower_section_item(item: Declaration | ExprStatement | FunctionDef | InstructionDef | AlwaysBlock) -> Operation:
    """Lower one item from a CoreDSL section."""

    if isinstance(item, Declaration):
        return _lower_declaration(item)
    if isinstance(item, ExprStatement):
        return ExprStatementOp(_lower_expr(item.expr))
    if isinstance(item, FunctionDef):
        body = _lower_block_items(item.body.items) if item.body is not None else _empty_region()
        return FunctionOp(
            extern=item.extern,
            return_type=_lower_type(item.return_type),
            function_name=item.name,
            parameters=[_lower_parameter(param) for param in item.parameters],
            attrs=[_lower_attribute(attr) for attr in item.attributes],
            body=body,
        )
    if isinstance(item, InstructionDef):
        body = _lower_statement_region(item.behavior) if item.behavior is not None else _empty_region()
        return InstructionOp(
            instruction_name=item.name,
            attrs=[_lower_attribute(attr) for attr in item.attributes],
            encoding=[_lower_encoding(entry) for entry in item.encoding],
            mnemonic=item.mnemonic,
            assembly=item.assembly,
            body=body,
        )
    if isinstance(item, AlwaysBlock):
        body = _lower_block_items(item.body.items) if item.body is not None else _empty_region()
        return AlwaysOp(block_name=item.name, attrs=[_lower_attribute(attr) for attr in item.attributes], body=body)
    raise TypeError(f"unsupported CoreDSL section item: {type(item)!r}")


def _lower_statement_region(stmt: Statement) -> Region:
    """Lower a statement to a region, flattening braces into their contained ops."""

    if isinstance(stmt, BlockStatement):
        return _lower_block_items(stmt.items)
    return _region_from_ops([_lower_statement(stmt)])


def _lower_block_items(items: Iterable[BlockItem]) -> Region:
    """Lower declaration/statement items from a CoreDSL block."""

    return _region_from_ops(_lower_block_item(item) for item in items)


def _lower_block_item(item: BlockItem) -> Operation:
    """Lower one block declaration or behavior statement."""

    if isinstance(item, Declaration):
        return _lower_declaration(item)
    return _lower_statement(item)


def _lower_statement(stmt: Statement) -> Operation:
    """Lower one CoreDSL behavior statement."""

    if isinstance(stmt, BlockStatement):
        return SpawnOp(_lower_block_items(stmt.items))
    if isinstance(stmt, ExprStatement):
        return ExprStatementOp(_lower_expr(stmt.expr))
    if isinstance(stmt, IfStatement):
        ops: list[Operation] = []
        for cond, branch_stmt in stmt.branches:
            ops.append(IfBranchOp(_lower_expr(cond), _lower_statement_region(branch_stmt)))
        if stmt.else_stmt is not None:
            ops.append(ElseOp(_lower_statement_region(stmt.else_stmt)))
        return IfOp(_region_from_ops(ops))
    if isinstance(stmt, WhileStatement):
        return WhileOp(_lower_expr(stmt.cond), _lower_statement_region(stmt.body))
    if isinstance(stmt, DoWhileStatement):
        return DoWhileOp(_lower_expr(stmt.cond), _lower_statement_region(stmt.body))
    if isinstance(stmt, ForStatement):
        init_ops = [_lower_declaration(stmt.init_decl)] if stmt.init_decl is not None else []
        return ForOp(
            init_expr=_optional_expr(stmt.init_expr),
            cond=_optional_expr(stmt.cond),
            step=[_lower_expr(expr) for expr in stmt.step],
            init=_region_from_ops(init_ops),
            body=_lower_statement_region(stmt.body),
        )
    if isinstance(stmt, SwitchStatement):
        return SwitchOp(_lower_expr(stmt.cond), _region_from_ops(_lower_switch_group(group) for group in stmt.groups))
    if isinstance(stmt, ReturnStatement):
        return ReturnOp(_optional_expr(stmt.expr))
    if isinstance(stmt, BreakStatement):
        return BreakOp()
    if isinstance(stmt, ContinueStatement):
        return ContinueOp()
    if isinstance(stmt, SpawnStatement):
        return SpawnOp(_lower_statement_region(stmt.stmt))
    raise TypeError(f"unsupported CoreDSL statement: {type(stmt)!r}")


def _lower_switch_group(group: SwitchGroup) -> SwitchCaseOp:
    """Lower a switch label group and its statements."""

    return SwitchCaseOp(labels=[_lower_switch_label(label) for label in group.labels], body=_region_from_ops(_lower_statement(stmt) for stmt in group.statements))


def _lower_switch_label(label: SwitchLabel) -> ExprAttr:
    """Lower a switch case/default label to an expression-like attribute."""

    if label.kind == "default":
        return ExprAttr.get("switch_default")
    if label.value is None:
        raise ValueError("case label is missing its value")
    return ExprAttr.get("switch_case", children=[_lower_expr(label.value)])


def _lower_declaration(decl: Declaration) -> DeclarationOp:
    """Lower a typed CoreDSL declaration."""

    return DeclarationOp(
        storage=decl.storage,
        qualifiers=decl.qualifiers,
        attrs=[_lower_attribute(attr) for attr in decl.attributes],
        type_spec=_lower_type(decl.type_spec),
        declarators=[_lower_declarator(declarator) for declarator in decl.declarators],
    )


def _lower_type(type_spec: TypeSpec) -> TypeSpecAttr:
    """Lower a CoreDSL type specifier while preserving width expressions."""

    width: XdslAttribute | None
    if isinstance(type_spec.width, int):
        width = IntegerAttr(type_spec.width, IntegerType(64), truncate_bits=True)
    elif type_spec.width is None:
        width = None
    else:
        width = _lower_expr(type_spec.width)
    return TypeSpecAttr.get(type_spec.kind, type_name=type_spec.name or "", signed=type_spec.signed, width=width, ptr=type_spec.ptr)


def _lower_attribute(attr: Attribute) -> AttributeAttr:
    """Lower a parsed CoreDSL `[[...]]` attribute."""

    return AttributeAttr.get(attr.name, [_lower_expr(param) for param in attr.params])


def _lower_parameter(param: ParameterDecl) -> ParameterAttr:
    """Lower one function parameter declaration."""

    return ParameterAttr.get(_lower_type(param.type_spec), _lower_declarator(param.declarator) if param.declarator is not None else None)


def _lower_declarator(declarator: Declarator) -> DeclaratorAttr:
    """Lower a CoreDSL declarator and its initializer."""

    initializer = _lower_initializer(declarator.initializer) if declarator.initializer is not None else None
    return DeclaratorAttr.get(
        declarator.name,
        [_lower_expr(dim) for dim in declarator.dimensions],
        [_lower_attribute(attr) for attr in declarator.attributes],
        initializer,
    )


def _lower_initializer(initializer: Initializer) -> InitializerAttr:
    """Lower scalar, list, or designated initializer syntax."""

    if isinstance(initializer, ExprInitializer):
        return InitializerAttr.get("expr", children=[_lower_expr(initializer.expr)])
    if isinstance(initializer, ListInitializer):
        return InitializerAttr.get("list", children=[_lower_initializer(item) for item in initializer.items])
    if isinstance(initializer, DesignatedInitializer):
        return InitializerAttr.get("designated", children=[*(_lower_designator(designator) for designator in initializer.designators), _lower_initializer(initializer.value)])
    raise TypeError(f"unsupported CoreDSL initializer: {type(initializer)!r}")


def _lower_designator(designator: Designator) -> ExprAttr:
    """Lower an initializer designator to a structured attribute."""

    if designator.kind == "field":
        return ExprAttr.get("designator_field", StringAttr(designator.field_name or ""))
    if designator.index is None:
        raise ValueError("index designator is missing its index expression")
    return ExprAttr.get("designator_index", children=[_lower_expr(designator.index)])


def _lower_encoding(entry: EncodingEntry) -> EncodingAttr:
    """Lower one instruction encoding entry."""

    if isinstance(entry, EncodingValue):
        return EncodingAttr.fixed(entry.value, entry.width)
    if isinstance(entry, EncodingField):
        return EncodingAttr.field(entry.name, entry.left, entry.right)
    raise TypeError(f"unsupported CoreDSL encoding entry: {type(entry)!r}")


def _lower_expr(expr: Expr) -> ExprAttr:
    """Lower a CoreDSL expression to a recursive expression attribute."""

    if isinstance(expr, ReferenceExpr):
        return ExprAttr.get("reference", StringAttr(expr.name))
    if isinstance(expr, IntLiteralExpr):
        return ExprAttr.get("int", IntegerAttr(expr.value, IntegerType(expr.width), truncate_bits=True))
    if isinstance(expr, FloatLiteralExpr):
        return ExprAttr.get("float", StringAttr(expr.value))
    if isinstance(expr, BoolLiteralExpr):
        return ExprAttr.get("bool", IntegerAttr(1 if expr.value else 0, i1))
    if isinstance(expr, CharLiteralExpr):
        return ExprAttr.get("char", IntegerAttr(expr.value, IntegerType(8), truncate_bits=True))
    if isinstance(expr, StringLiteralExpr):
        return ExprAttr.get("string", StringAttr(expr.value))
    if isinstance(expr, UnaryExpr):
        prefix = "prefix" if expr.prefix else "postfix"
        return ExprAttr.get("unary", StringAttr(f"{prefix}:{expr.op}"), [_lower_expr(expr.operand)])
    if isinstance(expr, BinaryExpr):
        return ExprAttr.get("binary", StringAttr(expr.op), [_lower_expr(expr.lhs), _lower_expr(expr.rhs)])
    if isinstance(expr, AssignmentExpr):
        return ExprAttr.get("assignment", StringAttr(expr.op), [_lower_expr(expr.lhs), _lower_expr(expr.rhs)])
    if isinstance(expr, ConditionalExpr):
        return ExprAttr.get("conditional", children=[_lower_expr(expr.cond), _lower_expr(expr.then_expr), _lower_expr(expr.else_expr)])
    if isinstance(expr, CallExpr):
        return ExprAttr.get("call", StringAttr(expr.callee), [_lower_expr(arg) for arg in expr.args])
    if isinstance(expr, MemberExpr):
        return ExprAttr.get("member", StringAttr(f"{expr.op}{expr.member}"), [_lower_expr(expr.base)])
    if isinstance(expr, IndexExpr):
        return ExprAttr.get("index", children=[_lower_expr(expr.base), _lower_expr(expr.index)])
    if isinstance(expr, CastExpr):
        cast_target: XdslAttribute = _lower_type(expr.target_type) if expr.target_type is not None else StringAttr("signed" if expr.signed else "unsigned")
        return ExprAttr.get("cast", cast_target, [_lower_expr(expr.operand)])
    if isinstance(expr, SliceExpr):
        children: list[XdslAttribute] = [_lower_expr(expr.base), _lower_expr(expr.left)]
        children.append(_lower_expr(expr.right) if expr.right is not None else NoneAttr())
        return ExprAttr.get("slice", children=children)
    raise TypeError(f"unsupported CoreDSL expression: {type(expr)!r}")


__all__ = ["lower_source_to_module", "lower_source_to_program"]
