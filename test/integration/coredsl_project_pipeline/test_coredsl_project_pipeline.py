from __future__ import annotations

import json
from pathlib import Path

from coredsl.dialect.dialect import ArrayReadOp as OldCoreDSLArrayReadOp
from coredsl.dialect.dialect import ArraySyncOp as OldCoreDSLArraySyncOp
from coredsl.dialect.dialect import ArrayUpdateOp as OldCoreDSLArrayUpdateOp
from coredsl.dialect.dialect import CoreDSL, EncoderOp, ExecutableDispatchOp, ExtractMatchAnyOp, PcAdvanceOp, SelectNOp
from coredsl.dialect.dialect import StateReadOp as CoreDSLStateReadOp
from coredsl.dialect.dialect import StateUpdateOp as CoreDSLStateUpdateOp
from coredsl.manifest import load_manifest, resolve_manifest_sources
from scheduling.ir.ohls_dialect import ArrayReadOp, ScratchpadOp, UntimedLoopOp
from scheduling.ir.ohls_tool import make_context
from spechls.dialect import AlphaOp as SpecHLSAlphaOp
from spechls.dialect import ArrayType as SpecHLSArrayType
from spechls.dialect import ExitOp as SpecHLSExitOp
from spechls.dialect import GammaOp as SpecHLSGammaOp
from spechls.dialect import KernelOp as SpecHLSKernelOp
from spechls.dialect import LoadOp as SpecHLSLoadOp
from spechls.dialect import MuOp as SpecHLSMuOp
from spechls.dialect import SpecHLS
from tools import coredsl_cli
from xdsl.context import Context
from xdsl.dialects import arith, cf, comb, func, hw, memref, scf, vector
from xdsl.dialects.builtin import Builtin, IntegerType
from xdsl.ir import Operation
from xdsl.parser import Parser


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def _rv32i_manifest(tmp_path: Path, *, project_name: str = "rv32i_cli") -> Path:
    """Create a minimal CoreDSL/RV32I ohls-cli manifest for tests.

    Role:
    Provide a compact user-facing project description that exercises the active
    `tools/ohls_cli.py` path instead of isolated lowering helpers.

    Goal:
    Keep tests deterministic by using the pinned RV32I fixture and a one-word
    ECALL program image while still requiring the explicit finite memory depth
    needed by the integrated CoreDSL frontend.
    """

    manifest = tmp_path / "ohls_project.json"
    manifest.write_text(
        json.dumps(
            {
                "project_name": project_name,
                "frontend": "coredsl",
                "top_function": "rv32i_cpu",
                "coredsl_file": str((FIXTURE_DIR / "RV32I.core_desc").resolve()),
                "coredsl_isa": "RV32I",
                "coredsl_program_words": [0x00000073],
                "coredsl_memory_depth": 64,
                "target_clock_period_ps": 1000,
            },
            indent=2,
        )
        + "\n",
        encoding="utf-8",
    )
    return manifest


def test_coredsl_manifest_does_not_require_c_sources(tmp_path: Path) -> None:
    """Validate that CoreDSL projects omit C kernel/testbench sources.

    The manifest validator still requires the typed CoreDSL/RV32I fields, but
    `_resolve_manifest_sources` returns no C paths so `BuildConfig` can select
    the CoreDSL frontend cleanly.
    """

    manifest = _rv32i_manifest(tmp_path)
    payload = load_manifest(manifest)

    kernel, testbench = resolve_manifest_sources(tmp_path, payload)

    assert kernel is None
    assert testbench == ()


