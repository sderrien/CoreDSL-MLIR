"""CoreDSL xDSL dialect definitions.

Role:
Define a typed xDSL representation for parsed CoreDSL ISA descriptions,
including behavior-level expressions and statements.

Goal:
Make CoreDSL inspectable and transformable in xDSL without relying on raw source
text for semantic constructs.  Leaf source strings are allowed only for names and
string literal payloads; expressions, declarations, encodings, and statements are
structured as attributes or operations.
"""

from __future__ import annotations

from pathlib import Path
import sys
from typing import Sequence

REPO_ROOT = Path(__file__).resolve().parents[2]
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
if XDSL_DIR.is_dir() and str(XDSL_DIR) not in sys.path:
    sys.path.insert(0, str(XDSL_DIR))

from xdsl.dialects.builtin import ArrayAttr, IndexType, IntAttr, IntegerAttr, IntegerType, NoneAttr, StringAttr, VectorType, i1, i32, i64
from xdsl.ir import Attribute, Dialect, ParametrizedAttribute, Region, SSAValue
from xdsl.irdl import AttrSizedOperandSegments, IRDLOperation, irdl_attr_definition, irdl_op_definition, operand_def, opt_operand_def, opt_prop_def, prop_def, region_def, result_def, traits_def, var_operand_def, var_result_def
from xdsl.parser import Parser
from xdsl.printer import Printer
from xdsl.traits import HasParent, IsTerminator, NoTerminator, Pure
from xdsl.utils.exceptions import VerifyException


def _string_array(values: Sequence[str]) -> ArrayAttr[StringAttr]:
    """Build a deterministic xDSL array of strings."""

    return ArrayAttr([StringAttr(v) for v in values])


def _attr_array(values: Sequence[Attribute]) -> ArrayAttr[Attribute]:
    """Build a deterministic xDSL array of generic attributes."""

    return ArrayAttr(list(values))


def _decode_case_array(values: Sequence["DecodeCaseAttr"]) -> ArrayAttr["DecodeCaseAttr"]:
    """Build a deterministic xDSL array of decode-case attributes."""

    return ArrayAttr(list(values))


def _bool_attr(value: bool | None) -> IntAttr:
    """Encode nullable booleans as -1/0/1 for compact properties."""

    if value is None:
        return IntAttr(-1)
    return IntAttr(1 if value else 0)


@irdl_attr_definition
class ExprAttr(ParametrizedAttribute):
    """Generic but typed CoreDSL expression attribute.

    `kind` identifies the expression node class, `value` stores the node-local
    payload (operator, symbol name, or literal value), and `children` contains
    nested expression/type attributes.  The attribute is recursive but not raw
    text: each child is a structured CoreDSL attribute.
    """

    name = "coredsl.expr"

    kind: StringAttr
    value: Attribute
    children: ArrayAttr[Attribute]

    @staticmethod
    def get(kind: str, value: Attribute | None = None, children: Sequence[Attribute] = ()) -> "ExprAttr":
        return ExprAttr.new([StringAttr(kind), value if value is not None else NoneAttr(), _attr_array(children)])


@irdl_attr_definition
class TypeSpecAttr(ParametrizedAttribute):
    """CoreDSL type specifier attribute."""

    name = "coredsl.type"

    kind: StringAttr
    type_name: StringAttr
    signed: IntAttr
    width: Attribute
    ptr: StringAttr

    @staticmethod
    def get(kind: str, type_name: str = "", signed: bool | None = None, width: Attribute | None = None, ptr: str | None = None) -> "TypeSpecAttr":
        return TypeSpecAttr.new([StringAttr(kind), StringAttr(type_name), _bool_attr(signed), width if width is not None else NoneAttr(), StringAttr(ptr or "")])


@irdl_attr_definition
class AttributeAttr(ParametrizedAttribute):
    """CoreDSL attribute payload with parsed expression parameters."""

    name = "coredsl.attribute"
    attr_name: StringAttr
    params: ArrayAttr[Attribute]

    @staticmethod
    def get(name: str, params: Sequence[Attribute]) -> "AttributeAttr":
        return AttributeAttr.new([StringAttr(name), _attr_array(params)])


@irdl_attr_definition
class InitializerAttr(ParametrizedAttribute):
    """CoreDSL initializer attribute."""

    name = "coredsl.initializer"
    kind: StringAttr
    value: Attribute
    children: ArrayAttr[Attribute]

    @staticmethod
    def get(kind: str, value: Attribute | None = None, children: Sequence[Attribute] = ()) -> "InitializerAttr":
        return InitializerAttr.new([StringAttr(kind), value if value is not None else NoneAttr(), _attr_array(children)])


@irdl_attr_definition
class DeclaratorAttr(ParametrizedAttribute):
    """CoreDSL declarator attribute."""

    name = "coredsl.declarator"
    decl_name: StringAttr
    dimensions: ArrayAttr[Attribute]
    cdsl_attrs: ArrayAttr[Attribute]
    initializer: Attribute

    @staticmethod
    def get(name: str, dimensions: Sequence[Attribute], attrs: Sequence[Attribute], initializer: Attribute | None) -> "DeclaratorAttr":
        return DeclaratorAttr.new([StringAttr(name), _attr_array(dimensions), _attr_array(attrs), initializer if initializer is not None else NoneAttr()])


@irdl_attr_definition
class ParameterAttr(ParametrizedAttribute):
    """CoreDSL function parameter attribute."""

    name = "coredsl.parameter"
    type_spec: TypeSpecAttr
    declarator: Attribute

    @staticmethod
    def get(type_spec: TypeSpecAttr, declarator: Attribute | None) -> "ParameterAttr":
        return ParameterAttr.new([type_spec, declarator if declarator is not None else NoneAttr()])


@irdl_attr_definition
class EncodingAttr(ParametrizedAttribute):
    """CoreDSL instruction encoding entry."""

    name = "coredsl.encoding"
    kind: StringAttr
    value: Attribute
    field_name: StringAttr
    left: IntAttr
    right: IntAttr

    @staticmethod
    def fixed(value: int, width: int) -> "EncodingAttr":
        return EncodingAttr.new([StringAttr("value"), IntegerAttr(value, IntegerType(width), truncate_bits=True), StringAttr(""), IntAttr(-1), IntAttr(-1)])

    @staticmethod
    def field(name: str, left: int, right: int) -> "EncodingAttr":
        return EncodingAttr.new([StringAttr("field"), NoneAttr(), StringAttr(name), IntAttr(left), IntAttr(right)])


