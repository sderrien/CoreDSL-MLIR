"""Typed CoreDSL ISS model extraction.

Role:
Turn the parsed CoreDSL ISA AST into a compact instruction-set simulator model:
architectural state objects, instruction encodings, decode masks/matches, and
named instruction-field slices.

Goal:
Keep CPU generation typed and deterministic.  Later OHLS lowering consumes this
model directly instead of recovering decode information from CoreDSL source text
or printed MLIR/OHLS text.
"""

from __future__ import annotations

from dataclasses import dataclass, replace
from typing import Iterable, Mapping

from xdsl.dialects.builtin import IntegerType, i1
from xdsl.ir import Attribute

from coredsl.parser.ast import (
    AssignmentExpr,
    BinaryExpr,
    BoolLiteralExpr,
    CastExpr,
    Declaration,
    Declarator,
    EncodingEntry,
    EncodingField,
    EncodingValue,
    Expr,
    ExprInitializer,
    ExprStatement,
    Initializer,
    InstructionDef,
    IntLiteralExpr,
    IsaDef,
    ListInitializer,
    ReferenceExpr,
    SourceFile,
    TypeSpec,
    UnaryExpr,
)

from coredsl.lowering.semantic import CoreDSLLoweringError


@dataclass(frozen=True)
class StateSpec:
    """Architectural state storage description consumed by OHLS CPU lowering."""

    name: str
    type: Attribute
    signed: bool | None
    depth: int
    init_values: tuple[int, ...]
    declaration: Declaration
    declarator: Declarator


@dataclass(frozen=True)
class FieldSegment:
    """One physical segment of a logical instruction field.

    CoreDSL encodings may split one logical field over multiple non-contiguous
    instruction slices, for example the RISC-V branch immediate.  Each segment
    records both where its bits came from in the fetched instruction and where
    those bits belong in the logical decoded field value.
    """

    declared_left: int
    declared_right: int
    instr_low: int
    width: int
    entry: EncodingField

    @property
    def instr_high(self) -> int:
        """Return the inclusive high bit in the fetched instruction word."""

        return self.instr_low + self.width - 1

    @property
    def logical_low(self) -> int:
        """Return the low bit position in the logical CoreDSL field value."""

        return min(self.declared_left, self.declared_right)

    @property
    def logical_high(self) -> int:
        """Return the high bit position in the logical CoreDSL field value."""

        return max(self.declared_left, self.declared_right)


@dataclass(frozen=True)
class FieldSpec:
    """Logical instruction field assembled from one or more physical segments."""

    name: str
    segments: tuple[FieldSegment, ...]

    @property
    def declared_left(self) -> int:
        """Return the declared left bound for single-segment compatibility."""

        return self.segments[0].declared_left

    @property
    def declared_right(self) -> int:
        """Return the declared right bound for single-segment compatibility."""

        return self.segments[0].declared_right

    @property
    def instr_low(self) -> int:
        """Return the lowest physical instruction bit used by this field."""

        return min(segment.instr_low for segment in self.segments)

    @property
    def instr_high(self) -> int:
        """Return the highest physical instruction bit used by this field."""

        return max(segment.instr_high for segment in self.segments)

    @property
    def width(self) -> int:
        """Return the logical field width, preserving declared zero holes."""

        return max(segment.logical_high for segment in self.segments) + 1

    @property
    def entry(self) -> EncodingField:
        """Return the first source entry for diagnostics compatibility."""

        return self.segments[0].entry


@dataclass(frozen=True)
class InstructionEncoding:
    """Decoded fixed-mask/match form for one CoreDSL instruction."""

    width: int
    mask: int
    match: int
    fields: tuple[FieldSpec, ...]


@dataclass(frozen=True)
class InstructionSpec:
    """One executable instruction entry in the generated ISS."""

    instruction: InstructionDef
    encoding: InstructionEncoding


@dataclass(frozen=True)
class IssModel:
    """Complete model required to build a CPU fetch/decode/execute loop."""

    isa: IsaDef
    instruction_width: int
    state: tuple[StateSpec, ...]
    instructions: tuple[InstructionSpec, ...]
    pc_name: str
    constants: Mapping[str, int]