def test_ohls_cli_coredsl2ohls_generates_verified_ohls(tmp_path: Path) -> None:
    """Run the supported CLI target and parse the generated OHLS artifact."""

    manifest = _rv32i_manifest(tmp_path)

    rc = coredsl_cli.main(["coredsl2ohls", "--project", str(manifest)])

    assert rc == 0
    ohls_path = tmp_path / "output" / "ohls" / "rv32i_cli.ohls.mlir"
    project_path = tmp_path / "output" / "ohls" / "rv32i_cli.project.json"
    baseline_path = tmp_path / "output" / "coredsl" / "array_by_value_off" / "rv32i_cli.ohls.mlir"
    array_value_path = tmp_path / "output" / "coredsl" / "array_by_value_on" / "rv32i_cli.ohls.mlir"
    array_value_project_path = tmp_path / "output" / "coredsl" / "array_by_value_on" / "rv32i_cli.project.json"
    comparison_path = tmp_path / "output" / "coredsl" / "rv32i_cli.array_value_compare.json"
    structural_path = tmp_path / "output" / "coredsl" / "01-structural" / "rv32i_cli.coredsl.mlir"
    executable_path = tmp_path / "output" / "coredsl" / "02-executable" / "rv32i_cli.coredsl.exec.mlir"
    iss_structured_path = tmp_path / "output" / "coredsl" / "03-iss-structured" / "rv32i_cli.iss.structured.mlir"
    spechls_path = tmp_path / "output" / "coredsl" / "04-spechls" / "rv32i_cli.spechls.mlir"
    optimized_spechls_path = tmp_path / "output" / "coredsl" / "04-spechls-opt" / "rv32i_cli.optimized.spechls.mlir"
    prelegalized_path = tmp_path / "output" / "coredsl" / "prelegalized" / "rv32i_cli.ohls.mlir"
    simulator_c_path = tmp_path / "output" / "coredsl" / "simulator" / "rv32i_cli.rv32i_iss.c"
    simulator_elf_runner_path = tmp_path / "output" / "coredsl" / "simulator" / "rv32i_cli.rv32i_elf_runner.c"
    simulator_llvm_path = tmp_path / "output" / "coredsl" / "simulator" / "rv32i_cli.rv32i_iss.ll"
    switch_loop_path = tmp_path / "output" / "coredsl" / "simulator" / "rv32i_cli.rv32i_iss.mlir"
    assert ohls_path.exists()
    assert project_path.exists()
    assert baseline_path.exists()
    assert array_value_path.exists()
    assert array_value_project_path.exists()
    assert comparison_path.exists()
    assert structural_path.exists()
    assert executable_path.exists()
    assert iss_structured_path.exists()
    assert spechls_path.exists()
    assert optimized_spechls_path.exists()
    assert prelegalized_path.exists()
    assert simulator_c_path.exists()
    assert simulator_elf_runner_path.exists()
    assert simulator_llvm_path.exists()
    assert switch_loop_path.exists()

    ctx = make_context()
    module = Parser(ctx, ohls_path.read_text(encoding="utf-8"), name=str(ohls_path)).parse_module()
    module.verify()
    loops = [op for op in module.walk() if isinstance(op, UntimedLoopOp)]
    assert len(loops) == 1
    assert int(loops[0].pipeline_enable.value.data) == 1
    assert int(loops[0].pipeline_ii.value.data) == 1
    project = json.loads(project_path.read_text(encoding="utf-8"))
    assert project["source"]["frontend"] == "coredsl"
    assert project["source"]["array_as_value"] is False
    assert project["source"]["coredsl_simulator_c_path"] == str(simulator_c_path)
    assert project["source"]["coredsl_simulator_elf_runner_c_path"] == str(simulator_elf_runner_path)
    assert project["source"]["coredsl_simulator_llvm_path"] == str(simulator_llvm_path)
    assert project["source"]["coredsl_switch_loop_mlir_path"] == str(switch_loop_path)
    assert project["source"]["coredsl_prelegalized_ohls_path"] == str(prelegalized_path)
    assert project["source"]["coredsl_spechls_mlir_path"] == str(spechls_path)
    assert project["meta"]["frontend"]["instruction_count"] == 42
    assert project["meta"]["frontend"]["simulator_c_path"] == str(simulator_c_path)
    assert project["meta"]["frontend"]["simulator_elf_runner_c_path"] == str(simulator_elf_runner_path)
    assert project["meta"]["frontend"]["simulator_llvm_path"] == str(simulator_llvm_path)
    assert project["meta"]["frontend"]["switch_loop_mlir_path"] == str(switch_loop_path)
    assert project["meta"]["frontend"]["prelegalized_ohls_path"] == str(prelegalized_path)
    assert project["meta"]["frontend"]["spechls_mlir_path"] == str(spechls_path)
    assert project["meta"]["frontend"]["memory_objects"]
    assert project["artifacts"]["coredsl_simulator_c"]["path"] == str(simulator_c_path)
    assert project["artifacts"]["coredsl_simulator_elf_runner_c"]["path"] == str(simulator_elf_runner_path)
    assert project["artifacts"]["coredsl_simulator_llvm"]["path"] == str(simulator_llvm_path)
    assert project["artifacts"]["coredsl_switch_loop_mlir"]["path"] == str(switch_loop_path)
    assert project["artifacts"]["coredsl_prelegalized_ohls"]["path"] == str(prelegalized_path)
    assert project["artifacts"]["coredsl_spechls_mlir"]["path"] == str(spechls_path)
    assert project["artifacts"]["coredsl_spechls_optimized_mlir"]["path"] == str(optimized_spechls_path)
    assert project["artifacts"]["coredsl_structural_mlir"]["path"] == str(structural_path)
    assert project["artifacts"]["coredsl_executable_mlir"]["path"] == str(executable_path)
    assert project["artifacts"]["coredsl_iss_structured_mlir"]["path"] == str(iss_structured_path)

    array_module = Parser(
        make_context(),
        array_value_path.read_text(encoding="utf-8"),
        name=str(array_value_path),
    ).parse_module()
    array_module.verify()
    assert any(isinstance(op, ArrayReadOp) for op in array_module.walk())
    assert not any(isinstance(op, ScratchpadOp) for op in array_module.walk())
    comparison = json.loads(comparison_path.read_text(encoding="utf-8"))
    assert comparison["baseline"]["loads"] > 0
    assert comparison["array_as_value"]["array_reads"] > 0
    array_project = json.loads(array_value_project_path.read_text(encoding="utf-8"))
    assert array_project["source"]["array_as_value"] is True
    assert array_project["artifacts"]["coredsl_simulator_c"]["path"] == str(simulator_c_path)
    assert array_project["artifacts"]["coredsl_simulator_elf_runner_c"]["path"] == str(simulator_elf_runner_path)
    assert array_project["artifacts"]["coredsl_simulator_llvm"]["path"] == str(simulator_llvm_path)
    assert array_project["artifacts"]["coredsl_switch_loop_mlir"]["path"] == str(switch_loop_path)
    assert array_project["artifacts"]["coredsl_prelegalized_ohls"]["path"] == str(prelegalized_path)
    assert array_project["artifacts"]["coredsl_spechls_mlir"]["path"] == str(spechls_path)
    assert array_project["artifacts"]["coredsl_spechls_optimized_mlir"]["path"] == str(optimized_spechls_path)

    spechls_module = Parser(
        _spechls_context(),
        spechls_path.read_text(encoding="utf-8"),
        name=str(spechls_path),
    ).parse_module()
    spechls_module.verify()
    spechls_ops = list(spechls_module.walk())
    kernels = [op for op in spechls_ops if isinstance(op, SpecHLSKernelOp)]
    assert len(kernels) == 1
    assert kernels[0].sym_name.data == "rv32i_run"
    assert any(isinstance(ty, SpecHLSArrayType) for ty in kernels[0].function_type.inputs.data)
    assert any(isinstance(ty, SpecHLSArrayType) for ty in kernels[0].function_type.outputs.data)
    assert any(isinstance(op, SpecHLSMuOp) for op in spechls_ops)
    assert any(isinstance(op, SpecHLSLoadOp) for op in spechls_ops)
    assert any(isinstance(op, SpecHLSAlphaOp) for op in spechls_ops)
    assert any(isinstance(op, SpecHLSGammaOp) for op in spechls_ops)
    assert any(isinstance(op, SpecHLSExitOp) for op in spechls_ops)
    assert not any(isinstance(op, scf.WhileOp) for op in spechls_ops)
    assert not any(isinstance(op, (CoreDSLStateReadOp, CoreDSLStateUpdateOp, SelectNOp, EncoderOp, PcAdvanceOp, ExtractMatchAnyOp)) for op in spechls_ops)
    assert not any(str(op.name).startswith("coredsl.") for op in spechls_ops)
    assert not any(str(op.name).startswith("vector.") for op in spechls_ops)

    optimized_spechls = optimized_spechls_path.read_text(encoding="utf-8")
    assert optimized_spechls
    assert "vector." not in optimized_spechls

    simulator_c = simulator_c_path.read_text(encoding="utf-8")
    assert "for (uint32_t step = 0; step < max_steps; ++step)" in simulator_c
    assert "switch (instr &" in simulator_c
    assert "return rv32i_run(state, 1);" in simulator_c
    assert "if (rv32i_step(state))" not in simulator_c
    simulator_elf_runner = simulator_elf_runner_path.read_text(encoding="utf-8")
    assert "ELF32" in simulator_elf_runner
    assert "PT_LOAD" in simulator_elf_runner
    assert "rv32i_run(&state" in simulator_elf_runner
    simulator_llvm = simulator_llvm_path.read_text(encoding="utf-8")
    assert "%rv32i_state = type" in simulator_llvm
    assert "define i32 @rv32i_run" in simulator_llvm
    assert "define i32 @rv32i_step" in simulator_llvm

    prelegalized_module = Parser(
        _prelegalized_context(),
        prelegalized_path.read_text(encoding="utf-8"),
        name=str(prelegalized_path),
    ).parse_module()
    prelegalized_module.verify()
    prelegalized_ops = list(prelegalized_module.walk())
    assert any(isinstance(op, ExtractMatchAnyOp) for op in prelegalized_ops)

    switch_loop_module = Parser(
        _switch_loop_context(),
        iss_structured_path.read_text(encoding="utf-8"),
        name=str(iss_structured_path),
    ).parse_module()
    switch_loop_module.verify()
    switch_loop_ops = list(switch_loop_module.walk())
    assert any(isinstance(op, scf.WhileOp) for op in switch_loop_ops)
    assert not any(isinstance(op, ExecutableDispatchOp) for op in switch_loop_ops)
    assert not any(isinstance(op, func.CallOp) and op.callee.string_value() == "rv32i_fetch" for op in switch_loop_ops)
    assert not any(isinstance(op, func.CallOp) and op.callee.string_value() in {"raise", "leave", "wait"} for op in switch_loop_ops)
    assert not any(isinstance(op, func.FuncOp) and op.sym_name.data in {"raise", "leave", "wait"} for op in switch_loop_ops)
    assert any(isinstance(op, ExtractMatchAnyOp) for op in switch_loop_ops)
    assert not any(isinstance(op, PcAdvanceOp) for op in switch_loop_ops)
    assert not _has_pc_value_equality_advance_test(switch_loop_module)
    assert _has_vector_mode_state_read(switch_loop_module, 4)
    assert _has_vector_mode_state_update(switch_loop_module, 4)
    assert any(isinstance(op, hw.HWModuleOp) for op in switch_loop_ops)
    assert any(isinstance(op, hw.InstanceOp) for op in switch_loop_ops)
    assert not _decode_hw_modules_contain_state_reads(switch_loop_module)
    assert not _decode_hw_instances_use_state_read_inputs(switch_loop_module)
    assert _decode_hw_instances_use_instruction_word_inputs(switch_loop_module)
    assert not _decode_hw_instances_use_dynamic_predicate_inputs(switch_loop_module)
    assert _decode_hw_instances_use_only_instruction_word_inputs(switch_loop_module)
    assert _decode_hw_has_multi_output_module(switch_loop_module)
    assert any(isinstance(op, arith.AddiOp) for op in switch_loop_ops)
    assert not any(isinstance(op, (OldCoreDSLArrayReadOp, OldCoreDSLArrayUpdateOp, OldCoreDSLArraySyncOp)) for op in switch_loop_ops)
    assert _all_index_switch_keys_use_extracts(switch_loop_module)
    assert not _rv32i_run_has_decode_index_case_cmp(switch_loop_module)
    assert not _rv32i_run_has_synthetic_switch_case_match_labels(switch_loop_module)
    assert _all_rv32i_run_array_reads_are_hoisted(switch_loop_module)
    assert _rv32i_run_has_no_duplicate_array_reads(switch_loop_module)
    assert _rv32i_run_guarded_array_updates_are_hoisted(switch_loop_module)
    assert _rv32i_run_has_no_yield_only_ifs(switch_loop_module)
    assert _rv32i_run_has_no_yield_only_switch_cases(switch_loop_module)
    assert not _rv32i_run_has_boolean_arith_logic(switch_loop_module)
    assert not _has_fetch_instruction_andi(switch_loop_module)
    assert not _has_remui_by_constant(switch_loop_module, 32)
    assert not _has_remui_by_constant(switch_loop_module, 4)
    assert not _has_i5_extui_feeding_index_cast(switch_loop_module)
    assert not _has_i4_shift_or_concat_pattern(switch_loop_module)
    assert not any(isinstance(op, memref.AllocaOp) for op in switch_loop_ops)
    assert _has_op_before_structured_control(switch_loop_module, CoreDSLStateReadOp)