@irdl_attr_definition
class DecodeCaseAttr(ParametrizedAttribute):
    """One value case for `coredsl.extract_match_any`.

    Role:
    Pair a decoded integer value with the instruction mnemonics that share that
    value at a given decode range.

    Goal:
    Keep decode simplification inspectable: after merging multiple predicates,
    users can still see which instruction names are associated with each integer
    case without deriving that information from text comments.
    """

    name = "coredsl.decode_case"
    value: IntegerAttr
    mnemonics: ArrayAttr[StringAttr]

    @staticmethod
    def get(value: int, mnemonics: Sequence[str]) -> "DecodeCaseAttr":
        """Create one canonical decode case with sorted unique mnemonics."""

        return DecodeCaseAttr.new([IntegerAttr(int(value), i64, truncate_bits=False), _string_array(sorted(set(mnemonics)))])

    @classmethod
    def parse_parameters(cls, parser: Parser) -> tuple[IntegerAttr, ArrayAttr[StringAttr]]:
        """Parse `value => ["mnemonic", ...]` decode-case syntax."""

        value = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation("=")
        parser.parse_punctuation(">")
        names = parser.parse_comma_separated_list(Parser.Delimiter.SQUARE, lambda: parser.parse_str_literal(" (decode mnemonic)"))
        return IntegerAttr(value, i64, truncate_bits=False), _string_array(names)

    def print_parameters(self, printer: Printer) -> None:
        """Print `value => ["mnemonic", ...]` decode-case syntax."""

        printer.print_string(str(self.value.value.data))
        printer.print_string(" => [")
        printer.print_list(self.mnemonics.data, lambda mnemonic: printer.print_string_literal(mnemonic.data))
        printer.print_string("]")

    def verify(self) -> None:
        if not self.mnemonics.data:
            raise VerifyException("coredsl.decode_case requires at least one mnemonic")
        names = [mnemonic.data for mnemonic in self.mnemonics.data]
        if names != sorted(set(names)):
            raise VerifyException("coredsl.decode_case mnemonics must be sorted and unique")


def _canonical_decode_cases(cases: Sequence[DecodeCaseAttr]) -> tuple[DecodeCaseAttr, ...]:
    """Merge duplicate decode-case values and return sorted case attributes."""

    merged: dict[int, set[str]] = {}
    for case in cases:
        value = int(case.value.value.data)
        names = merged.setdefault(value, set())
        names.update(mnemonic.data for mnemonic in case.mnemonics.data)
    return tuple(DecodeCaseAttr.get(value, sorted(names)) for value, names in sorted(merged.items()))


@irdl_op_definition
class ProgramOp(IRDLOperation):
    """Top-level CoreDSL container."""

    name = "coredsl.program"
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$body attr-dict"

    def __init__(self, body: Region):
        super().__init__(regions=[body])


@irdl_op_definition
class ImportOp(IRDLOperation):
    """One CoreDSL import directive."""

    name = "coredsl.import"
    uri = prop_def(StringAttr)
    assembly_format = "$uri attr-dict"

    def __init__(self, uri: str):
        super().__init__(properties={"uri": StringAttr(uri)})


@irdl_op_definition
class IsaOp(IRDLOperation):
    """One `InstructionSet` or `Core` definition."""

    name = "coredsl.isa"
    kind = prop_def(StringAttr)
    isa_name = prop_def(StringAttr)
    related = prop_def(ArrayAttr[StringAttr])
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $kind `,` $isa_name `,` $related `>` $body attr-dict"

    def __init__(self, *, kind: str, isa_name: str, related: Sequence[str], body: Region):
        super().__init__(properties={"kind": StringAttr(kind), "isa_name": StringAttr(isa_name), "related": _string_array(related)}, regions=[body])


@irdl_op_definition
class SectionOp(IRDLOperation):
    """One CoreDSL section."""

    name = "coredsl.section"
    kind = prop_def(StringAttr)
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $kind `,` $cdsl_attrs `>` $body attr-dict"

    def __init__(self, *, kind: str, attrs: Sequence[Attribute], body: Region):
        super().__init__(properties={"kind": StringAttr(kind), "cdsl_attrs": _attr_array(attrs)}, regions=[body])


@irdl_op_definition
class DeclarationOp(IRDLOperation):
    """One typed CoreDSL declaration."""

    name = "coredsl.declaration"
    storage = prop_def(ArrayAttr[StringAttr])
    qualifiers = prop_def(ArrayAttr[StringAttr])
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    type_spec = prop_def(TypeSpecAttr)
    declarators = prop_def(ArrayAttr[Attribute])
    assembly_format = "`<` $storage `,` $qualifiers `,` $cdsl_attrs `,` $type_spec `,` $declarators `>` attr-dict"

    def __init__(self, *, storage: Sequence[str], qualifiers: Sequence[str], attrs: Sequence[Attribute], type_spec: TypeSpecAttr, declarators: Sequence[Attribute]):
        super().__init__(properties={"storage": _string_array(storage), "qualifiers": _string_array(qualifiers), "cdsl_attrs": _attr_array(attrs), "type_spec": type_spec, "declarators": _attr_array(declarators)})


@irdl_op_definition
class FunctionOp(IRDLOperation):
    """One CoreDSL function declaration or definition."""

    name = "coredsl.function"
    extern = prop_def(IntAttr)
    return_type = prop_def(TypeSpecAttr)
    function_name = prop_def(StringAttr)
    parameters = prop_def(ArrayAttr[Attribute])
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $extern `,` $return_type `,` $function_name `,` $parameters `,` $cdsl_attrs `>` $body attr-dict"

    def __init__(self, *, extern: bool, return_type: TypeSpecAttr, function_name: str, parameters: Sequence[Attribute], attrs: Sequence[Attribute], body: Region):
        super().__init__(properties={"extern": IntAttr(1 if extern else 0), "return_type": return_type, "function_name": StringAttr(function_name), "parameters": _attr_array(parameters), "cdsl_attrs": _attr_array(attrs)}, regions=[body])