def build_iss_model(source: SourceFile, *, isa_name: str | None = None) -> IssModel:
    """Build an ISS model for one CoreDSL ISA definition.

    The first ISA definition is selected by default.  A named ISA can be chosen
    when a source contains multiple definitions.
    """

    isa = _flatten_isa(source, isa_name)
    constants = _collect_constants(isa)
    state = tuple(_collect_state(isa, constants))
    instructions = tuple(_collect_instructions(isa))
    if not instructions:
        _raise(isa, "CoreDSL ISS generation requires at least one instruction")
    widths = {inst.encoding.width for inst in instructions}
    if len(widths) != 1:
        _raise(isa, f"all instruction encodings must have one width, got {sorted(widths)}")
    _check_decode_overlap(instructions)
    pc_name = _choose_pc_name(state)
    return IssModel(isa, widths.pop(), state, instructions, pc_name, constants)


def with_state_depth_overrides(model: IssModel, overrides: Mapping[str, int] | None = None) -> IssModel:
    """Return a model with explicit finite depths for declared array state.

    Backends that require finite storage, such as OHLS and SpecHLS, must use the
    same typed override rather than silently lowering an architectural 4 GiB
    memory declaration with incompatible target-specific limits.
    """

    if not overrides:
        return model
    state_by_name = {state.name: state for state in model.state}
    for name, depth in overrides.items():
        state = state_by_name.get(name)
        if state is None:
            raise CoreDSLLoweringError(f"state-depth override names unknown state '{name}'")
        if not state.declarator.dimensions:
            raise CoreDSLLoweringError(f"state-depth override requires array state '{name}'")
        if int(depth) <= 0:
            raise CoreDSLLoweringError(f"state-depth override for '{name}' must be positive, got {depth}")
    return replace(
        model,
        state=tuple(replace(state, depth=int(overrides.get(state.name, state.depth))) for state in model.state),
    )


def _flatten_isa(source: SourceFile, isa_name: str | None) -> IsaDef:
    """Return one ISA definition with inherited sections prepended.

    CoreDSL `extends` relationships are semantic, not textual inclusion.  This
    helper walks the typed `IsaDef.related` graph and builds the effective ISA
    body consumed by model extraction.  Missing or cyclic ancestors are reported
    explicitly because silently dropping a base ISA would hide architectural
    state such as RISC-V `X`, `PC`, and `MEM`.
    """

    root = _select_isa(source, isa_name)
    definitions = {isa.name: isa for isa in source.definitions}
    visiting: list[str] = []
    visited: set[str] = set()
    flattened_sections = []

    def visit(isa: IsaDef) -> None:
        if isa.name in visiting:
            cycle = " -> ".join([*visiting, isa.name])
            _raise(isa, f"cyclic CoreDSL ISA inheritance: {cycle}")
        if isa.name in visited:
            return
        visiting.append(isa.name)
        for related_name in isa.related:
            related = definitions.get(related_name)
            if related is None:
                _raise(isa, f"CoreDSL ISA '{isa.name}' extends unknown ISA '{related_name}'")
            visit(related)
        visiting.pop()
        visited.add(isa.name)
        flattened_sections.extend(isa.sections)

    visit(root)
    return IsaDef(root.span, root.kind, root.name, root.related, flattened_sections)


def _select_isa(source: SourceFile, isa_name: str | None) -> IsaDef:
    """Select the ISA definition requested for CPU generation."""

    if isa_name is None:
        if not source.definitions:
            raise CoreDSLLoweringError("CoreDSL source contains no ISA definitions")
        return source.definitions[0]
    for isa in source.definitions:
        if isa.name == isa_name:
            return isa
    raise CoreDSLLoweringError(f"CoreDSL source does not define ISA '{isa_name}'")


def _collect_constants(isa: IsaDef) -> dict[str, int]:
    """Collect integer architectural constants in inherited section order.

    Seal5-style RISC-V models declare configurable constants such as `XLEN` and
    `RFS` in a base ISA and override them in derived ISAs using expression
    statements.  The evaluator supports the integer expression subset required by
    widths, array dimensions, and cause-code constants.
    """

    constants: dict[str, int] = {}
    for section in isa.sections:
        if section.kind != "architectural_state":
            continue
        for item in section.items:
            if isinstance(item, Declaration):
                for declarator in item.declarators:
                    if declarator.initializer is None or not isinstance(declarator.initializer, ExprInitializer):
                        continue
                    if item.type_spec.ptr is not None:
                        continue
                    try:
                        constants[declarator.name] = _const_int_expr(declarator.initializer.expr, constants)
                    except CoreDSLLoweringError:
                        if "const" in item.qualifiers:
                            raise
            elif isinstance(item, ExprStatement) and isinstance(item.expr, AssignmentExpr):
                if isinstance(item.expr.lhs, ReferenceExpr) and item.expr.op == "=":
                    constants[item.expr.lhs.name] = _const_int_expr(item.expr.rhs, constants)
    return constants