def test_ohls_cli_coredsl_schedule_uses_coredsl_frontend(
    tmp_path: Path,
    monkeypatch,
) -> None:
    """Check schedule wiring without invoking the expensive scheduler.

    Role:
    Prove the user-facing `ohls-cli schedule` target reaches `coredsl2ohls` and
    records a scheduler-ready project JSON instead of calling the C/LLVM frontend.

    Goal:
    Keep the integration test focused and fast while still covering the active
    target dispatch path used by users.
    """

    from coredsl import cli as coredsl_driver

    manifest = _rv32i_manifest(tmp_path, project_name="rv32i_sched")
    scheduler_calls: list[list[str]] = []

    def fake_schedule_main(argv: list[str] | None = None) -> int:
        assert argv is not None
        scheduler_calls.append(list(argv))
        project_path = Path(argv[argv.index("--project") + 1])
        project = json.loads(project_path.read_text(encoding="utf-8"))
        assert project["source"]["frontend"] == "coredsl"
        assert project["source"]["array_as_value"] is False
        assert Path(project["source"]["ohls_untimed_path"]).exists()
        schedule_path = Path(argv[argv.index("-o") + 1])
        report_path = Path(argv[argv.index("--report-md") + 1])
        ohls_out = Path(argv[argv.index("--ohls-out") + 1])
        schedule_path.write_text('{"functions": []}\n', encoding="utf-8")
        report_path.write_text("# mocked schedule\n", encoding="utf-8")
        ohls_out.write_text(project["source"]["ohls_untimed_text"], encoding="utf-8")
        return 0

    monkeypatch.setattr(coredsl_driver, "schedule_main", fake_schedule_main)

    rc = coredsl_cli.main(["schedule", "--project", str(manifest)])

    assert rc == 0
    assert len(scheduler_calls) == 1