@irdl_op_definition
class InstructionOp(IRDLOperation):
    """One structural CoreDSL instruction with typed encoding and behavior."""

    name = "coredsl.instruction"
    instruction_name = prop_def(StringAttr)
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    encoding = prop_def(ArrayAttr[Attribute])
    mnemonic = prop_def(StringAttr)
    assembly = prop_def(StringAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $instruction_name `,` $cdsl_attrs `,` $encoding `,` $mnemonic `,` $assembly `>` $body attr-dict"

    def __init__(self, *, instruction_name: str, attrs: Sequence[Attribute], encoding: Sequence[Attribute], mnemonic: str | None, assembly: str | None, body: Region):
        super().__init__(properties={"instruction_name": StringAttr(instruction_name), "cdsl_attrs": _attr_array(attrs), "encoding": _attr_array(encoding), "mnemonic": StringAttr(mnemonic or ""), "assembly": StringAttr(assembly or "")}, regions=[body])


@irdl_op_definition
class ExecutableInstructionOp(IRDLOperation):
    """Executable CoreDSL instruction with typed structured behavior.

    Role:
    Preserve instruction metadata like `coredsl.instruction`, but own a region
    whose blocks contain executable `arith`, `memref`, `func`, and `scf`
    operations and terminate with `coredsl.exec_yield`.

    Goal:
    Keep executable CoreDSL MLIR separate from the source-shaped structural op so
    existing `coredsl.instruction` dumps can remain no-terminator single-block
    regions while executable instruction bodies can use typed structured control.
    """

    name = "coredsl.exec_instruction"
    instruction_name = prop_def(StringAttr)
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    encoding = prop_def(ArrayAttr[Attribute])
    mnemonic = prop_def(StringAttr)
    assembly = prop_def(StringAttr)
    body = region_def()
    assembly_format = "`<` $instruction_name `,` $cdsl_attrs `,` $encoding `,` $mnemonic `,` $assembly `>` $body attr-dict"

    def __init__(self, *, instruction_name: str, attrs: Sequence[Attribute], encoding: Sequence[Attribute], mnemonic: str | None, assembly: str | None, body: Region):
        super().__init__(properties={"instruction_name": StringAttr(instruction_name), "cdsl_attrs": _attr_array(attrs), "encoding": _attr_array(encoding), "mnemonic": StringAttr(mnemonic or ""), "assembly": StringAttr(assembly or "")}, regions=[body])


@irdl_op_definition
class ExecutableYieldOp(IRDLOperation):
    """Terminator for executable CoreDSL instruction blocks.

    Role:
    Mark normal completion of one executable instruction behavior path.

    Goal:
    Satisfy xDSL multi-block region verification without introducing `func.return`
    into non-`func.func` CoreDSL instruction regions.
    """

    name = "coredsl.exec_yield"
    arguments = var_operand_def()
    traits = traits_def(IsTerminator(), HasParent(ExecutableInstructionOp))
    assembly_format = "attr-dict ($arguments^ `:` type($arguments))?"

    def __init__(self, *operands: SSAValue):
        super().__init__(operands=[operands])


@irdl_op_definition
class ExecutableDispatchOp(IRDLOperation):
    """Dispatch from a decoded switch leaf to one executable instruction body.

    Role:
    Represent the connection between a simulator decode tree and the matching
    `coredsl.exec_instruction` operation using typed decoded field operands.

    Goal:
    Let the CoreDSL simulator-loop MLIR expose loop + switch/case decode without
    duplicating instruction behavior bodies or recovering instruction names from
    printed text.
    """

    name = "coredsl.exec_dispatch"
    instruction_name = prop_def(StringAttr)
    fields = var_operand_def()

    def __init__(self, instruction_name: str, fields: Sequence[SSAValue]):
        super().__init__(operands=[fields], properties={"instruction_name": StringAttr(instruction_name)})

    @classmethod
    def parse(cls, parser: Parser) -> "ExecutableDispatchOp":
        """Parse dispatch target and decoded field operands."""

        parser.parse_punctuation("<")
        instruction_name = parser.parse_str_literal(" instruction name")
        parser.parse_punctuation(">")
        fields = parser.parse_comma_separated_list(Parser.Delimiter.PAREN, parser.parse_unresolved_operand)
        parser.parse_punctuation(":")
        field_types = parser.parse_comma_separated_list(Parser.Delimiter.PAREN, parser.parse_type)
        resolved = parser.resolve_operands(fields, field_types, parser.pos)
        return cls(instruction_name, resolved)

    def print(self, printer: Printer) -> None:
        """Print dispatch with explicit field operand types."""

        printer.print_string(" <")
        printer.print_string_literal(self.instruction_name.data)
        printer.print_string("> (")
        printer.print_list(self.fields, printer.print_operand)
        printer.print_string(") : (")
        printer.print_list([field.type for field in self.fields], printer.print_attribute)
        printer.print_string(")")


@irdl_op_definition
class ExtractMatchAnyOp(IRDLOperation):
    """Fused bit-range extract and membership compare.

    Role:
    Represent the common decoder predicate `extract(input[low:high]) in cases` as
    one typed CoreDSL operation instead of a shift/and/compare/or tree.

    Goal:
    Make decode control simplification cheaper and more inspectable.  The case
    metadata records which instruction mnemonics are associated with each integer
    value, and canonicalization can merge ORs of predicates over the same input
    and half-open bit range.
    """

    name = "coredsl.extract_match_any"
    input = operand_def(IntegerType)
    result = result_def(i1)
    low = prop_def(IntegerAttr)
    high = prop_def(IntegerAttr)
    cases = prop_def(ArrayAttr[DecodeCaseAttr])
    traits = traits_def(Pure())

    def __init__(self, input: SSAValue, low: int, high: int, cases: Sequence[DecodeCaseAttr]):
        super().__init__(
            operands=[input],
            result_types=[i1],
            properties={
                "low": IntegerAttr(int(low), i32),
                "high": IntegerAttr(int(high), i32),
                "cases": _decode_case_array(_canonical_decode_cases(cases)),
            },
        )

    @classmethod
    def parse(cls, parser: Parser) -> "ExtractMatchAnyOp":
        """Parse readable decode membership syntax.

        Syntax:
        `%res = coredsl.extract_match_any %instr[low, high) cases { value => ["MN"] } : i32`
        """

        operand = parser.parse_unresolved_operand()
        parser.parse_punctuation("[")
        low = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation(",")
        high = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation(")")
        parser.parse_keyword("cases")

        def parse_case() -> DecodeCaseAttr:
            value = parser.parse_integer(allow_negative=False)
            parser.parse_punctuation("=")
            parser.parse_punctuation(">")
            names = parser.parse_comma_separated_list(Parser.Delimiter.SQUARE, lambda: parser.parse_str_literal(" (decode mnemonic)"))
            return DecodeCaseAttr.get(value, names)

        cases = parser.parse_comma_separated_list(Parser.Delimiter.BRACES, parse_case)
        parser.parse_punctuation(":")
        input_type = parser.parse_type()
        (resolved_input,) = parser.resolve_operands([operand], [input_type], parser.pos)
        return cls(resolved_input, low, high, cases)

    def print(self, printer: Printer) -> None:
        """Print readable decode membership syntax."""

        printer.print_string(" ")
        printer.print_ssa_value(self.input)
        printer.print_string("[")
        printer.print_string(str(self.low.value.data))
        printer.print_string(", ")
        printer.print_string(str(self.high.value.data))
        printer.print_string(") cases {")

        def print_case(case: DecodeCaseAttr) -> None:
            printer.print_string(str(case.value.value.data))
            printer.print_string(" => [")
            printer.print_list(case.mnemonics.data, lambda mnemonic: printer.print_string_literal(mnemonic.data))
            printer.print_string("]")

        printer.print_list(self.cases.data, print_case)
        printer.print_string("} : ")
        printer.print_attribute(self.input.type)

    def verify_(self) -> None:
        if not isinstance(self.input.type, IntegerType):
            raise VerifyException("coredsl.extract_match_any input must be an integer")
        low = int(self.low.value.data)
        high = int(self.high.value.data)
        input_width = int(self.input.type.width.data)
        if not (0 <= low < high <= input_width):
            raise VerifyException(
                f"coredsl.extract_match_any requires 0 <= low < high <= input width, got [{low}, {high}) for i{input_width}"
            )
        if not self.cases.data:
            raise VerifyException("coredsl.extract_match_any requires at least one decode case")
        width = high - low
        limit = 1 << width
        seen_values: list[int] = []
        for case in self.cases.data:
            value = int(case.value.value.data)
            if value < 0 or value >= limit:
                raise VerifyException(
                    f"coredsl.extract_match_any case value {value} does not fit in {width} bits"
                )
            seen_values.append(value)
        if seen_values != sorted(set(seen_values)):
            raise VerifyException("coredsl.extract_match_any cases must be sorted by unique value")


@irdl_op_definition
class StateReadOp(IRDLOperation):
    """Read one scalar, indexed lane, or indexed contiguous vector state value.

    Role:
    Represent reads from CoreDSL state uniformly, whether the state is a scalar SSA
    value or a rank-1 vector carrying an architectural array.  Indexed array reads
    carry one explicit index operand; vector-mode reads additionally carry a lane
    count and return `vector<lanes x element_type>` from contiguous indexes.

    Goal:
    Give the executable and structured ISS artifacts one value-semantic read op
    instead of array-only special cases, while keeping guarded reads explicit with
    an optional passthrough value.
    """

    name = "coredsl.state.read"
    state = operand_def()
    index = opt_operand_def()
    guard = opt_operand_def(i1)
    passthru = opt_operand_def()
    lanes = opt_prop_def(IntAttr)
    value = result_def()
    irdl_options = (AttrSizedOperandSegments(as_property=True),)
    traits = traits_def(Pure())

    def __init__(
        self,
        state: SSAValue,
        value_type: Attribute,
        *,
        index: SSAValue | None = None,
        guard: SSAValue | None = None,
        passthru: SSAValue | None = None,
        lanes: int | None = None,
    ):
        properties: dict[str, Attribute] = {}
        if lanes is not None and lanes > 1:
            properties["lanes"] = IntAttr(lanes)
        super().__init__(operands=[state, index, guard, passthru], properties=properties, result_types=[value_type])

    @classmethod
    def parse(cls, parser: Parser) -> "StateReadOp":
        state = parser.parse_unresolved_operand()
        index: SSAValue | None = None
        if parser.parse_optional_punctuation("[") is not None:
            index = parser.parse_unresolved_operand()
            lanes = 1
            if parser.parse_optional_keyword("x") is not None:
                lanes = parser.parse_integer(allow_negative=False)
            parser.parse_punctuation("]")
        else:
            lanes = 1
        guard: SSAValue | None = None
        passthru: SSAValue | None = None
        if parser.parse_optional_punctuation(",") is not None:
            guard = parser.parse_unresolved_operand()
            parser.parse_punctuation(",")
            passthru = parser.parse_unresolved_operand()
        parser.parse_punctuation(":")
        state_ty = parser.parse_type()
        index_ty: Attribute | None = None
        if index is not None:
            parser.parse_punctuation(",")
            index_ty = parser.parse_type()
        guard_ty: Attribute | None = None
        passthru_ty: Attribute | None = None
        if guard is not None:
            parser.parse_punctuation(",")
            guard_ty = parser.parse_type()
            parser.parse_punctuation(",")
            passthru_ty = parser.parse_type()
        parser.parse_punctuation("->")
        value_ty = parser.parse_type()
        operands = [state]
        types = [state_ty]
        if index is not None and index_ty is not None:
            operands.append(index)
            types.append(index_ty)
        if guard is not None and guard_ty is not None and passthru is not None and passthru_ty is not None:
            operands.extend([guard, passthru])
            types.extend([guard_ty, passthru_ty])
        resolved = parser.resolve_operands(operands, types, parser.pos)
        resolved_state = resolved[0]
        cursor = 1
        resolved_index = resolved[cursor] if index is not None else None
        cursor += 1 if index is not None else 0
        resolved_guard = resolved[cursor] if guard is not None else None
        resolved_passthru = resolved[cursor + 1] if guard is not None else None
        return StateReadOp(resolved_state, value_ty, index=resolved_index, guard=resolved_guard, passthru=resolved_passthru, lanes=lanes)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.state)
        if self.index is not None:
            printer.print_string("[")
            printer.print_operand(self.index)
            lanes = _state_vector_lanes(self)
            if lanes > 1:
                printer.print_string(" x ")
                printer.print_string(str(lanes))
            printer.print_string("]")
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_operand(self.guard)
            printer.print_string(", ")
            printer.print_operand(self.passthru)
        printer.print_string(" : ")
        printer.print_attribute(self.state.type)
        if self.index is not None:
            printer.print_string(", ")
            printer.print_attribute(self.index.type)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_attribute(self.guard.type)
            printer.print_string(", ")
            printer.print_attribute(self.passthru.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.value.type)

    def verify_(self) -> None:
        if isinstance(self.state.type, VectorType):
            vec_ty = self.state.type
            if vec_ty.get_num_dims() != 1:
                raise VerifyException("coredsl.state.read array state must be rank-1 vector")
            if self.index is None:
                raise VerifyException("coredsl.state.read array state requires an index")
            if not isinstance(self.index.type, (IntegerType, IndexType)):
                raise VerifyException("coredsl.state.read index must be an integer or index")
            lanes = _state_vector_lanes(self)
            if lanes <= 1:
                if self.value.type != vec_ty.element_type:
                    raise VerifyException("coredsl.state.read result type must match array element")
            else:
                if not isinstance(self.value.type, VectorType):
                    raise VerifyException("coredsl.state.read vector mode result must be a vector")
                if self.value.type.get_num_dims() != 1:
                    raise VerifyException("coredsl.state.read vector mode result must be rank-1")
                if int(self.value.type.get_shape()[0]) != lanes:
                    raise VerifyException("coredsl.state.read vector mode result length must match lanes")
                if self.value.type.element_type != vec_ty.element_type:
                    raise VerifyException("coredsl.state.read vector mode element type must match array element")
        else:
            if self.index is not None:
                raise VerifyException("coredsl.state.read scalar state must not have an index")
            if _state_vector_lanes(self) > 1:
                raise VerifyException("coredsl.state.read scalar state cannot use vector mode")
            if self.value.type != self.state.type:
                raise VerifyException("coredsl.state.read scalar result type must match state type")
        if self.guard is None and self.passthru is not None:
            raise VerifyException("coredsl.state.read passthru requires an explicit guard")
        if self.guard is not None:
            if self.passthru is None:
                raise VerifyException("coredsl.state.read guarded form requires passthru value")
            if self.passthru.type != self.value.type:
                raise VerifyException("coredsl.state.read passthru type must match read result type")


