from __future__ import annotations

import importlib.util
import json
from pathlib import Path

from coredsl.dialect.dialect import CoreDSL, ExecutableDispatchOp, ExtractMatchAnyOp, ExprAttr, ExprStatementOp, PcAdvanceOp
from coredsl.dialect.dialect import StateReadOp as CoreDSLStateReadOp
from coredsl.dialect.dialect import StateUpdateOp as CoreDSLStateUpdateOp
from scheduling.ir.ohls_dialect import ArrayReadOp as OhlsArrayReadOp
from scheduling.ir.ohls_dialect import ScratchpadOp
from scheduling.ir.ohls_tool import make_context
from xdsl.context import Context
from xdsl.dialects import arith, cf, comb, func, hw, memref, scf, vector
from xdsl.dialects.builtin import Builtin, IntegerType, MemRefType
from xdsl.ir import Attribute, Operation, ParametrizedAttribute
from xdsl.parser import Parser


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def _load_dump_flow_module():
    """Load the RV32I fixture dump script as a test module.

    Role:
    Import the example script from its fixture location without turning the
    fixture directory into a Python package.

    Goal:
    Test the same user-facing script that the README documents while keeping the
    generated files isolated in pytest's temporary directory.
    """

    script = FIXTURE_DIR / "dump_flow.py"
    spec = importlib.util.spec_from_file_location("rv32i_dump_flow", script)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def _coredsl_context() -> Context:
    """Return an xDSL context that can parse the CoreDSL dialect dump."""

    ctx = Context()
    ctx.load_dialect(Builtin)
    ctx.load_dialect(CoreDSL)
    return ctx


def _executable_coredsl_context() -> Context:
    """Return an xDSL context for executable CoreDSL MLIR artifacts.

    Role:
    Load the CoreDSL container dialect plus the executable dialects used inside
    instruction behavior regions.

    Goal:
    Parse the generated artifact through typed xDSL operations rather than by
    scanning the printed MLIR text.
    """

    ctx = _coredsl_context()
    ctx.load_dialect(arith.Arith)
    ctx.load_dialect(cf.Cf)
    ctx.load_dialect(comb.Comb)
    ctx.load_dialect(func.Func)
    ctx.load_dialect(hw.HW)
    ctx.load_dialect(memref.MemRef)
    ctx.load_dialect(scf.Scf)
    ctx.load_dialect(vector.Vector)
    return ctx


def _contains_expr_attr(attr: Attribute) -> bool:
    """Return whether an attribute tree contains a CoreDSL expression attr."""

    if isinstance(attr, ExprAttr):
        return True
    if isinstance(attr, ParametrizedAttribute):
        return any(_contains_expr_attr(param) for param in attr.parameters)
    return False


def _op_contains_expr_attr(op: Operation) -> bool:
    """Return whether an operation property/attribute stores `#coredsl.expr`."""

    return any(_contains_expr_attr(attr) for attr in op.properties.values()) or any(_contains_expr_attr(attr) for attr in op.attributes.values())