def _switch_loop_context() -> Context:
    """Return an xDSL context for emitted CoreDSL switch-loop MLIR."""

    ctx = Context()
    ctx.load_dialect(Builtin)
    ctx.load_dialect(CoreDSL)
    ctx.load_dialect(arith.Arith)
    ctx.load_dialect(cf.Cf)
    ctx.load_dialect(comb.Comb)
    ctx.load_dialect(func.Func)
    ctx.load_dialect(hw.HW)
    ctx.load_dialect(memref.MemRef)
    ctx.load_dialect(scf.Scf)
    ctx.load_dialect(vector.Vector)
    return ctx


def _spechls_context() -> Context:
    """Return an xDSL context for generated CoreDSL-to-SpecHLS artifacts.

    Role:
    Load the SpecHLS dialect plus the generic arithmetic/comb/vector dialects that
    remain in the lowered graph.

    Goal:
    Parse and verify the generated `.spechls.mlir` artifact through typed xDSL
    operation classes rather than scanning the printed file.
    """

    ctx = Context()
    ctx.load_dialect(Builtin)
    ctx.load_dialect(SpecHLS)
    ctx.load_dialect(arith.Arith)
    ctx.load_dialect(comb.Comb)
    ctx.load_dialect(vector.Vector)
    return ctx