@irdl_op_definition
class StateUpdateOp(IRDLOperation):
    """Return one updated scalar, indexed lane, or contiguous-vector state value.

    Role:
    Represent CoreDSL state writes uniformly for scalar SSA state and rank-1 vector
    architectural arrays.  Vector mode writes a contiguous `vector<lanes x
    element_type>` payload starting at the explicit index.  The optional guard makes
    the update value-semantic: a false guard returns the input state unchanged.

    Goal:
    Replace array-specific CoreDSL update operations with one typed operation that
    covers scalar and indexed state without introducing side effects.
    """

    name = "coredsl.state.update"
    state = operand_def()
    index = opt_operand_def()
    value = operand_def()
    guard = opt_operand_def(i1)
    lanes = opt_prop_def(IntAttr)
    out = result_def()
    irdl_options = (AttrSizedOperandSegments(as_property=True),)
    traits = traits_def(Pure())

    def __init__(
        self,
        state: SSAValue,
        value: SSAValue,
        *,
        index: SSAValue | None = None,
        guard: SSAValue | None = None,
        result_type: Attribute | None = None,
        lanes: int | None = None,
    ):
        out_ty = state.type if result_type is None else result_type
        properties: dict[str, Attribute] = {}
        if lanes is not None and lanes > 1:
            properties["lanes"] = IntAttr(lanes)
        super().__init__(operands=[state, index, value, guard], properties=properties, result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "StateUpdateOp":
        state = parser.parse_unresolved_operand()
        index: SSAValue | None = None
        if parser.parse_optional_punctuation("[") is not None:
            index = parser.parse_unresolved_operand()
            lanes = 1
            if parser.parse_optional_keyword("x") is not None:
                lanes = parser.parse_integer(allow_negative=False)
            parser.parse_punctuation("]")
        else:
            lanes = 1
        parser.parse_punctuation(",")
        value = parser.parse_unresolved_operand()
        guard: SSAValue | None = None
        if parser.parse_optional_punctuation(",") is not None:
            guard = parser.parse_unresolved_operand()
        parser.parse_punctuation(":")
        state_ty = parser.parse_type()
        index_ty: Attribute | None = None
        if index is not None:
            parser.parse_punctuation(",")
            index_ty = parser.parse_type()
        parser.parse_punctuation(",")
        value_ty = parser.parse_type()
        guard_ty: Attribute | None = None
        if guard is not None:
            parser.parse_punctuation(",")
            guard_ty = parser.parse_type()
        parser.parse_punctuation("->")
        out_ty = parser.parse_type()
        operands = [state]
        types = [state_ty]
        if index is not None and index_ty is not None:
            operands.append(index)
            types.append(index_ty)
        operands.append(value)
        types.append(value_ty)
        if guard is not None and guard_ty is not None:
            operands.append(guard)
            types.append(guard_ty)
        resolved = parser.resolve_operands(operands, types, parser.pos)
        resolved_state = resolved[0]
        cursor = 1
        resolved_index = resolved[cursor] if index is not None else None
        cursor += 1 if index is not None else 0
        resolved_value = resolved[cursor]
        cursor += 1
        resolved_guard = resolved[cursor] if guard is not None else None
        return StateUpdateOp(resolved_state, resolved_value, index=resolved_index, guard=resolved_guard, result_type=out_ty, lanes=lanes)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.state)
        if self.index is not None:
            printer.print_string("[")
            printer.print_operand(self.index)
            lanes = _state_vector_lanes(self)
            if lanes > 1:
                printer.print_string(" x ")
                printer.print_string(str(lanes))
            printer.print_string("]")
        printer.print_string(", ")
        printer.print_operand(self.value)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_operand(self.guard)
        printer.print_string(" : ")
        printer.print_attribute(self.state.type)
        if self.index is not None:
            printer.print_string(", ")
            printer.print_attribute(self.index.type)
        printer.print_string(", ")
        printer.print_attribute(self.value.type)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_attribute(self.guard.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.out.type)

    def verify_(self) -> None:
        if isinstance(self.state.type, VectorType):
            vec_ty = self.state.type
            if vec_ty.get_num_dims() != 1:
                raise VerifyException("coredsl.state.update array state must be rank-1 vector")
            if self.index is None:
                raise VerifyException("coredsl.state.update array state requires an index")
            if not isinstance(self.index.type, (IntegerType, IndexType)):
                raise VerifyException("coredsl.state.update index must be an integer or index")
            lanes = _state_vector_lanes(self)
            if lanes <= 1:
                if self.value.type != vec_ty.element_type:
                    raise VerifyException("coredsl.state.update lane value type must match array element")
            else:
                if not isinstance(self.value.type, VectorType):
                    raise VerifyException("coredsl.state.update vector mode value must be a vector")
                if self.value.type.get_num_dims() != 1:
                    raise VerifyException("coredsl.state.update vector mode value must be rank-1")
                if int(self.value.type.get_shape()[0]) != lanes:
                    raise VerifyException("coredsl.state.update vector mode value length must match lanes")
                if self.value.type.element_type != vec_ty.element_type:
                    raise VerifyException("coredsl.state.update vector mode element type must match array element")
            if self.out.type != vec_ty:
                raise VerifyException("coredsl.state.update result type must match input array vector type")
        else:
            if self.index is not None:
                raise VerifyException("coredsl.state.update scalar state must not have an index")
            if _state_vector_lanes(self) > 1:
                raise VerifyException("coredsl.state.update scalar state cannot use vector mode")
            if self.value.type != self.state.type:
                raise VerifyException("coredsl.state.update scalar value type must match state type")
            if self.out.type != self.state.type:
                raise VerifyException("coredsl.state.update scalar result type must match state type")