def _collect_state(isa: IsaDef, constants: Mapping[str, int]) -> Iterable[StateSpec]:
    """Collect scalar and one-dimensional architectural state declarations."""

    seen: set[str] = set()
    for section in isa.sections:
        if section.kind != "architectural_state":
            continue
        for item in section.items:
            if not isinstance(item, Declaration):
                continue
            if "const" in item.qualifiers or item.type_spec.ptr is not None:
                continue
            value_type, signed = _lower_state_type(item.type_spec, constants)
            for declarator in item.declarators:
                if _is_constant_like_declarator(item, declarator, constants):
                    continue
                if declarator.name in seen:
                    _raise(declarator, f"duplicate architectural state '{declarator.name}'")
                seen.add(declarator.name)
                depth = _declarator_depth(declarator, constants)
                init_values = _initializer_values(declarator.initializer, depth, constants)
                yield StateSpec(declarator.name, value_type, signed, depth, init_values, item, declarator)


def _is_constant_like_declarator(
    declaration: Declaration,
    declarator: Declarator,
    constants: Mapping[str, int],
) -> bool:
    """Return True for scalar configuration declarations, not storage.

    CoreDSL architectural sections mix true state with scalar parameters.  A
    scalar with no storage class, no dimensions, and no state-identifying
    attributes is treated as a constant when it has a known integer value.  This
    keeps RISC-V `XLEN`, `RFS`, and cause-code values out of generated storage
    while preserving arrays, `register` state, `extern` memories, and explicitly
    attributed declarations.
    """

    if declaration.storage or declaration.attributes or declarator.attributes or declarator.dimensions:
        return False
    return declarator.name in constants


def _collect_instructions(isa: IsaDef) -> Iterable[InstructionSpec]:
    """Collect instruction definitions and normalize encodings."""

    seen: set[str] = set()
    for section in isa.sections:
        if section.kind != "instructions":
            continue
        for item in section.items:
            if not isinstance(item, InstructionDef):
                continue
            if item.name in seen:
                _raise(item, f"duplicate instruction '{item.name}'")
            seen.add(item.name)
            yield InstructionSpec(item, _decode_encoding(item.encoding, item))


def _lower_state_type(type_spec: TypeSpec, constants: Mapping[str, int]) -> tuple[Attribute, bool | None]:
    """Lower CoreDSL architectural state scalar types to xDSL integer types."""

    if type_spec.ptr is not None:
        _raise(type_spec, "architectural state pointers/references are not supported yet")
    if type_spec.kind == "bool":
        return i1, False
    if type_spec.kind != "int":
        _raise(type_spec, f"architectural state type '{type_spec.kind}' is not supported yet")
    width = _eval_optional_width(type_spec.width, constants)
    if width <= 0:
        _raise(type_spec, f"architectural state width must be positive, got {width}")
    return IntegerType(width), type_spec.signed


def _eval_optional_width(width: int | Expr | None, constants: Mapping[str, int]) -> int:
    """Evaluate a type width that may reference CoreDSL integer constants."""

    if width is None:
        return 32
    if isinstance(width, Expr):
        return _const_int_expr(width, constants)
    return int(width)


def _declarator_depth(declarator: Declarator, constants: Mapping[str, int]) -> int:
    """Return scratchpad depth for scalar or one-dimensional state."""

    if not declarator.dimensions:
        return 1
    if len(declarator.dimensions) != 1:
        _raise(declarator, "only one-dimensional architectural state arrays are supported")
    dim = declarator.dimensions[0]
    depth = _const_int_expr(dim, constants)
    if depth <= 0:
        _raise(dim, f"architectural state array depth must be positive, got {depth}")
    return depth


def _initializer_values(initializer: Initializer | None, depth: int, constants: Mapping[str, int]) -> tuple[int, ...]:
    """Return dense integer initializer values padded to the state depth."""

    values = [0] * depth if depth <= 1024 else []
    if initializer is None:
        return tuple(values)
    if isinstance(initializer, ExprInitializer):
        if depth != 1:
            _raise(initializer, "array architectural state requires an initializer list")
        values[0] = _const_int_expr(initializer.expr, constants)
        return tuple(values)
    if isinstance(initializer, ListInitializer):
        if len(initializer.items) > depth:
            _raise(initializer, "architectural state initializer has more entries than the array depth")
        for index, item in enumerate(initializer.items):
            if not isinstance(item, ExprInitializer):
                _raise(item, "only scalar integer entries are supported in state initializers")
            values[index] = _const_int_expr(item.expr, constants)
        return tuple(values)
    _raise(initializer, "designated architectural state initializers are not supported yet")