def _prelegalized_context() -> Context:
    """Return an xDSL context for pre-legalization OHLS artifacts."""

    ctx = make_context()
    ctx.load_dialect(CoreDSL)
    return ctx


def _has_op_before_index_switch(module: Operation, op_type: type[Operation]) -> bool:
    """Return whether one block has an op of `op_type` before an index switch."""

    for block in module.walk_blocks():
        seen = False
        for op in block.ops:
            if isinstance(op, op_type):
                seen = True
            if isinstance(op, scf.IndexSwitchOp) and seen:
                return True
    return False


def _decode_hw_modules_contain_state_reads(module: Operation) -> bool:
    """Return whether outlined decode modules accidentally access CoreDSL state.

    Role:
    Inspect the generated HW module bodies through typed xDSL operations.

    Goal:
    Ensure decode slicing treats architectural state and dynamic predicates as
    instance inputs instead of pulling `coredsl.state.read` into isolated HW decode
    modules.
    """

    for op in module.walk():
        if isinstance(op, hw.HWModuleOp) and any(isinstance(nested, CoreDSLStateReadOp) for nested in op.walk()):
            return True
    return False


def _decode_hw_instances_use_state_read_inputs(module: Operation) -> bool:
    """Return whether decode instances take architectural reads directly.

    Role:
    Inspect the call-site side of the outlined decode modules.

    Goal:
    Keep the source boundary at instruction fields plus already-computed dynamic
    predicates; raw `coredsl.state.read` values must not become decode-HW ports.
    """

    for op in module.walk():
        if isinstance(op, hw.InstanceOp) and any(isinstance(value.owner, CoreDSLStateReadOp) for value in op.inputs):
            return True
    return False


def _decode_hw_instances_use_instruction_word_inputs(module: Operation) -> bool:
    """Return whether decode instances take the packed fetched instruction word.

    Role:
    Check that decode HW slicing starts from the `%instr`-like `comb.concat` value
    assembled from fetch bytes rather than from already-extracted field values.

    Goal:
    Keep field extraction logic inside the outlined decode HW modules.
    """

    for op in module.walk():
        if not isinstance(op, hw.InstanceOp):
            continue
        for value in op.inputs:
            owner = value.owner
            if isinstance(owner, comb.ConcatOp) and isinstance(value.type, IntegerType) and int(value.type.width.data) == 32:
                return True
    return False


def _decode_hw_instances_use_only_instruction_word_inputs(module: Operation) -> bool:
    """Return whether every decode HW instance input is the fetched instruction.

    Role:
    Inspect call-site operands for all outlined decode/control modules after the
    grouped slicing pass has run.

    Goal:
    Enforce the hardware-control boundary contract: outlined decode modules may
    depend only on the current packed instruction word, never on architectural data
    predicates or state values.
    """

    saw_instance = False
    for op in module.walk():
        if not isinstance(op, hw.InstanceOp):
            continue
        saw_instance = True
        if not op.inputs:
            return False
        for value in op.inputs:
            owner = value.owner
            if not (isinstance(owner, comb.ConcatOp) and isinstance(value.type, IntegerType) and int(value.type.width.data) == 32):
                return False
    return saw_instance