def _state_vector_lanes(op: StateReadOp | StateUpdateOp) -> int:
    """Return the contiguous vector lane count encoded on a state op.

    Role:
    Centralize the optional `lanes` property convention shared by
    `coredsl.state.read` and `coredsl.state.update`.

    Goal:
    Preserve the old single-lane syntax and verifier behavior when the property is
    absent, while making multi-byte contiguous accesses explicit when present.
    """

    if op.lanes is None:
        return 1
    return int(op.lanes.data)


@irdl_op_definition
class PcAdvanceOp(IRDLOperation):
    """Apply the implicit instruction fall-through update to a CoreDSL PC value.

    Role:
    Expose the architectural default `PC += instruction_width_bytes` rule in the
    structured CoreDSL MLIR instead of hiding it in backend simulator code.  The op
    carries the original PC value, the PC value produced by explicit instruction
    behavior, and a predicate that says whether behavior actually assigned PC.

    Goal:
    Represent mixed-width ISA fall-through uniformly: if the selected instruction
    execution did not explicitly write PC, the result is `original_pc +
    width_bytes`; otherwise the result is the behavior-produced PC value.  The
    explicit `pc_written` input avoids incorrectly treating an assigned value equal
    to `original_pc` as a fall-through case, such as a branch with target `PC`.
    """

    name = "coredsl.pc.advance"
    original_pc = operand_def()
    behavior_pc = operand_def()
    pc_written = operand_def(i1)
    width_bytes = prop_def(IntAttr)
    result = result_def()
    traits = traits_def(Pure())

    def __init__(self, original_pc: SSAValue, behavior_pc: SSAValue, pc_written: SSAValue, *, width_bytes: int, result_type: Attribute | None = None):
        out_ty = original_pc.type if result_type is None else result_type
        super().__init__(operands=[original_pc, behavior_pc, pc_written], properties={"width_bytes": IntAttr(width_bytes)}, result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "PcAdvanceOp":
        """Parse the structured PC fall-through marker."""

        original_pc = parser.parse_unresolved_operand()
        parser.parse_punctuation(",")
        behavior_pc = parser.parse_unresolved_operand()
        parser.parse_punctuation(",")
        pc_written = parser.parse_unresolved_operand()
        parser.parse_keyword("width")
        width_bytes = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation(":")
        pc_type = parser.parse_type()
        parser.parse_punctuation(",")
        written_type = parser.parse_type()
        parser.parse_punctuation("->")
        result_type = parser.parse_type()
        resolved_original, resolved_behavior, resolved_written = parser.resolve_operands([original_pc, behavior_pc, pc_written], [pc_type, pc_type, written_type], parser.pos)
        return cls(resolved_original, resolved_behavior, resolved_written, width_bytes=width_bytes, result_type=result_type)

    def print(self, printer: Printer) -> None:
        """Print readable PC-advance syntax."""

        printer.print_string(" ")
        printer.print_operand(self.original_pc)
        printer.print_string(", ")
        printer.print_operand(self.behavior_pc)
        printer.print_string(", ")
        printer.print_operand(self.pc_written)
        printer.print_string(" width ")
        printer.print_string(str(self.width_bytes.data))
        printer.print_string(" : ")
        printer.print_attribute(self.original_pc.type)
        printer.print_string(", ")
        printer.print_attribute(self.pc_written.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.result.type)

    def verify_(self) -> None:
        if not isinstance(self.original_pc.type, IntegerType):
            raise VerifyException("coredsl.pc.advance original PC must be an integer")
        if self.behavior_pc.type != self.original_pc.type:
            raise VerifyException("coredsl.pc.advance behavior PC type must match original PC type")
        if self.pc_written.type != i1:
            raise VerifyException("coredsl.pc.advance pc_written must be i1")
        if self.result.type != self.original_pc.type:
            raise VerifyException("coredsl.pc.advance result type must match original PC type")
        if int(self.width_bytes.data) <= 0:
            raise VerifyException("coredsl.pc.advance width_bytes must be positive")


@irdl_op_definition
class EncoderOp(IRDLOperation):
    """Priority-encode a list of one-bit predicates into an integer selector.

    Role:
    Represent the conversion from mutually-exclusive or priority-ordered guards to
    a compact selector value using typed operands, rather than encoding that logic
    in a guarded select operation.

    Goal:
    Feed indexed n-way selection with selector value `0` when no guard is true and
    selector value `i + 1` for the first true guard at operand index `i`.
    """

    name = "coredsl.encoder"
    guards = var_operand_def(i1)
    result = result_def()
    traits = traits_def(Pure())

    def __init__(self, guards: Sequence[SSAValue], *, result_type: Attribute | None = None):
        out_ty = IntegerType(len(guards).bit_length()) if result_type is None else result_type
        super().__init__(operands=[list(guards)], result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "EncoderOp":
        guards: list[SSAValue] = []
        while True:
            guards.append(parser.parse_unresolved_operand())
            if parser.parse_optional_punctuation(":") is not None:
                break
            parser.parse_punctuation(",")
        guard_types: list[Attribute] = []
        for index in range(len(guards)):
            if index:
                parser.parse_punctuation(",")
            guard_types.append(parser.parse_type())
        parser.parse_punctuation("->")
        result_ty = parser.parse_type()
        return EncoderOp(parser.resolve_operands(guards, guard_types, parser.pos), result_type=result_ty)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_list(self.guards, printer.print_operand)
        printer.print_string(" : ")
        printer.print_list([guard.type for guard in self.guards], printer.print_attribute)
        printer.print_string(" -> ")
        printer.print_attribute(self.result.type)

    def verify_(self) -> None:
        if not self.guards:
            raise VerifyException("coredsl.encoder requires at least one guard")
        if not isinstance(self.result.type, IntegerType):
            raise VerifyException("coredsl.encoder result must be an integer")
        expected_width = len(self.guards).bit_length()
        if int(self.result.type.width.data) != expected_width:
            raise VerifyException(f"coredsl.encoder result width must be {expected_width} for {len(self.guards)} guards")


@irdl_op_definition
class DecoderOp(IRDLOperation):
    """Decode one integer selector into one-bit equality flags for a range.

    Role:
    Provide a typed structural inverse of `coredsl.encoder` for consumers that need
    explicit guard bits for a contiguous integer selector range.

    Goal:
    Produce one i1 result for every integer in the half-open range `[lb, ub)`, where
    result `i` is true iff the selector equals `lb + i`.
    """

    name = "coredsl.decoder"
    selector = operand_def()
    lb = prop_def(IntAttr)
    ub = prop_def(IntAttr)
    outputs = var_result_def(i1)
    traits = traits_def(Pure())

    def __init__(self, selector: SSAValue, *, lb: int, ub: int):
        super().__init__(operands=[selector], properties={"lb": IntAttr(lb), "ub": IntAttr(ub)}, result_types=[[i1] * max(0, ub - lb)])

    @classmethod
    def parse(cls, parser: Parser) -> "DecoderOp":
        """Parse decoder range and selector type."""

        selector = parser.parse_unresolved_operand()
        parser.parse_punctuation("[")
        lb = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation(",")
        ub = parser.parse_integer(allow_negative=False)
        parser.parse_punctuation(")")
        parser.parse_punctuation(":")
        selector_type = parser.parse_type()
        resolved_selector = parser.resolve_operand(selector, selector_type, parser.pos)
        return cls(resolved_selector, lb=lb, ub=ub)

    def print(self, printer: Printer) -> None:
        """Print readable decoder range syntax."""

        printer.print_string(" ")
        printer.print_operand(self.selector)
        printer.print_string("[")
        printer.print_string(str(self.lb.data))
        printer.print_string(", ")
        printer.print_string(str(self.ub.data))
        printer.print_string(") : ")
        printer.print_attribute(self.selector.type)

    def verify_(self) -> None:
        if not isinstance(self.selector.type, IntegerType):
            raise VerifyException("coredsl.decoder selector must be an integer")
        lb = int(self.lb.data)
        ub = int(self.ub.data)
        if ub <= lb:
            raise VerifyException("coredsl.decoder requires ub > lb")
        if len(self.outputs) != ub - lb:
            raise VerifyException("coredsl.decoder output count must match ub - lb")


@irdl_op_definition
class SelectNOp(IRDLOperation):
    """Select one value from an indexed list of same-typed candidates.

    Role:
    Represent an n-way multiplexer with an explicit integer selector and same-typed
    data operands.

    Goal:
    Keep selection semantics simple and hardware-like: operand zero is the selector,
    operand `1 + i` is selected when the selector value is `i`.
    """

    name = "coredsl.selectn"
    selector = operand_def()
    values = var_operand_def()
    result = result_def()
    irdl_options = (AttrSizedOperandSegments(as_property=True),)
    traits = traits_def(Pure())

    def __init__(self, selector: SSAValue, values: Sequence[SSAValue], *, result_type: Attribute | None = None):
        out_ty = values[0].type if result_type is None and values else result_type
        super().__init__(operands=[selector, list(values)], result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "SelectNOp":
        selector = parser.parse_unresolved_operand()
        values: list[SSAValue] = []
        parser.parse_punctuation("[")
        if parser.parse_optional_punctuation("]") is None:
            while True:
                value = parser.parse_unresolved_operand()
                values.append(value)
                if parser.parse_optional_punctuation("]") is not None:
                    break
                parser.parse_punctuation(",")
        parser.parse_punctuation(":")
        selector_ty = parser.parse_type()
        value_types: list[Attribute] = []
        for _ in values:
            parser.parse_punctuation(",")
            value_types.append(parser.parse_type())
        parser.parse_punctuation("->")
        result_ty = parser.parse_type()
        resolved = parser.resolve_operands([selector, *values], [selector_ty, *value_types], parser.pos)
        return SelectNOp(resolved[0], resolved[1:], result_type=result_ty)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.selector)
        printer.print_string(" [")
        for index, value in enumerate(self.values):
            if index:
                printer.print_string(", ")
            printer.print_operand(value)
        printer.print_string("] : ")
        printer.print_attribute(self.selector.type)
        for value in self.values:
            printer.print_string(", ")
            printer.print_attribute(value.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.result.type)

    def verify_(self) -> None:
        if len(self.values) < 2:
            raise VerifyException("coredsl.selectn requires at least two data values")
        if not isinstance(self.selector.type, IntegerType):
            raise VerifyException("coredsl.selectn selector must be an integer")
        expected_width = (len(self.values) - 1).bit_length()
        if int(self.selector.type.width.data) != expected_width:
            raise VerifyException(f"coredsl.selectn selector width must be {expected_width} for {len(self.values)} values")
        for value in self.values:
            if value.type != self.result.type:
                raise VerifyException("coredsl.selectn values must match result type")


@irdl_op_definition
class ArrayReadOp(IRDLOperation):
    """Read one lane from an executable CoreDSL array value.

    Role:
    Represent CoreDSL architectural array reads as pure SSA vector lane reads
    with an optional predicate and passthrough value, mirroring the OHLS
    array-by-value read contract.

    Goal:
    Make dynamic register-file and memory reads explicit before later
    if-conversion removes structured control flow.
    """

    name = "coredsl.array.read"
    array = operand_def(VectorType)
    index = operand_def()
    guard = opt_operand_def(i1)
    passthru = opt_operand_def()
    value = result_def()
    irdl_options = (AttrSizedOperandSegments(as_property=True),)
    traits = traits_def(Pure())

    def __init__(self, array: SSAValue, index: SSAValue, value_type: Attribute, *, guard: SSAValue | None = None, passthru: SSAValue | None = None):
        super().__init__(operands=[array, index, guard, passthru], result_types=[value_type])

    @classmethod
    def parse(cls, parser: Parser) -> "ArrayReadOp":
        array = parser.parse_operand()
        parser.parse_punctuation("[")
        index = parser.parse_operand()
        parser.parse_punctuation("]")
        guard: SSAValue | None = None
        passthru: SSAValue | None = None
        if parser.parse_optional_punctuation(",") is not None:
            guard = parser.parse_operand()
            parser.parse_punctuation(",")
            passthru = parser.parse_operand()
        parser.parse_punctuation(":")
        _array_ty = parser.parse_type()
        if guard is not None:
            parser.parse_punctuation(",")
            _guard_ty = parser.parse_type()
            parser.parse_punctuation(",")
            _passthru_ty = parser.parse_type()
        parser.parse_punctuation("->")
        value_ty = parser.parse_type()
        return ArrayReadOp(array, index, value_ty, guard=guard, passthru=passthru)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.array)
        printer.print_string("[")
        printer.print_operand(self.index)
        printer.print_string("]")
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_operand(self.guard)
            printer.print_string(", ")
            printer.print_operand(self.passthru)
        printer.print_string(" : ")
        printer.print_attribute(self.array.type)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_attribute(self.guard.type)
            printer.print_string(", ")
            printer.print_attribute(self.passthru.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.value.type)

    def verify_(self) -> None:
        if not isinstance(self.index.type, (IntegerType, IndexType)):
            raise VerifyException("coredsl.array.read index must be an integer or index")
        vec_ty = self.array.type
        if vec_ty.get_num_dims() != 1:
            raise VerifyException("coredsl.array.read requires rank-1 vector arrays")
        if self.value.type != vec_ty.element_type:
            raise VerifyException("coredsl.array.read result type must match array element")
        if self.guard is None and self.passthru is not None:
            raise VerifyException("coredsl.array.read passthru requires an explicit guard")
        if self.guard is not None:
            if self.passthru is None:
                raise VerifyException("coredsl.array.read guarded form requires passthru value")
            if self.passthru.type != self.value.type:
                raise VerifyException("coredsl.array.read passthru type must match read result type")
        idx_owner = getattr(self.index, "owner", None)
        idx_attr = getattr(idx_owner, "value", None)
        if isinstance(idx_attr, IntegerAttr):
            idx = int(idx_attr.value.data)
            extent = int(vec_ty.get_shape()[0])
            if idx < 0 or idx >= extent:
                raise VerifyException(f"coredsl.array.read constant index {idx} out of range [0,{extent - 1}]")


@irdl_op_definition
class ArrayUpdateOp(IRDLOperation):
    """Return one updated executable CoreDSL array value.

    Role:
    Capture CoreDSL architectural array writes as pure SSA vector updates with an
    optional predicate, mirroring the OHLS array-by-value update contract.

    Goal:
    Let later if-conversion preserve guarded writes without introducing spurious
    memory side effects.
    """

    name = "coredsl.array.update"
    array = operand_def(VectorType)
    index = operand_def()
    value = operand_def()
    guard = opt_operand_def(i1)
    out = result_def(VectorType)
    irdl_options = (AttrSizedOperandSegments(as_property=True),)
    traits = traits_def(Pure())

    def __init__(self, array: SSAValue, index: SSAValue, value: SSAValue, *, guard: SSAValue | None = None, result_type: Attribute | None = None):
        out_ty = array.type if result_type is None else result_type
        super().__init__(operands=[array, index, value, guard], result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "ArrayUpdateOp":
        array = parser.parse_operand()
        parser.parse_punctuation("[")
        index = parser.parse_operand()
        parser.parse_punctuation("]")
        parser.parse_punctuation(",")
        value = parser.parse_operand()
        guard: SSAValue | None = None
        if parser.parse_optional_punctuation(",") is not None:
            guard = parser.parse_operand()
        parser.parse_punctuation(":")
        _array_ty = parser.parse_type()
        parser.parse_punctuation(",")
        _value_ty = parser.parse_type()
        if guard is not None:
            parser.parse_punctuation(",")
            _guard_ty = parser.parse_type()
        parser.parse_punctuation("->")
        out_ty = parser.parse_type()
        return ArrayUpdateOp(array, index, value, guard=guard, result_type=out_ty)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.array)
        printer.print_string("[")
        printer.print_operand(self.index)
        printer.print_string("], ")
        printer.print_operand(self.value)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_operand(self.guard)
        printer.print_string(" : ")
        printer.print_attribute(self.array.type)
        printer.print_string(", ")
        printer.print_attribute(self.value.type)
        if self.guard is not None:
            printer.print_string(", ")
            printer.print_attribute(self.guard.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.out.type)

    def verify_(self) -> None:
        if not isinstance(self.index.type, (IntegerType, IndexType)):
            raise VerifyException("coredsl.array.update index must be an integer or index")
        vec_ty = self.array.type
        if vec_ty.get_num_dims() != 1:
            raise VerifyException("coredsl.array.update requires rank-1 vector arrays")
        if self.value.type != vec_ty.element_type:
            raise VerifyException("coredsl.array.update lane value type must match array element")
        if self.out.type != vec_ty:
            raise VerifyException("coredsl.array.update result type must match input array vector type")
        idx_owner = getattr(self.index, "owner", None)
        idx_attr = getattr(idx_owner, "value", None)
        if isinstance(idx_attr, IntegerAttr):
            idx = int(idx_attr.value.data)
            extent = int(vec_ty.get_shape()[0])
            if idx < 0 or idx >= extent:
                raise VerifyException(f"coredsl.array.update constant index {idx} out of range [0,{extent - 1}]")


@irdl_op_definition
class ArraySyncOp(IRDLOperation):
    """Synchronize an executable CoreDSL array value with prior reads.

    Role:
    Reify read-before-write dependencies before an array update so the
    array-by-value form can later lower back to memory without losing WAR order.

    Goal:
    Match the dependency-preservation role of `ohls.array.sync` in a CoreDSL
    executable representation.
    """

    name = "coredsl.array.sync"
    array = operand_def(VectorType)
    deps = var_operand_def()
    out = result_def(VectorType)
    traits = traits_def(Pure())

    def __init__(self, array: SSAValue, deps: Sequence[SSAValue], *, result_type: Attribute | None = None):
        out_ty = array.type if result_type is None else result_type
        super().__init__(operands=[array, list(deps)], result_types=[out_ty])

    @classmethod
    def parse(cls, parser: Parser) -> "ArraySyncOp":
        array = parser.parse_operand()
        deps: list[SSAValue] = []
        while parser.parse_optional_punctuation(",") is not None:
            deps.append(parser.parse_operand())
        parser.parse_punctuation(":")
        _array_ty = parser.parse_type()
        dep_tys: list[Attribute] = []
        while parser.parse_optional_punctuation(",") is not None:
            dep_tys.append(parser.parse_type())
        parser.parse_punctuation("->")
        out_ty = parser.parse_type()
        if len(dep_tys) != len(deps):
            parser.raise_error("coredsl.array.sync dependency operand/type arity mismatch", at_position=parser.pos)
        return ArraySyncOp(array, deps, result_type=out_ty)

    def print(self, printer: Printer) -> None:
        printer.print_string(" ")
        printer.print_operand(self.array)
        for dep in self.deps:
            printer.print_string(", ")
            printer.print_operand(dep)
        printer.print_string(" : ")
        printer.print_attribute(self.array.type)
        for dep in self.deps:
            printer.print_string(", ")
            printer.print_attribute(dep.type)
        printer.print_string(" -> ")
        printer.print_attribute(self.out.type)

    def verify_(self) -> None:
        vec_ty = self.array.type
        if vec_ty.get_num_dims() != 1:
            raise VerifyException("coredsl.array.sync requires rank-1 vector arrays")
        if self.out.type != vec_ty:
            raise VerifyException("coredsl.array.sync result type must match input array vector type")


@irdl_op_definition
class AlwaysOp(IRDLOperation):
    """One CoreDSL always block."""

    name = "coredsl.always"
    block_name = prop_def(StringAttr)
    cdsl_attrs = prop_def(ArrayAttr[Attribute])
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $block_name `,` $cdsl_attrs `>` $body attr-dict"

    def __init__(self, *, block_name: str, attrs: Sequence[Attribute], body: Region):
        super().__init__(properties={"block_name": StringAttr(block_name), "cdsl_attrs": _attr_array(attrs)}, regions=[body])


@irdl_op_definition
class ExprStatementOp(IRDLOperation):
    """CoreDSL expression statement."""

    name = "coredsl.expr_stmt"
    expr = prop_def(ExprAttr)
    assembly_format = "$expr attr-dict"

    def __init__(self, expr: ExprAttr):
        super().__init__(properties={"expr": expr})


@irdl_op_definition
class ReturnOp(IRDLOperation):
    """CoreDSL return statement."""

    name = "coredsl.return"
    expr = prop_def(Attribute)
    assembly_format = "$expr attr-dict"

    def __init__(self, expr: Attribute | None):
        super().__init__(properties={"expr": expr if expr is not None else NoneAttr()})


@irdl_op_definition
class IfOp(IRDLOperation):
    """CoreDSL if statement containing branch operations."""

    name = "coredsl.if"
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$body attr-dict"

    def __init__(self, body: Region):
        super().__init__(regions=[body])


@irdl_op_definition
class IfBranchOp(IRDLOperation):
    """One CoreDSL if or else-if branch."""

    name = "coredsl.if_branch"
    cond = prop_def(ExprAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$cond $body attr-dict"

    def __init__(self, cond: ExprAttr, body: Region):
        super().__init__(properties={"cond": cond}, regions=[body])


@irdl_op_definition
class ElseOp(IRDLOperation):
    """CoreDSL else branch."""

    name = "coredsl.else"
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$body attr-dict"

    def __init__(self, body: Region):
        super().__init__(regions=[body])


@irdl_op_definition
class WhileOp(IRDLOperation):
    """CoreDSL while loop."""

    name = "coredsl.while"
    cond = prop_def(ExprAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$cond $body attr-dict"

    def __init__(self, cond: ExprAttr, body: Region):
        super().__init__(properties={"cond": cond}, regions=[body])


@irdl_op_definition
class DoWhileOp(IRDLOperation):
    """CoreDSL do-while loop."""

    name = "coredsl.do_while"
    cond = prop_def(ExprAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$body `while` $cond attr-dict"

    def __init__(self, cond: ExprAttr, body: Region):
        super().__init__(properties={"cond": cond}, regions=[body])


@irdl_op_definition
class ForOp(IRDLOperation):
    """CoreDSL for loop."""

    name = "coredsl.for"
    init_expr = prop_def(Attribute)
    cond = prop_def(Attribute)
    step = prop_def(ArrayAttr[Attribute])
    init = region_def()
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $init_expr `,` $cond `,` $step `>` $init $body attr-dict"

    def __init__(self, *, init_expr: Attribute | None, cond: Attribute | None, step: Sequence[Attribute], init: Region, body: Region):
        super().__init__(properties={"init_expr": init_expr if init_expr is not None else NoneAttr(), "cond": cond if cond is not None else NoneAttr(), "step": _attr_array(step)}, regions=[init, body])


@irdl_op_definition
class SwitchOp(IRDLOperation):
    """CoreDSL switch statement."""

    name = "coredsl.switch"
    cond = prop_def(ExprAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$cond $body attr-dict"

    def __init__(self, cond: ExprAttr, body: Region):
        super().__init__(properties={"cond": cond}, regions=[body])


@irdl_op_definition
class SwitchCaseOp(IRDLOperation):
    """CoreDSL switch case/default group."""

    name = "coredsl.switch_case"
    labels = prop_def(ArrayAttr[Attribute])
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$labels $body attr-dict"

    def __init__(self, labels: Sequence[Attribute], body: Region):
        super().__init__(properties={"labels": _attr_array(labels)}, regions=[body])


@irdl_op_definition
class BreakOp(IRDLOperation):
    """CoreDSL break statement."""

    name = "coredsl.break"
    assembly_format = "attr-dict"


@irdl_op_definition
class ContinueOp(IRDLOperation):
    """CoreDSL continue statement."""

    name = "coredsl.continue"
    assembly_format = "attr-dict"


@irdl_op_definition
class SpawnOp(IRDLOperation):
    """CoreDSL spawn statement."""

    name = "coredsl.spawn"
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "$body attr-dict"

    def __init__(self, body: Region):
        super().__init__(regions=[body])


CoreDSL = Dialect(
    "coredsl",
    [
        ProgramOp,
        ImportOp,
        IsaOp,
        SectionOp,
        DeclarationOp,
        FunctionOp,
        InstructionOp,
        ExecutableInstructionOp,
        ExecutableYieldOp,
        ExecutableDispatchOp,
        ExtractMatchAnyOp,
        StateReadOp,
        StateUpdateOp,
        PcAdvanceOp,
        EncoderOp,
        DecoderOp,
        SelectNOp,
        ArrayReadOp,
        ArrayUpdateOp,
        ArraySyncOp,
        AlwaysOp,
        ExprStatementOp,
        ReturnOp,
        IfOp,
        IfBranchOp,
        ElseOp,
        WhileOp,
        DoWhileOp,
        ForOp,
        SwitchOp,
        SwitchCaseOp,
        BreakOp,
        ContinueOp,
        SpawnOp,
    ],
    [
        ExprAttr,
        TypeSpecAttr,
        AttributeAttr,
        InitializerAttr,
        DeclaratorAttr,
        ParameterAttr,
        EncodingAttr,
        DecodeCaseAttr,
    ],
)

__all__ = [name for name in globals() if name.endswith("Op") or name.endswith("Attr")] + ["CoreDSL"]