def _const_int_expr(expr: Expr, constants: Mapping[str, int]) -> int:
    """Evaluate the integer-constant subset used by model extraction."""

    if isinstance(expr, IntLiteralExpr):
        return expr.value
    if isinstance(expr, BoolLiteralExpr):
        return 1 if expr.value else 0
    if isinstance(expr, ReferenceExpr):
        if expr.name not in constants:
            _raise(expr, f"unknown integer constant '{expr.name}'")
        return constants[expr.name]
    if isinstance(expr, UnaryExpr):
        value = _const_int_expr(expr.operand, constants)
        if expr.op == "+":
            return value
        if expr.op == "-":
            return -value
        if expr.op == "~":
            return ~value
        if expr.op == "!":
            return 0 if value else 1
    if isinstance(expr, BinaryExpr):
        lhs = _const_int_expr(expr.lhs, constants)
        rhs = _const_int_expr(expr.rhs, constants)
        return _eval_const_binary(expr, lhs, rhs)
    if isinstance(expr, CastExpr):
        return _const_int_expr(expr.operand, constants)
    _raise(expr, "expected an integer constant")


def _eval_const_binary(expr: BinaryExpr, lhs: int, rhs: int) -> int:
    """Evaluate one binary integer operation used by CoreDSL constants."""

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
    """Evaluate one comparison in an integer constant expression."""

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


def _decode_encoding(entries: list[EncodingEntry], instruction: InstructionDef) -> InstructionEncoding:
    """Convert concatenated CoreDSL encoding entries to mask/match form."""

    if not entries:
        _raise(instruction, f"instruction '{instruction.name}' has no encoding entries")
    widths = [_encoding_entry_width(entry) for entry in entries]
    total_width = sum(widths)
    offset = total_width
    mask = 0
    match = 0
    field_order: list[str] = []
    field_segments: dict[str, list[FieldSegment]] = {}
    for entry, width in zip(entries, widths, strict=True):
        offset -= width
        if isinstance(entry, EncodingValue):
            fixed_mask = ((1 << width) - 1) << offset
            mask |= fixed_mask
            match |= (entry.value & ((1 << width) - 1)) << offset
            continue
        if isinstance(entry, EncodingField):
            if entry.name not in field_segments:
                field_order.append(entry.name)
                field_segments[entry.name] = []
            field_segments[entry.name].append(FieldSegment(entry.left, entry.right, offset, width, entry))
            continue
        _raise(entry, f"unsupported encoding entry '{type(entry).__name__}'")
    fields = [FieldSpec(name, tuple(field_segments[name])) for name in field_order]
    return InstructionEncoding(total_width, mask, match, tuple(fields))


def _encoding_entry_width(entry: EncodingEntry) -> int:
    """Return bit width for a fixed encoding value or named field."""

    if isinstance(entry, EncodingValue):
        if entry.width <= 0:
            _raise(entry, "fixed encoding width must be positive")
        return entry.width
    if isinstance(entry, EncodingField):
        width = abs(entry.left - entry.right) + 1
        if width <= 0:
            _raise(entry, f"encoding field '{entry.name}' has invalid width")
        return width
    _raise(entry, f"unsupported encoding entry '{type(entry).__name__}'")


def _check_decode_overlap(instructions: tuple[InstructionSpec, ...]) -> None:
    """Reject instruction encodings whose fixed bits can match the same word."""

    for index, lhs in enumerate(instructions):
        for rhs in instructions[index + 1 :]:
            shared_mask = lhs.encoding.mask & rhs.encoding.mask
            if ((lhs.encoding.match ^ rhs.encoding.match) & shared_mask) == 0:
                _raise(
                    rhs.instruction,
                    f"instruction encoding for '{rhs.instruction.name}' overlaps '{lhs.instruction.name}'",
                )


def _choose_pc_name(state: tuple[StateSpec, ...]) -> str:
    """Choose user-declared PC state when present, otherwise synthesize `pc`."""

    state_names = {spec.name for spec in state}
    if "pc" in state_names:
        return "pc"
    if "PC" in state_names:
        return "PC"
    return "pc"


def _raise(node: object, message: str) -> None:
    """Raise a source-located ISS model diagnostic."""

    span = getattr(node, "span", None)
    if span is None:
        raise CoreDSLLoweringError(message)
    path = f"{span.path}:" if span.path is not None else ""
    raise CoreDSLLoweringError(f"{path}{span.line}:{span.column}: {message}")


__all__ = [
    "FieldSegment",
    "FieldSpec",
    "InstructionEncoding",
    "InstructionSpec",
    "IssModel",
    "StateSpec",
    "build_iss_model",
]