def _decode_hw_has_multi_output_module(module: Operation) -> bool:
    """Return whether decode/control sinks were grouped into one HW module.

    Role:
    Inspect generated `hw.module` signatures through typed HW module ports.

    Goal:
    Ensure the slicer outlines compatible same-block control sinks together instead
    of emitting one hardware module per sink.
    """

    for op in module.walk():
        if not isinstance(op, hw.HWModuleOp):
            continue
        outputs = [port for port in op.module_type.ports.data if port.dir.data == hw.Direction.OUTPUT]
        if len(outputs) > 1:
            return True
    return False


def _decode_hw_instances_use_dynamic_predicate_inputs(module: Operation) -> bool:
    """Return whether some decode instance receives a data-dependent predicate.

    Role:
    Confirm that guards depending on architectural data are cut at typed predicate
    values instead of dragging dataflow arithmetic into the decode module.

    Goal:
    Exercise the extra non-field predicate input path in the RV32I structured ISS.
    """

    for op in module.walk():
        if isinstance(op, hw.InstanceOp) and any(isinstance(value.owner, arith.CmpiOp) for value in op.inputs):
            return True
    return False


def _has_vector_mode_state_read(module: Operation, lanes: int) -> bool:
    """Return whether a CoreDSL state read uses contiguous vector mode."""

    for op in module.walk():
        if isinstance(op, CoreDSLStateReadOp) and op.lanes is not None and int(op.lanes.data) == lanes:
            return True
    return False


def _has_vector_mode_state_update(module: Operation, lanes: int) -> bool:
    """Return whether a CoreDSL state update uses contiguous vector mode."""

    for op in module.walk():
        if isinstance(op, CoreDSLStateUpdateOp) and op.lanes is not None and int(op.lanes.data) == lanes:
            return True
    return False


def _has_pc_value_equality_advance_test(module: Operation) -> bool:
    """Return whether implicit PC advance still compares PC values.

    Role:
    Detect the old incorrect lowering pattern `behavior_pc == original_pc` used to
    infer whether PC was assigned.

    Goal:
    Ensure fall-through selection is driven by the explicit PC-write predicate, so
    branch targets equal to the original PC are not mistaken for no-assignment.
    """

    for op in module.walk():
        if not isinstance(op, arith.CmpiOp) or int(op.predicate.value.data) != 0:
            continue
        if getattr(op.lhs, "name_hint", None) == "PC" and getattr(op.rhs, "name_hint", None) == "PC":
            return True
    return False


def _has_op_before_structured_control(module: Operation, op_type: type[Operation]) -> bool:
    """Return whether one block has an op before an SCF if/switch."""

    for block in module.walk_blocks():
        seen = False
        for op in block.ops:
            if isinstance(op, op_type):
                seen = True
            if isinstance(op, (scf.IfOp, scf.IndexSwitchOp)) and seen:
                return True
    return False


def _all_rv32i_run_array_reads_are_hoisted(module: Operation) -> bool:
    """Return whether `rv32i_run` array reads are outside SCF regions.

    Role:
    Check the structured ISS execution function after the local hoist pass has
    moved side-effect-free array reads above decode control.

    Goal:
    Guard against regressions in block-argument dominance handling that would keep
    `coredsl.state.read` trapped inside `scf.if` or `scf.index_switch` regions.
    """

    run = None
    for op in module.walk():
        if isinstance(op, func.FuncOp) and op.sym_name.data == "rv32i_run":
            run = op
            break
    if run is None:
        return False
    saw_read = False
    for op in run.walk():
        if not isinstance(op, CoreDSLStateReadOp):
            continue
        saw_read = True
        owner = op.parent.parent_op() if op.parent is not None else None
        if isinstance(owner, (scf.IfOp, scf.IndexSwitchOp)):
            return False
    return saw_read


def _has_indexed_state_update_before_structured_control(module: Operation) -> bool:
    """Return whether indexed state updates are visible before SCF control.

    Role:
    Validate that value-semantic CoreDSL state updates are represented by the
    generic indexed update operation and hoisted when their operands dominate.

    Goal:
    Keep the structured ISS cleanup assertion compatible with the replacement of
    old CoreDSL `array.sync` operations by generic `coredsl.state.update` values.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for block in run.walk_blocks():
        seen_update = False
        for op in block.ops:
            if isinstance(op, CoreDSLStateUpdateOp) and op.index is not None:
                seen_update = True
            if isinstance(op, (scf.IfOp, scf.IndexSwitchOp)) and seen_update:
                return True
    return False


def _rv32i_run_has_no_duplicate_array_reads(module: Operation) -> bool:
    """Return whether one block never repeats the same CoreDSL array read.

    Role:
    Check that the structured ISS cleanup pass eliminates repeated value-semantic
    reads like `X[rs1]` and `X[rs2]` after branch-local reads are hoisted.

    Goal:
    Keep the generated RV32I ISS readable and avoid redundant decode/data work
    without relying on textual MLIR matching.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for block in run.walk_blocks():
        seen: set[tuple[object, object, object, object, object]] = set()
        for op in block.ops:
            if not isinstance(op, CoreDSLStateReadOp):
                continue
            key = (op.state, op.index, op.guard, op.passthru, op.value.type)
            if key in seen:
                return False
            seen.add(key)
    return True