def test_rv32i_dump_flow_writes_ast_coredsl_and_ohls_artifacts(tmp_path: Path) -> None:
    """Exercise the documented RV32I CoreDSL dump flow.

    Role:
    Validate the example that walks through AST JSON, CoreDSL MLIR, scratchpad
    OHLS, and array-by-value OHLS.

    Goal:
    Keep the example from drifting as the parser/dialect/lowering APIs evolve.
    """

    dump_flow = _load_dump_flow_module()
    manifest = dump_flow.dump_flow(
        model_path=FIXTURE_DIR / "RV32I.core_desc",
        out_dir=tmp_path,
        program_words=(0x00000073,),
        memory_depth=64,
    )

    artifact_paths = {key: Path(value) for key, value in manifest["artifacts"].items()}
    for path in artifact_paths.values():
        assert path.exists()
    manifest_path = tmp_path / "manifest.json"
    assert manifest_path.exists()

    ast_payload = json.loads(artifact_paths["ast_json"].read_text(encoding="utf-8"))
    assert ast_payload["ast"]["node"] == "SourceFile"
    assert ast_payload["node_counts"]["InstructionDef"] >= 42
    assert manifest["iss_instruction_count"] == 42

    coredsl_module = Parser(
        _coredsl_context(),
        artifact_paths["coredsl_mlir"].read_text(encoding="utf-8"),
        name=str(artifact_paths["coredsl_mlir"]),
    ).parse_module()
    coredsl_module.verify()

    executable_coredsl_module = Parser(
        _executable_coredsl_context(),
        artifact_paths["coredsl_executable_mlir"].read_text(encoding="utf-8"),
        name=str(artifact_paths["coredsl_executable_mlir"]),
    ).parse_module()
    executable_coredsl_module.verify()
    executable_ops = list(executable_coredsl_module.walk())
    assert not any(isinstance(op, ExprStatementOp) for op in executable_ops)
    assert not any(_op_contains_expr_attr(op) for op in executable_ops)
    assert any(isinstance(op, arith.AddiOp) for op in executable_ops)
    assert any(isinstance(op, arith.SelectOp) for op in executable_ops)
    assert any(isinstance(op, scf.IfOp) for op in executable_ops)
    assert not any(isinstance(op, cf.ConditionalBranchOp) for op in executable_ops)
    assert any(isinstance(op, CoreDSLStateReadOp) and op.index is not None for op in executable_ops)
    assert any(isinstance(op, CoreDSLStateReadOp) and op.index is None for op in executable_ops)
    assert any(isinstance(op, CoreDSLStateUpdateOp) and op.index is not None for op in executable_ops)
    assert any(isinstance(op, CoreDSLStateUpdateOp) and op.index is None for op in executable_ops)
    assert not any(isinstance(op, memref.GetGlobalOp) for op in executable_ops)
    assert not any(isinstance(op, memref.LoadOp) for op in executable_ops)
    assert not any(isinstance(op, memref.StoreOp) for op in executable_ops)
    assert not any(isinstance(op, memref.GetGlobalOp) and isinstance(op.memref.type, MemRefType) and op.memref.type.get_num_dims() == 1 for op in executable_ops)
    assert not any(isinstance(op, memref.LoadOp) and isinstance(op.memref.type, MemRefType) and op.memref.type.get_num_dims() == 1 for op in executable_ops)
    assert not any(isinstance(op, memref.StoreOp) and isinstance(op.memref.type, MemRefType) and op.memref.type.get_num_dims() == 1 for op in executable_ops)
    assert not any(isinstance(op, func.CallOp) for op in executable_ops)

    switch_loop_module = Parser(
        _executable_coredsl_context(),
        artifact_paths["coredsl_switch_loop_mlir"].read_text(encoding="utf-8"),
        name=str(artifact_paths["coredsl_switch_loop_mlir"]),
    ).parse_module()
    switch_loop_module.verify()
    switch_loop_ops = list(switch_loop_module.walk())
    assert any(isinstance(op, scf.WhileOp) for op in switch_loop_ops)
    assert not any(isinstance(op, ExecutableDispatchOp) for op in switch_loop_ops)
    assert not any(isinstance(op, func.CallOp) and op.callee.string_value() == "rv32i_fetch" for op in switch_loop_ops)
    assert any(isinstance(op, ExtractMatchAnyOp) for op in switch_loop_ops)
    assert not any(isinstance(op, PcAdvanceOp) for op in switch_loop_ops)
    assert not any(
        isinstance(op, arith.CmpiOp)
        and int(op.predicate.value.data) == 0
        and getattr(op.lhs, "name_hint", None) == "PC"
        and getattr(op.rhs, "name_hint", None) == "PC"
        for op in switch_loop_ops
    )
    assert any(isinstance(op, CoreDSLStateReadOp) and op.lanes is not None and int(op.lanes.data) == 4 for op in switch_loop_ops)
    assert any(isinstance(op, CoreDSLStateUpdateOp) and op.lanes is not None and int(op.lanes.data) == 4 for op in switch_loop_ops)
    assert any(isinstance(op, hw.HWModuleOp) for op in switch_loop_ops)
    assert any(isinstance(op, hw.InstanceOp) for op in switch_loop_ops)
    assert any(
        isinstance(value.owner, comb.ConcatOp) and isinstance(value.type, IntegerType) and int(value.type.width.data) == 32
        for op in switch_loop_ops
        if isinstance(op, hw.InstanceOp)
        for value in op.inputs
    )
    assert any(isinstance(op, arith.AddiOp) for op in switch_loop_ops)

    scratchpad_module = Parser(
        make_context(),
        artifact_paths["ohls_scratchpad_mlir"].read_text(encoding="utf-8"),
        name=str(artifact_paths["ohls_scratchpad_mlir"]),
    ).parse_module()
    scratchpad_module.verify()
    assert any(isinstance(op, ScratchpadOp) for op in scratchpad_module.walk())

    array_value_module = Parser(
        make_context(),
        artifact_paths["ohls_array_value_mlir"].read_text(encoding="utf-8"),
        name=str(artifact_paths["ohls_array_value_mlir"]),
    ).parse_module()
    array_value_module.verify()
    assert any(isinstance(op, OhlsArrayReadOp) for op in array_value_module.walk())
    assert not any(isinstance(op, ScratchpadOp) for op in array_value_module.walk())
