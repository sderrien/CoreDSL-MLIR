from __future__ import annotations

import pytest

from coredsl.dialect import CoreDSLLowerExtractMatchAnyPass, CoreDSLMergeExtractMatchAnyPass
from coredsl.dialect.dialect import CoreDSL, DecodeCaseAttr, ExtractMatchAnyOp
from xdsl.context import Context
from xdsl.dialects import arith, comb, func
from xdsl.dialects.builtin import Builtin, ModuleOp, i1, i32
from xdsl.ir import Block, Region
from xdsl.parser import Parser
from xdsl.printer import Printer
from io import StringIO


def test_extract_match_any_verifies_half_open_range_and_case_values() -> None:
    """Check the CoreDSL fused decode predicate verifier.

    Role:
    Exercise the MLIR-style `[low, high)` range contract and finite value domain
    for `coredsl.extract_match_any`.

    Goal:
    Catch malformed decoder predicates before they reach control simplification or
    user-facing MLIR artifacts.
    """

    module = _module_returning(ExtractMatchAnyOp, low=0, high=7, cases=[DecodeCaseAttr.get(3, ["LB"])])
    module.verify()

    with pytest.raises(Exception, match="0 <= low < high"):
        _module_returning(ExtractMatchAnyOp, low=7, high=7, cases=[DecodeCaseAttr.get(3, ["LB"])]).verify()

    with pytest.raises(Exception, match="does not fit"):
        _module_returning(ExtractMatchAnyOp, low=0, high=7, cases=[DecodeCaseAttr.get(128, ["TOO_BIG"])]).verify()


def test_merge_extract_match_any_or_combines_values_and_mnemonics() -> None:
    """Merge OR of compatible decode predicates into one predicate.

    Role:
    Build two predicates over the same instruction SSA value and same bit range,
    including an overlapping integer case with distinct mnemonic metadata.

    Goal:
    Prove the simplification keeps the boolean semantics while preserving the
    union of instruction mnemonics associated with each decode value.
    """

    entry = Block(arg_types=[i32])
    instr = entry.args[0]
    lhs = ExtractMatchAnyOp(instr, 0, 7, [DecodeCaseAttr.get(3, ["LB"])])
    rhs = ExtractMatchAnyOp(instr, 0, 7, [DecodeCaseAttr.get(3, ["LH"]), DecodeCaseAttr.get(19, ["ADDI"])])
    or_op = arith.OrIOp(lhs.result, rhs.result, i1)
    entry.add_op(lhs)
    entry.add_op(rhs)
    entry.add_op(or_op)
    entry.add_op(func.ReturnOp(or_op.result))
    module = ModuleOp([func.FuncOp.from_region("merge", (i32,), (i1,), Region(entry))])

    CoreDSLMergeExtractMatchAnyPass().apply(Context(), module)
    module.verify()

    extract_ops = [op for op in module.walk() if isinstance(op, ExtractMatchAnyOp)]
    assert len(extract_ops) == 1
    merged = extract_ops[0]
    assert [(int(case.value.value.data), [name.data for name in case.mnemonics.data]) for case in merged.cases.data] == [
        (3, ["LB", "LH"]),
        (19, ["ADDI"]),
    ]
    assert not any(isinstance(op, arith.OrIOp) for op in module.walk())


def test_merge_extract_match_any_or_requires_same_input_and_range() -> None:
    """Do not merge predicates with different ranges."""

    entry = Block(arg_types=[i32])
    instr = entry.args[0]
    lhs = ExtractMatchAnyOp(instr, 0, 7, [DecodeCaseAttr.get(3, ["LB"])])
    rhs = ExtractMatchAnyOp(instr, 7, 12, [DecodeCaseAttr.get(3, ["OTHER"])])
    or_op = arith.OrIOp(lhs.result, rhs.result, i1)
    entry.add_op(lhs)
    entry.add_op(rhs)
    entry.add_op(or_op)
    entry.add_op(func.ReturnOp(or_op.result))
    module = ModuleOp([func.FuncOp.from_region("no_merge", (i32,), (i1,), Region(entry))])

    CoreDSLMergeExtractMatchAnyPass().apply(Context(), module)
    module.verify()

    assert sum(1 for op in module.walk() if isinstance(op, ExtractMatchAnyOp)) == 2
    assert any(isinstance(op, arith.OrIOp) for op in module.walk())


def test_lower_extract_match_any_pass_legalizes_to_arith() -> None:
    """Legalize the CoreDSL fused predicate before OHLS scheduling.

    Role:
    Exercise the final lowering step used by the CoreDSL-to-OHLS flow after
    decode-specific simplification has consumed `coredsl.extract_match_any`.

    Goal:
    Ensure scheduler-facing IR can represent the same membership predicate using
    only generic arithmetic operations.
    """

    module = _module_returning(
        ExtractMatchAnyOp,
        low=2,
        high=5,
        cases=[DecodeCaseAttr.get(1, ["A"]), DecodeCaseAttr.get(6, ["B"])],
    )

    CoreDSLLowerExtractMatchAnyPass().apply(Context(), module)
    module.verify()

    ops = list(module.walk())
    assert not any(isinstance(op, ExtractMatchAnyOp) for op in ops)
    assert any(isinstance(op, comb.ExtractOp) for op in ops)
    assert not any(isinstance(op, arith.ShRUIOp) for op in ops)
    assert sum(1 for op in ops if isinstance(op, arith.CmpiOp)) == 2
    assert any(isinstance(op, arith.OrIOp) for op in ops)


def test_extract_match_any_custom_syntax_roundtrips() -> None:
    """Parse and print the readable decode-membership assembly form."""

    ctx = Context()
    ctx.load_dialect(Builtin)
    ctx.load_dialect(CoreDSL)
    ctx.load_dialect(func.Func)
    module = Parser(
        ctx,
        """
builtin.module {
  func.func @predicate(%instr : i32) -> i1 {
    %hit = coredsl.extract_match_any %instr[0, 7) cases {3 => ["LB", "LH"], 19 => ["ADDI"]} : i32
    func.return %hit : i1
  }
}
""",
    ).parse_module()
    module.verify()

    extract = next(op for op in module.walk() if isinstance(op, ExtractMatchAnyOp))
    assert int(extract.low.value.data) == 0
    assert int(extract.high.value.data) == 7
    assert [(int(case.value.value.data), [name.data for name in case.mnemonics.data]) for case in extract.cases.data] == [
        (3, ["LB", "LH"]),
        (19, ["ADDI"]),
    ]

    stream = StringIO()
    Printer(stream=stream).print_op(module)
    printed = stream.getvalue()
    assert "coredsl.extract_match_any" in printed
    assert "cases {3 => [\"LB\", \"LH\"], 19 => [\"ADDI\"]}" in printed


def _module_returning(op_cls: type[ExtractMatchAnyOp], *, low: int, high: int, cases: list[DecodeCaseAttr]) -> ModuleOp:
    """Build a minimal function returning one extract-match predicate."""

    entry = Block(arg_types=[i32])
    op = op_cls(entry.args[0], low, high, cases)
    entry.add_op(op)
    entry.add_op(func.ReturnOp(op.result))
    return ModuleOp([func.FuncOp.from_region("predicate", (i32,), (i1,), Region(entry))])