def _rv32i_run_guarded_array_updates_are_hoisted(module: Operation) -> bool:
    """Return whether guarded `rv32i_run` array updates are outside SCF regions.

    Role:
    Check the guarded-update if-conversion path structurally after the CoreDSL ISS
    artifact is parsed back into typed xDSL operations.

    Goal:
    Ensure branch-local, value-semantic array updates become predicated updates in
    the parent block when their array/index/value operands dominate the branch,
    while still allowing updates that depend on non-hoistable `memref.load` values
    to remain nested and unguarded.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    saw_guarded_update = False
    for op in run.walk():
        if not isinstance(op, CoreDSLStateUpdateOp):
            continue
        if op.guard is None:
            continue
        saw_guarded_update = True
        owner = op.parent.parent_op() if op.parent is not None else None
        if isinstance(owner, (scf.IfOp, scf.IndexSwitchOp)):
            return False
    return saw_guarded_update


def _rv32i_run_has_no_yield_only_ifs(module: Operation) -> bool:
    """Return whether `rv32i_run` contains no yield-only `scf.if` shells.

    Role:
    Ensure guarded-update cleanup removes conditionals whose bodies only forward
    values after the actual state update has been if-converted into a predicate.

    Goal:
    Preserve a compact structured ISS where remaining `scf.if` operations contain
    real side effects or non-trivial nested control, not just pass-through yields.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for op in run.walk():
        if isinstance(op, scf.IfOp) and _yield_only_operands(op.true_region) is not None:
            if not op.false_region.blocks or _yield_only_operands(op.false_region) is not None:
                return False
    return True


def _rv32i_run_has_no_yield_only_switch_cases(module: Operation) -> bool:
    """Return whether switch cases contain real work or nested control.

    Role:
    Check that yield-only `scf.index_switch` cases have been folded out into
    explicit guard/select values outside the switch.

    Goal:
    Keep decode switches focused on cases that still need structured regions;
    default regions may remain yield-only because SCF requires a default region.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for op in run.walk():
        if not isinstance(op, scf.IndexSwitchOp):
            continue
        if any(_yield_only_operands(region) is not None for region in op.case_regions):
            return False
    return True


def _rv32i_run_has_boolean_arith_logic(module: Operation) -> bool:
    """Return whether boolean logic is still represented with arith ops."""

    run = _rv32i_run(module)
    if run is None:
        return False
    for op in run.walk():
        if isinstance(op, (arith.AndIOp, arith.OrIOp, arith.XOrIOp)) and isinstance(op.result.type, IntegerType) and int(op.result.type.width.data) == 1:
            return True
    return False


def _yield_only_operands(region) -> tuple[object, ...] | None:
    """Return yielded operands if a test region contains only `scf.yield`."""

    if len(region.blocks) != 1:
        return None
    ops = list(region.block.ops)
    if len(ops) != 1 or not isinstance(ops[0], scf.YieldOp):
        return None
    return tuple(ops[0].operands)


def _rv32i_run(module: Operation) -> func.FuncOp | None:
    """Return the structured RV32I run function from one parsed artifact.

    Role:
    Centralize lookup of the generated `rv32i_run` function for structural tests
    that inspect only the simulator loop body rather than executable instruction
    definitions left in the module.

    Goal:
    Keep hoist-related assertions focused on the lowered ISS function where array
    reads, syncs, and guarded updates are expected to move across SCF control.
    """

    for op in module.walk():
        if isinstance(op, func.FuncOp) and op.sym_name.data == "rv32i_run":
            return op
    return None


def _all_index_switch_keys_use_extracts(module: Operation) -> bool:
    """Return whether every structured ISS index switch is keyed by bit extracts.

    Role:
    Check the printed switch-loop artifact through typed xDSL operations instead
    of searching for textual mask/index-cast patterns.

    Goal:
    Guard the readable decode-selector contract: contiguous switch keys should be
    represented as `comb.extract`, and split keys should be represented as
    `comb.concat` of extracts, before `arith.index_cast`.
    """

    switches = [op for op in module.walk() if isinstance(op, scf.IndexSwitchOp)]
    if not switches:
        return True
    for switch in switches:
        cast = switch.arg.owner
        if not isinstance(cast, arith.IndexCastOp):
            return False
        key_owner = cast.input.owner
        if isinstance(key_owner, comb.ExtractOp):
            continue
        if isinstance(key_owner, comb.ConcatOp) and all(isinstance(arg.owner, comb.ExtractOp) for arg in key_owner.inputs):
            continue
            return False
    return True


def _rv32i_run_has_decode_index_case_cmp(module: Operation) -> bool:
    """Return whether folded decode guards compare index-cast switch keys.

    Role:
    Detect the older switch-folding shape where case membership was rebuilt as
    `arith.cmpi` over an `arith.index_cast` decode key.

    Goal:
    Keep folded decode/control guards, including PC update guards, represented by
    `coredsl.extract_match_any` so later boolean control stays tied to typed decode
    membership rather than generic index comparisons.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for op in run.walk():
        if not isinstance(op, arith.CmpiOp):
            continue
        if isinstance(op.lhs.owner, arith.IndexCastOp) or isinstance(op.rhs.owner, arith.IndexCastOp):
            return True
    return False


