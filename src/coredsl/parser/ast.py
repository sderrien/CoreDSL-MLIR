"""Typed CoreDSL abstract syntax tree.

Role:
Represent CoreDSL source as structured Python objects before it is lowered to
xDSL.  This module is intentionally independent from xDSL so parser tests,
semantic analysis, and future import handling can all share the same tree.

Goal:
Avoid recovering semantics from raw text.  Every CoreDSL construct that affects
ISA structure or behavior has a typed node: types, declarations, encodings,
expressions, statements, functions, instructions, and top-level ISA objects.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from pathlib import Path
from typing import Literal


@dataclass(frozen=True)
class SourceSpan:
    """Source location carried by AST nodes for diagnostics and provenance."""

    path: Path | None
    start: int
    end: int
    line: int
    column: int


@dataclass(frozen=True)
class AstNode:
    """Base class for AST nodes that originate from source text."""

    span: SourceSpan


@dataclass(frozen=True)
class TypeSpec(AstNode):
    """CoreDSL type specifier.

    `kind` is one of `int`, `float`, `bool`, `void`, `struct`, `union`, `enum`,
    or `named`.  Integer widths may be either a Python integer or an expression
    when the width depends on a named constant.  `ptr` carries CoreDSL `*` and
    `&` suffixes without collapsing their distinct aliasing meaning.
    """

    kind: str
    signed: bool | None = None
    width: int | Expr | None = None
    name: str | None = None
    ptr: Literal["*", "&"] | None = None


@dataclass(frozen=True)
class Attribute(AstNode):
    """One CoreDSL `[[name(...params...)]]` attribute."""

    name: str
    params: list[Expr] = field(default_factory=list)


@dataclass(frozen=True)
class ImportDecl(AstNode):
    """One top-level CoreDSL import directive."""

    uri: str


@dataclass(frozen=True)
class Initializer(AstNode):
    """Base class for scalar and aggregate initializer syntax."""


@dataclass(frozen=True)
class ExprInitializer(Initializer):
    """Initializer containing one expression."""

    expr: Expr


@dataclass(frozen=True)
class ListInitializer(Initializer):
    """Initializer containing a nested initializer list."""

    items: list[Initializer]


@dataclass(frozen=True)
class DesignatedInitializer(Initializer):
    """Initializer with C-style designators such as `[0] = ...` or `.x = ...`."""

    designators: list[Designator]
    value: Initializer


@dataclass(frozen=True)
class Designator(AstNode):
    """One initializer designator."""

    kind: Literal["index", "field"]
    index: Expr | None = None
    field_name: str | None = None


@dataclass(frozen=True)
class Declarator(AstNode):
    """One declarator after a common declaration type."""

    name: str
    dimensions: list[Expr] = field(default_factory=list)
    attributes: list[Attribute] = field(default_factory=list)
    initializer: Initializer | None = None


@dataclass(frozen=True)
class ParameterDecl(AstNode):
    """One function parameter declaration."""

    type_spec: TypeSpec
    declarator: Declarator | None = None


@dataclass(frozen=True)
class Declaration(AstNode):
    """CoreDSL declaration used in architectural state or behavior blocks."""

    storage: list[str]
    qualifiers: list[str]
    attributes: list[Attribute]
    type_spec: TypeSpec
    declarators: list[Declarator]


@dataclass(frozen=True)
class EncodingEntry(AstNode):
    """Base class for instruction encoding entries."""


@dataclass(frozen=True)
class EncodingValue(EncodingEntry):
    """Fixed bit value in an instruction encoding."""

    value: int
    width: int
    raw: str


@dataclass(frozen=True)
class EncodingField(EncodingEntry):
    """Named instruction field slice in an instruction encoding."""

    name: str
    left: int
    right: int


@dataclass(frozen=True)
class Expr(AstNode):
    """Base class for CoreDSL expressions."""


@dataclass(frozen=True)
class ReferenceExpr(Expr):
    """Named reference to a scalar, field, constant, memory, or function."""

    name: str


@dataclass(frozen=True)
class IntLiteralExpr(Expr):
    """Integer literal with decoded value and inferred or explicit width."""

    value: int
    width: int
    raw: str


@dataclass(frozen=True)
class FloatLiteralExpr(Expr):
    """Floating literal."""

    value: str


@dataclass(frozen=True)
class BoolLiteralExpr(Expr):
    """Boolean literal."""

    value: bool


@dataclass(frozen=True)
class CharLiteralExpr(Expr):
    """Character literal decoded as one byte-sized integer value."""

    value: int
    raw: str


@dataclass(frozen=True)
class StringLiteralExpr(Expr):
    """String literal payload without surrounding quotes."""

    value: str


@dataclass(frozen=True)
class UnaryExpr(Expr):
    """Unary expression such as `!x`, `~x`, `++x`, or `x++`."""

    op: str
    operand: Expr
    prefix: bool = True


@dataclass(frozen=True)
class BinaryExpr(Expr):
    """Binary expression such as `a + b` or `x << n`."""

    op: str
    lhs: Expr
    rhs: Expr


@dataclass(frozen=True)
class AssignmentExpr(Expr):
    """Assignment or compound assignment expression."""

    op: str
    lhs: Expr
    rhs: Expr


@dataclass(frozen=True)
class ConditionalExpr(Expr):
    """Ternary conditional expression."""

    cond: Expr
    then_expr: Expr
    else_expr: Expr


@dataclass(frozen=True)
class CallExpr(Expr):
    """Function call expression."""

    callee: str
    args: list[Expr]


@dataclass(frozen=True)
class MemberExpr(Expr):
    """Member access expression using `.` or `->`."""

    base: Expr
    op: Literal[".", "->"]
    member: str


@dataclass(frozen=True)
class IndexExpr(Expr):
    """Indexing expression `base[index]`."""

    base: Expr
    index: Expr


@dataclass(frozen=True)
class SliceExpr(Expr):
    """Slice expression `base[left:right]`."""

    base: Expr
    left: Expr
    right: Expr | None


@dataclass(frozen=True)
class CastExpr(Expr):
    """Type cast expression."""

    target_type: TypeSpec | None
    signed: bool | None
    operand: Expr


@dataclass(frozen=True)
class Statement(AstNode):
    """Base class for behavior statements."""


BlockItem = Declaration | Statement


@dataclass(frozen=True)
class BlockStatement(Statement):
    """Statement block containing declarations and statements."""

    items: list[BlockItem]


@dataclass(frozen=True)
class ExprStatement(Statement):
    """Statement containing one expression."""
    expr: Expr


@dataclass(frozen=True)
class IfStatement(Statement):
    """If/else-if/else statement."""

    branches: list[tuple[Expr, Statement]]
    else_stmt: Statement | None = None


@dataclass(frozen=True)
class WhileStatement(Statement):
    """While loop."""

    cond: Expr
    body: Statement


@dataclass(frozen=True)
class DoWhileStatement(Statement):
    """Do-while loop."""

    body: Statement
    cond: Expr


@dataclass(frozen=True)
class ForStatement(Statement):
    """For loop with parsed initializer, condition, and step expressions."""

    init_decl: Declaration | None
    init_expr: Expr | None
    cond: Expr | None
    step: list[Expr]
    body: Statement


@dataclass(frozen=True)
class SwitchLabel(AstNode):
    """One switch label."""

    kind: Literal["case", "default"]
    value: Expr | None = None


@dataclass(frozen=True)
class SwitchGroup(AstNode):
    """One group of labels and statements inside a switch."""

    labels: list[SwitchLabel]
    statements: list[Statement]


@dataclass(frozen=True)
class SwitchStatement(Statement):
    """Switch statement."""

    cond: Expr
    groups: list[SwitchGroup]


@dataclass(frozen=True)
class ReturnStatement(Statement):
    """Return statement."""

    expr: Expr | None = None


@dataclass(frozen=True)
class BreakStatement(Statement):
    """Break statement."""


@dataclass(frozen=True)
class ContinueStatement(Statement):
    """Continue statement."""


@dataclass(frozen=True)
class SpawnStatement(Statement):
    """Spawn statement."""

    stmt: Statement


@dataclass(frozen=True)
class SectionItem(AstNode):
    """Base class for items that appear inside a CoreDSL section."""


@dataclass(frozen=True)
class FunctionDef(SectionItem):
    """CoreDSL function declaration or definition."""

    extern: bool
    return_type: TypeSpec
    name: str
    parameters: list[ParameterDecl] = field(default_factory=list)
    attributes: list[Attribute] = field(default_factory=list)
    body: BlockStatement | None = None


@dataclass(frozen=True)
class InstructionDef(SectionItem):
    """CoreDSL instruction definition."""
    name: str
    attributes: list[Attribute] = field(default_factory=list)
    encoding: list[EncodingEntry] = field(default_factory=list)
    mnemonic: str | None = None
    assembly: str | None = None
    behavior: Statement | None = None


@dataclass(frozen=True)
class AlwaysBlock(SectionItem):
    """CoreDSL always block."""
    name: str
    attributes: list[Attribute] = field(default_factory=list)
    body: BlockStatement | None = None


SectionEntry = Declaration | ExprStatement | FunctionDef | InstructionDef | AlwaysBlock


@dataclass(frozen=True)
class Section(AstNode):
    """One CoreDSL ISA section."""
    kind: Literal["architectural_state", "functions", "instructions", "always"]
    attributes: list[Attribute]
    items: list[SectionEntry]


@dataclass(frozen=True)
class IsaDef(AstNode):
    """Top-level CoreDSL `InstructionSet` or `Core` definition."""
    kind: Literal["InstructionSet", "Core"]
    name: str
    related: list[str]
    sections: list[Section]


@dataclass(frozen=True)
class SourceFile:
    """Whole parsed CoreDSL file."""
    path: Path | None
    imports: list[ImportDecl]
    definitions: list[IsaDef]
    text: str
