from __future__ import annotations

from coredsl.dialect import CoreDSLFlattenCombLogicPass
from xdsl.context import Context
from xdsl.dialects import comb, func
from xdsl.dialects.builtin import ModuleOp, i1
from xdsl.ir import Block, Region


def test_flatten_nested_comb_and_or() -> None:
    """Flatten nested variadic boolean comb operations.

    Role:
    Build the guard-tree shape produced by incremental CoreDSL control cleanup,
    where one `comb.and` or `comb.or` consumes the result of another same-kind op.

    Goal:
    Ensure the cleanup pass emits one n-ary op per boolean expression and removes
    repeated operands so generated structured ISS and outlined HW modules do not
    keep avoidable binary guard trees or duplicated guard terms.
    """

    module = _nested_comb_module()

    CoreDSLFlattenCombLogicPass().apply(Context(), module)
    module.verify()

    and_ops = [op for op in module.walk() if isinstance(op, comb.AndOp)]
    or_ops = [op for op in module.walk() if isinstance(op, comb.OrOp)]
    assert len(and_ops) == 1
    assert len(or_ops) == 1
    assert len(and_ops[0].operands) == 3
    assert len(or_ops[0].operands) == 3
    assert len(set(id(operand) for operand in and_ops[0].operands)) == 3
    assert len(set(id(operand) for operand in or_ops[0].operands)) == 3


def _nested_comb_module() -> ModuleOp:
    """Return a tiny function with nested `comb.and` and `comb.or` guards."""

    block = Block(arg_types=[i1, i1, i1, i1, i1, i1])
    a, b, c, d, e, f = block.args
    inner_and = comb.AndOp([a, b, a], i1)
    outer_and = comb.AndOp([c, inner_and.result, b], i1)
    inner_or = comb.OrOp([d, e, d], i1)
    outer_or = comb.OrOp([f, inner_or.result, e], i1)
    block.add_op(inner_and)
    block.add_op(outer_and)
    block.add_op(inner_or)
    block.add_op(outer_or)
    block.add_op(func.ReturnOp(outer_and.result, outer_or.result))
    return ModuleOp([func.FuncOp.from_region("nested_comb", tuple(arg.type for arg in block.args), (i1, i1), Region(block))])