def _rv32i_run_has_synthetic_switch_case_match_labels(module: Operation) -> bool:
    """Return whether folded decode predicates still use synthetic case labels.

    Role:
    Inspect `coredsl.extract_match_any` metadata in the structured run function.

    Goal:
    Ensure switch-folded decode membership predicates retain real instruction labels
    from the generated decode switch instead of falling back to `switch_case_*`
    placeholders.
    """

    run = _rv32i_run(module)
    if run is None:
        return False
    for op in run.walk():
        if not isinstance(op, ExtractMatchAnyOp):
            continue
        for case in op.cases.data:
            for mnemonic in case.mnemonics.data:
                if mnemonic.data.startswith("switch_case_"):
                    return True
    return False


def _has_remui_by_constant(module: Operation, value: int) -> bool:
    """Return whether the module still contains `remui` by one constant.

    Role:
    Detect redundant CoreDSL register-index modulo patterns structurally after
    typed lowering and artifact cleanup.

    Goal:
    Ensure source-level forms such as `rd % RFS` do not survive when the decoded
    field width already proves the modulo is an identity.
    """

    for op in module.walk():
        if not isinstance(op, arith.RemUIOp):
            continue
        rhs_owner = op.rhs.owner
        if not isinstance(rhs_owner, arith.ConstantOp):
            continue
        attr = rhs_owner.value
        if int(attr.value.data) == value:
            return True
    return False


def _has_fetch_instruction_andi(module: Operation) -> bool:
    """Return whether decode still masks the fetched instruction with `andi`.

    Role:
    Inspect exact decode predicates structurally after parsing the structured ISS
    artifact.

    Goal:
    Ensure sparse mask/match decode checks are represented by
    `coredsl.extract_match_any` over extracted or packed bit fields instead of
    direct `arith.andi` on the fetched instruction word.
    """

    fetch_results = set()
    for op in module.walk():
        if isinstance(op, func.CallOp) and op.callee.string_value() == "rv32i_fetch":
            fetch_results.update(op.results)
    for op in module.walk():
        if isinstance(op, arith.AndIOp) and any(operand in fetch_results for operand in op.operands):
            return True
    return False


def _has_i5_extui_feeding_index_cast(module: Operation) -> bool:
    """Return whether an i5 value is widened before index conversion.

    Role:
    Detect the redundant CoreDSL register-index path `i5 -> i32 -> index` through
    typed operation inspection.

    Goal:
    Ensure `% RFS` identity folding preserves the original narrow decoded field so
    array indexing can cast directly from the field width to MLIR `index`.
    """

    for op in module.walk():
        if not isinstance(op, arith.IndexCastOp):
            continue
        owner = op.input.owner
        if not isinstance(owner, arith.ExtUIOp):
            continue
        if isinstance(owner.input.type, IntegerType) and int(owner.input.type.width.data) == 5:
            return True
    return False


def _has_i4_shift_or_concat_pattern(module: Operation) -> bool:
    """Return whether bit-field concat still lowers as `i4` shift/or.

    Role:
    Catch regressions of CoreDSL expressions such as `pred << 4 | succ` back to
    arithmetic shift/or sequences.

    Goal:
    Keep packed bit-field construction visible as `comb.concat` in structured ISS
    artifacts.
    """

    for op in module.walk():
        if isinstance(op, (arith.ShLIOp, arith.OrIOp)) and isinstance(op.result.type, IntegerType) and int(op.result.type.width.data) == 4:
            return True
    return False
