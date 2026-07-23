"""Standalone CoreDSL command-line entrypoint.

Role:
Provide a dedicated CoreDSL frontend path that parses the CoreDSL fixture,
lowers it to untimed OHLS, and optionally schedules it using the regular OHLS
scheduler CLI as a downstream consumer.

Goal:
Keep CoreDSL handling out of the regular `ohls-cli` flow while preserving the
same typed CoreDSL-to-OHLS lowering behavior and project artifacts.
"""

from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
from io import StringIO
from pathlib import Path
from typing import Any

from coredsl.dialect import (
    CoreDSLDecodeHWSlicingPass,
    CoreDSLFactorSelectNPass,
    CoreDSLFlattenCombLogicPass,
    CoreDSLLowerExtractMatchAnyPass,
    CoreDSLLowerPcAdvancePass,
    build_iss_model,
    generate_rv32i_c_elf_runner,
    generate_rv32i_c_iss,
    generate_rv32i_llvm_iss,
    generate_llvm_riscv_tablegen,
    lower_iss_model_to_llvm_riscv_asm_module,
    lower_coredsl_module_to_spechls,
    lower_iss_model_to_ohls_cpu_task,
    lower_source_to_executable_coredsl_module,
    lower_source_to_module,
    lower_source_to_switch_loop_coredsl_module,
    retarget_llvm_riscv_toolchain,
)
from coredsl.lowering.ohls import _build_iss_model_to_ohls_cpu_task, _finalize_ohls_cpu_task
from coredsl.project.manifest import (
    ManifestError,
    coredsl_memory_depth,
    coredsl_program_words,
    load_manifest,
    resolve_coredsl_file,
)
from coredsl.parser import parse_file_with_imports
from scheduling.ir.ohls_dialect import (
    ArrayReadOp,
    ArraySyncOp,
    ArrayUpdateOp,
    IterYieldOp,
    LoadOp,
    ScratchpadOp,
    StoreOp,
    UntimedLoopOp,
)
from scheduling.ir.ohls_tool import make_context
from scheduling.ohls.cli import main as schedule_main
from xdsl.dialects.builtin import ModuleOp
from xdsl.printer import Printer
from xdsl.transforms.canonicalize import CanonicalizePass
from xdsl.transforms.common_subexpression_elimination import CommonSubexpressionElimination


def _project_paths(project_dir: Path, project_name: str) -> dict[str, Path]:
    """Return the CoreDSL project artifact layout for one project directory.

    Role:
    Keep every standalone CoreDSL artifact in one predictable output tree while
    preserving the legacy `output/ohls/<project>.ohls.mlir` scheduler input path.

    Goal:
    Make the array-by-value experiment inspectable by writing both raw variants
    under `output/coredsl/` without changing existing downstream scheduler paths.
    """

    output_dir = (project_dir / "output").resolve()
    ohls_dir = output_dir / "ohls"
    scheduling_dir = output_dir / "scheduling"
    coredsl_dir = output_dir / "coredsl"
    structural_dir = coredsl_dir / "01-structural"
    executable_dir = coredsl_dir / "02-executable"
    iss_structured_dir = coredsl_dir / "03-iss-structured"
    prelegalized_dir = coredsl_dir / "prelegalized"
    spechls_dir = coredsl_dir / "04-spechls"
    spechls_opt_dir = coredsl_dir / "04-spechls-opt"
    llvm_riscv_dir = coredsl_dir / "05-llvm-riscv"
    array_value_off_dir = coredsl_dir / "array_by_value_off"
    array_value_on_dir = coredsl_dir / "array_by_value_on"
    simulator_dir = coredsl_dir / "simulator"
    return {
        "output_dir": output_dir,
        "ohls_dir": ohls_dir,
        "scheduling_dir": scheduling_dir,
        "coredsl_dir": coredsl_dir,
        "structural_dir": structural_dir,
        "executable_dir": executable_dir,
        "iss_structured_dir": iss_structured_dir,
        "prelegalized_dir": prelegalized_dir,
        "spechls_dir": spechls_dir,
        "spechls_opt_dir": spechls_opt_dir,
        "llvm_riscv_dir": llvm_riscv_dir,
        "array_value_off_dir": array_value_off_dir,
        "array_value_on_dir": array_value_on_dir,
        "simulator_dir": simulator_dir,
        "ohls_untimed": ohls_dir / f"{project_name}.ohls.mlir",
        "project_json": ohls_dir / f"{project_name}.project.json",
        "schedule_json": scheduling_dir / f"{project_name}.schedule.json",
        "schedule_report": scheduling_dir / f"{project_name}.schedule.report.txt",
        "schedule_log": scheduling_dir / f"{project_name}.schedule.log.json",
        "coredsl_baseline_ohls": array_value_off_dir / f"{project_name}.ohls.mlir",
        "coredsl_array_value_ohls": array_value_on_dir / f"{project_name}.ohls.mlir",
        "coredsl_array_value_project_json": array_value_on_dir / f"{project_name}.project.json",
        "coredsl_structural_mlir": structural_dir / f"{project_name}.coredsl.mlir",
        "coredsl_executable_mlir": executable_dir / f"{project_name}.coredsl.exec.mlir",
        "coredsl_iss_structured_mlir": iss_structured_dir / f"{project_name}.iss.structured.mlir",
        "coredsl_prelegalized_ohls": prelegalized_dir / f"{project_name}.ohls.mlir",
        "coredsl_spechls_mlir": spechls_dir / f"{project_name}.spechls.mlir",
        "coredsl_spechls_optimized_mlir": spechls_opt_dir / f"{project_name}.optimized.spechls.mlir",
        "coredsl_llvm_riscv_asm_mlir": llvm_riscv_dir / f"{project_name}.llvm-riscv-asm.mlir",
        "coredsl_llvm_riscv_tablegen": llvm_riscv_dir / f"{project_name}.td",
        "coredsl_comparison_json": coredsl_dir / f"{project_name}.array_value_compare.json",
        "coredsl_simulator_c": simulator_dir / f"{project_name}.rv32i_iss.c",
        "coredsl_simulator_elf_runner_c": simulator_dir / f"{project_name}.rv32i_elf_runner.c",
        "coredsl_simulator_llvm": simulator_dir / f"{project_name}.rv32i_iss.ll",
        "coredsl_switch_loop_mlir": simulator_dir / f"{project_name}.rv32i_iss.mlir",
    }


def _run_spechls_opt(input_path: Path, output_path: Path) -> None:
    """Optimize one generated SpecHLS artifact and retain its output in the project tree."""

    configured = os.environ.get("SPECHLS_OPT")
    candidates = [Path(configured)] if configured else []
    candidates.extend(Path(path) for path in (shutil.which("spechls-opt"), str(Path.home() / ".local" / "bin" / "spechls-opt")) if path)
    executable = next((path for path in candidates if path.is_file()), None)
    if executable is None:
        raise ManifestError("spechls-opt is required to emit the optimized SpecHLS artifact; set SPECHLS_OPT or add it to PATH")
    run = subprocess.run(
        [
            str(executable),
            str(input_path),
            "--canonicalize",
            "--cse",
            # Canonicalization and CSE expose equal gamma arms; simplify-gammas
            # then removes them and remaps selectors through generated LUTs.
            "--simplify-gammas",
            "--canonicalize",
            "--cse",
            "--verify-each",
            "-o",
            str(output_path),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    if run.returncode:
        raise ManifestError(f"spechls-opt failed:\n{run.stdout}{run.stderr}")


def _render_module(module: ModuleOp) -> str:
    """Render a verified xDSL module to MLIR text at the file-output boundary.

    Role:
    Provide the only CoreDSL CLI text serialization point after typed lowering and
    module verification have completed.

    Goal:
    Keep all lowering and comparison logic on xDSL operation objects while still
    producing the `.mlir` artifacts consumed by existing OpenHLS tools.
    """

    module.verify()
    stream = StringIO()
    Printer(stream=stream).print_op(module)
    stream.write("\n")
    return stream.getvalue()


def _optimize_module(module: ModuleOp) -> None:
    """Run typed xDSL cleanup passes on generated CoreDSL OHLS.

    Role:
    Apply the same canonicalization/CSE cleanup style used by the regular OHLS
    frontend path to the standalone CoreDSL artifacts before they are written or
    summarized.

    Goal:
    Factor repeated decode-field arithmetic, constants, and simple pure integer
    expressions structurally in xDSL IR instead of relying on downstream tools or
    textual postprocessing.  This deliberately stays generic: array-read merging
    remains the responsibility of the dedicated `MergeArrayLoadsPass` because it
    has guarded-read semantics beyond normal pure-op CSE.
    """

    ctx = make_context()
    module.verify()
    CanonicalizePass().apply(ctx, module)
    CommonSubexpressionElimination().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    module.verify()


def _canonicalize_structured_coredsl_module(module: ModuleOp) -> None:
    """Run canonicalization/CSE before saving structured CoreDSL ISS MLIR.

    Role:
    Apply generic xDSL cleanup at the artifact boundary for the simulator-oriented
    CoreDSL/SCF module, mirroring the OHLS artifact cleanup sequence.

    Goal:
    Clean up trivially redundant pure operations and common constants without
    changing the earlier typed lowering pipeline or legalizing away CoreDSL decode
    operations.
    """

    ctx = make_context()
    module.verify()
    CoreDSLLowerPcAdvancePass().apply(ctx, module)
    CoreDSLFactorSelectNPass().apply(ctx, module)
    CoreDSLDecodeHWSlicingPass().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    CommonSubexpressionElimination().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    CommonSubexpressionElimination().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    module.verify()


def _canonicalize_spechls_source_module(module: ModuleOp) -> None:
    """Prepare structured CoreDSL ISS MLIR for SpecHLS lowering.

    Role:
    Run the same typed CoreDSL simplification passes needed by the structured ISS
    artifact, but deliberately stop before decode-HW slicing so the SpecHLS bridge
    sees a single data/control graph instead of separate `hw.module` islands.

    Goal:
    Lower PC advance, factor state updates, simplify boolean logic, and remove
    CoreDSL fused decode predicates before converting the `rv32i_run` loop into a
    `spechls.kernel`, all without parsing printed MLIR.
    """

    ctx = make_context()
    module.verify()
    CoreDSLLowerPcAdvancePass().apply(ctx, module)
    CoreDSLFactorSelectNPass().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    CommonSubexpressionElimination().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CoreDSLLowerExtractMatchAnyPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    CommonSubexpressionElimination().apply(ctx, module)
    CoreDSLFlattenCombLogicPass().apply(ctx, module)
    CanonicalizePass().apply(ctx, module)
    module.verify()


def _lower_to_module_text(
    *,
    model: Any,
    program_words: tuple[int, ...],
    top_function: str,
    memory_depth: int,
    array_as_value: bool,
) -> tuple[ModuleOp, str]:
    """Lower one CoreDSL ISS model variant and return typed IR plus text.

    Role:
    Share the strict CoreDSL-to-OHLS lowering call between the baseline and
    array-by-value variants produced by the standalone CLI.

    Goal:
    Ensure both artifacts differ only by the requested state representation and
    not by reparsing, manifest drift, or duplicated setup code.
    """

    task = lower_iss_model_to_ohls_cpu_task(
        model,
        program_words=program_words,
        task_name=top_function,
        state_depth_overrides={"MEM": int(memory_depth)},
        array_as_value=array_as_value,
    )
    module = ModuleOp([task])
    _optimize_module(module)
    return module, _render_module(module)


def _state_memory_objects(model: Any, *, memory_depth: int) -> list[dict[str, int | str]]:
    """Return frontend memory metadata for CoreDSL architectural state.

    Role:
    Describe each finite CoreDSL state object in the same structured project JSON
    shape used by array-value-to-memory lowering in the regular C frontend flow.

    Goal:
    Let later typed passes recover latency and port counts from JSON metadata
    instead of inventing defaults or inspecting printed MLIR text.
    """

    objects: list[dict[str, int | str]] = []
    seen: set[str] = set()
    for state in model.state:
        depth = int(memory_depth) if state.name == "MEM" else int(state.depth)
        seen.add(state.name)
        objects.append(
            {
                "name": state.name,
                "base_id": state.name,
                "depth": depth,
                "latency": 1,
                "read_ports": 1024 if depth == 1 else 2,
                "write_ports": 1,
            }
        )
    if model.pc_name not in seen:
        objects.append(
            {
                "name": model.pc_name,
                "base_id": model.pc_name,
                "depth": 1,
                "latency": 1,
                "read_ports": 1024,
                "write_ports": 1,
            }
        )
    return objects


def _module_size_summary(module: ModuleOp) -> dict[str, Any]:
    """Summarize one OHLS module using typed operation inspection.

    Role:
    Provide a compact structural comparison between the scratchpad baseline and
    array-by-value CoreDSL output.

    Goal:
    Report hyperblock-like loop-body size and key memory/array operation counts
    without parsing MLIR text or depending on printed operation syntax.
    """

    op_histogram: dict[str, int] = {}
    total_ops = 0
    scratchpads = loads = stores = array_reads = array_updates = array_syncs = 0
    loop_body_ops = 0
    loops = 0
    for op in module.walk():
        total_ops += 1
        op_histogram[str(op.name)] = op_histogram.get(str(op.name), 0) + 1
        if isinstance(op, ScratchpadOp):
            scratchpads += 1
        elif isinstance(op, LoadOp):
            loads += 1
        elif isinstance(op, StoreOp):
            stores += 1
        elif isinstance(op, ArrayReadOp):
            array_reads += 1
        elif isinstance(op, ArrayUpdateOp):
            array_updates += 1
        elif isinstance(op, ArraySyncOp):
            array_syncs += 1
        elif isinstance(op, UntimedLoopOp):
            loops += 1
            body = op.body.blocks.first
            if body is not None:
                loop_body_ops += sum(1 for inner in body.ops if not isinstance(inner, IterYieldOp))
    return {
        "total_ops": total_ops,
        "untimed_loops": loops,
        "loop_body_ops": loop_body_ops,
        "scratchpads": scratchpads,
        "loads": loads,
        "stores": stores,
        "array_reads": array_reads,
        "array_updates": array_updates,
        "array_syncs": array_syncs,
        "op_histogram": dict(sorted(op_histogram.items())),
    }


def _diff_numeric_metrics(lhs: dict[str, Any], rhs: dict[str, Any]) -> dict[str, int]:
    """Return `rhs - lhs` for numeric top-level summary metrics.

    Role:
    Make the comparison JSON immediately useful for quick size checks.

    Goal:
    Avoid asking users to manually subtract baseline and array-value counts when
    judging whether the CoreDSL representation change reduced duplicated memory
    operations.
    """

    out: dict[str, int] = {}
    for key, lhs_value in lhs.items():
        rhs_value = rhs.get(key)
        if isinstance(lhs_value, int) and isinstance(rhs_value, int):
            out[key] = int(rhs_value) - int(lhs_value)
    return out


def _write_comparison_json(
    *,
    path: Path,
    baseline_module: ModuleOp,
    array_value_module: ModuleOp,
    baseline_ohls: Path,
    array_value_ohls: Path,
) -> dict[str, Any]:
    """Write the CoreDSL array-value structural comparison artifact.

    Role:
    Persist typed operation-count summaries next to the generated MLIR variants.

    Goal:
    Give users stable paths and a machine-readable comparison while keeping the
    baseline scheduler artifact unchanged.
    """

    baseline = _module_size_summary(baseline_module)
    array_value = _module_size_summary(array_value_module)
    payload = {
        "version": "openhls-coredsl-array-value-compare-v1",
        "baseline": baseline,
        "array_as_value": array_value,
        "delta_array_as_value_minus_baseline": _diff_numeric_metrics(baseline, array_value),
        "artifacts": {
            "baseline_ohls": str(baseline_ohls),
            "array_value_ohls": str(array_value_ohls),
        },
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, sort_keys=True) + "\n", encoding="utf-8")
    return payload


def _write_project_json(
    *,
    project_json: Path,
    project_name: str,
    top_function: str,
    coredsl_file: Path,
    coredsl_isa: str,
    program_words: tuple[int, ...],
    memory_depth: int,
    instruction_width: int,
    instruction_count: int,
    ohls_untimed: Path,
    ohls_text: str,
    simulator_c: Path | None = None,
    simulator_elf_runner_c: Path | None = None,
    simulator_llvm: Path | None = None,
    llvm_riscv_asm_mlir: Path | None = None,
    llvm_riscv_tablegen: Path | None = None,
    switch_loop_mlir: Path | None = None,
    prelegalized_ohls: Path | None = None,
    spechls_mlir: Path | None = None,
    array_as_value: bool = False,
    memory_objects: list[dict[str, int | str]] | None = None,
    comparison_artifacts: dict[str, str] | None = None,
) -> None:
    """Write the project bundle consumed by the OHLS scheduler.

    Role:
    Serialize the scheduler-facing CoreDSL project JSON while carrying enough
    metadata for array-value experiments and later typed memory lowering passes.

    Goal:
    Preserve the existing baseline scheduler contract and annotate whether a
    bundle points at raw array-value OHLS or the legacy mutable-memory form.
    """

    payload = {
        "version": "vibehls-project-v1",
        "project_name": project_name,
        "top_function": top_function,
        "target": {
            "fpga": "xc7a35tcsg324-1",
            "clock_period_ps": 1000,
            "clock_mhz": 1_000_000.0,
        },
        "source": {
            "frontend": "coredsl",
            "coredsl_path": str(coredsl_file),
            "coredsl_isa": coredsl_isa,
            "coredsl_program_words": [int(word) for word in program_words],
            "coredsl_memory_depth": int(memory_depth),
            "array_as_value": bool(array_as_value),
            "ohls_untimed_path": str(ohls_untimed),
            "ohls_untimed_text": ohls_text,
            "coredsl_simulator_c_path": str(simulator_c) if simulator_c is not None else None,
            "coredsl_simulator_elf_runner_c_path": str(simulator_elf_runner_c) if simulator_elf_runner_c is not None else None,
            "coredsl_simulator_llvm_path": str(simulator_llvm) if simulator_llvm is not None else None,
            "coredsl_llvm_riscv_asm_mlir_path": str(llvm_riscv_asm_mlir) if llvm_riscv_asm_mlir is not None else None,
            "coredsl_llvm_riscv_tablegen_path": str(llvm_riscv_tablegen) if llvm_riscv_tablegen is not None else None,
            "coredsl_switch_loop_mlir_path": str(switch_loop_mlir) if switch_loop_mlir is not None else None,
            "coredsl_prelegalized_ohls_path": str(prelegalized_ohls) if prelegalized_ohls is not None else None,
            "coredsl_spechls_mlir_path": str(spechls_mlir) if spechls_mlir is not None else None,
            "toplevel": top_function,
        },
        "meta": {
            "frontend": {
                "tool": "coredsl",
                "isa": coredsl_isa,
                "instruction_width": int(instruction_width),
                "instruction_count": int(instruction_count),
                "memory_depth": int(memory_depth),
                "array_as_value": bool(array_as_value),
                "simulator_c_path": str(simulator_c) if simulator_c is not None else None,
                "simulator_elf_runner_c_path": str(simulator_elf_runner_c) if simulator_elf_runner_c is not None else None,
                "simulator_llvm_path": str(simulator_llvm) if simulator_llvm is not None else None,
                "llvm_riscv_asm_mlir_path": str(llvm_riscv_asm_mlir) if llvm_riscv_asm_mlir is not None else None,
                "llvm_riscv_tablegen_path": str(llvm_riscv_tablegen) if llvm_riscv_tablegen is not None else None,
                "switch_loop_mlir_path": str(switch_loop_mlir) if switch_loop_mlir is not None else None,
                "prelegalized_ohls_path": str(prelegalized_ohls) if prelegalized_ohls is not None else None,
                "spechls_mlir_path": str(spechls_mlir) if spechls_mlir is not None else None,
                "memory_objects": list(memory_objects or []),
            }
        },
        "artifacts": {
            "ohls": {"path": str(ohls_untimed)},
        },
    }
    if comparison_artifacts:
        payload["artifacts"].update({key: {"path": value} for key, value in comparison_artifacts.items()})
    if simulator_c is not None:
        payload["artifacts"]["coredsl_simulator_c"] = {"path": str(simulator_c)}
    if simulator_elf_runner_c is not None:
        payload["artifacts"]["coredsl_simulator_elf_runner_c"] = {"path": str(simulator_elf_runner_c)}
    if simulator_llvm is not None:
        payload["artifacts"]["coredsl_simulator_llvm"] = {"path": str(simulator_llvm)}
    if llvm_riscv_asm_mlir is not None:
        payload["artifacts"]["coredsl_llvm_riscv_asm_mlir"] = {"path": str(llvm_riscv_asm_mlir)}
    if llvm_riscv_tablegen is not None:
        payload["artifacts"]["coredsl_llvm_riscv_tablegen"] = {"path": str(llvm_riscv_tablegen)}
    if switch_loop_mlir is not None:
        payload["artifacts"]["coredsl_switch_loop_mlir"] = {"path": str(switch_loop_mlir)}
    if prelegalized_ohls is not None:
        payload["artifacts"]["coredsl_prelegalized_ohls"] = {"path": str(prelegalized_ohls)}
    if spechls_mlir is not None:
        payload["artifacts"]["coredsl_spechls_mlir"] = {"path": str(spechls_mlir)}
    project_json.parent.mkdir(parents=True, exist_ok=True)
    project_json.write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


def _lower_coredsl_project(manifest_path: Path) -> tuple[dict[str, Path], str]:
    """Lower one CoreDSL project manifest to baseline and array-value OHLS.

    Role:
    Drive the standalone CoreDSL frontend from a manifest, producing the legacy
    scratchpad scheduler artifact plus side-by-side comparison artifacts.

    Goal:
    Keep regular scheduling stable while exposing the new array-by-value CoreDSL
    lowering output and a typed structural comparison for experiments.
    """

    payload = load_manifest(manifest_path)
    project_dir = manifest_path.parent
    project_name = str(payload["project_name"]).strip()
    top_function = str(payload["top_function"]).strip()
    coredsl_file = resolve_coredsl_file(project_dir, payload)
    assert coredsl_file is not None
    program_words = coredsl_program_words(payload)
    memory_depth = coredsl_memory_depth(payload)
    assert memory_depth is not None

    paths = _project_paths(project_dir, project_name)
    paths["ohls_dir"].mkdir(parents=True, exist_ok=True)
    paths["scheduling_dir"].mkdir(parents=True, exist_ok=True)
    paths["array_value_off_dir"].mkdir(parents=True, exist_ok=True)
    paths["array_value_on_dir"].mkdir(parents=True, exist_ok=True)
    paths["simulator_dir"].mkdir(parents=True, exist_ok=True)
    paths["structural_dir"].mkdir(parents=True, exist_ok=True)
    paths["executable_dir"].mkdir(parents=True, exist_ok=True)
    paths["iss_structured_dir"].mkdir(parents=True, exist_ok=True)
    paths["prelegalized_dir"].mkdir(parents=True, exist_ok=True)
    paths["spechls_dir"].mkdir(parents=True, exist_ok=True)
    paths["spechls_opt_dir"].mkdir(parents=True, exist_ok=True)
    paths["llvm_riscv_dir"].mkdir(parents=True, exist_ok=True)

    coredsl_source = parse_file_with_imports(coredsl_file)
    source = build_iss_model(coredsl_source, isa_name=str(payload["coredsl_isa"]).strip())
    structural_module = lower_source_to_module(coredsl_source)
    executable_module = lower_source_to_executable_coredsl_module(coredsl_source, isa_name=str(payload["coredsl_isa"]).strip())
    paths["coredsl_structural_mlir"].write_text(_render_module(structural_module), encoding="utf-8")
    paths["coredsl_executable_mlir"].write_text(_render_module(executable_module), encoding="utf-8")
    raw_task = _build_iss_model_to_ohls_cpu_task(
        source,
        program_words=program_words,
        task_name=top_function,
        state_depth_overrides={"MEM": int(memory_depth)},
        array_as_value=False,
    )
    prelegalized_module = ModuleOp([raw_task])
    prelegalized_text = _render_module(prelegalized_module)
    paths["coredsl_prelegalized_ohls"].write_text(prelegalized_text, encoding="utf-8")
    _finalize_ohls_cpu_task(raw_task)
    simulator_c = generate_rv32i_c_iss(source)
    paths["coredsl_simulator_c"].write_text(simulator_c, encoding="utf-8")
    simulator_elf_runner_c = generate_rv32i_c_elf_runner()
    paths["coredsl_simulator_elf_runner_c"].write_text(simulator_elf_runner_c, encoding="utf-8")
    simulator_llvm = generate_rv32i_llvm_iss(source)
    paths["coredsl_simulator_llvm"].write_text(simulator_llvm, encoding="utf-8")
    llvm_riscv_asm_mlir: Path | None = None
    llvm_riscv_tablegen: Path | None = None
    if any((instruction.encoding.match & 0x7F) in {0x0B, 0x2B, 0x5B, 0x7B} for instruction in source.instructions):
        llvm_riscv_module = lower_iss_model_to_llvm_riscv_asm_module(source)
        paths["coredsl_llvm_riscv_asm_mlir"].write_text(_render_module(llvm_riscv_module), encoding="utf-8")
        paths["coredsl_llvm_riscv_tablegen"].write_text(generate_llvm_riscv_tablegen(llvm_riscv_module), encoding="utf-8")
        llvm_riscv_asm_mlir = paths["coredsl_llvm_riscv_asm_mlir"]
        llvm_riscv_tablegen = paths["coredsl_llvm_riscv_tablegen"]
    switch_loop_module = lower_source_to_switch_loop_coredsl_module(
        coredsl_source,
        isa_name=str(payload["coredsl_isa"]).strip(),
        state_depth_overrides={"MEM": int(memory_depth)},
    )
    spechls_source_module = switch_loop_module.clone()
    _canonicalize_spechls_source_module(spechls_source_module)
    spechls_module = lower_coredsl_module_to_spechls(spechls_source_module)
    paths["coredsl_spechls_mlir"].write_text(_render_module(spechls_module), encoding="utf-8")
    _run_spechls_opt(paths["coredsl_spechls_mlir"], paths["coredsl_spechls_optimized_mlir"])
    _canonicalize_structured_coredsl_module(switch_loop_module)
    switch_loop_text = _render_module(switch_loop_module)
    paths["coredsl_iss_structured_mlir"].write_text(switch_loop_text, encoding="utf-8")
    paths["coredsl_switch_loop_mlir"].write_text(switch_loop_text, encoding="utf-8")
    baseline_module, baseline_text = _lower_to_module_text(
        model=source,
        program_words=program_words,
        top_function=top_function,
        memory_depth=int(memory_depth),
        array_as_value=False,
    )
    array_value_module, array_value_text = _lower_to_module_text(
        model=source,
        program_words=program_words,
        top_function=top_function,
        memory_depth=int(memory_depth),
        array_as_value=True,
    )
    paths["ohls_untimed"].write_text(baseline_text, encoding="utf-8")
    paths["coredsl_baseline_ohls"].write_text(baseline_text, encoding="utf-8")
    paths["coredsl_array_value_ohls"].write_text(array_value_text, encoding="utf-8")
    _write_comparison_json(
        path=paths["coredsl_comparison_json"],
        baseline_module=baseline_module,
        array_value_module=array_value_module,
        baseline_ohls=paths["coredsl_baseline_ohls"],
        array_value_ohls=paths["coredsl_array_value_ohls"],
    )
    memory_objects = _state_memory_objects(source, memory_depth=int(memory_depth))
    _write_project_json(
        project_json=paths["project_json"],
        project_name=project_name,
        top_function=top_function,
        coredsl_file=coredsl_file,
        coredsl_isa=str(payload["coredsl_isa"]).strip(),
        program_words=program_words,
        memory_depth=int(memory_depth),
        instruction_width=int(source.instruction_width),
        instruction_count=len(source.instructions),
        ohls_untimed=paths["ohls_untimed"],
        ohls_text=baseline_text,
        simulator_c=paths["coredsl_simulator_c"],
        simulator_elf_runner_c=paths["coredsl_simulator_elf_runner_c"],
        simulator_llvm=paths["coredsl_simulator_llvm"],
        llvm_riscv_asm_mlir=llvm_riscv_asm_mlir,
        llvm_riscv_tablegen=llvm_riscv_tablegen,
        switch_loop_mlir=paths["coredsl_switch_loop_mlir"],
        prelegalized_ohls=paths["coredsl_prelegalized_ohls"],
        spechls_mlir=paths["coredsl_spechls_mlir"],
        array_as_value=False,
        memory_objects=memory_objects,
        comparison_artifacts={
            "coredsl_baseline_ohls": str(paths["coredsl_baseline_ohls"]),
            "coredsl_array_value_ohls": str(paths["coredsl_array_value_ohls"]),
            "coredsl_array_value_project_json": str(paths["coredsl_array_value_project_json"]),
            "coredsl_array_value_comparison": str(paths["coredsl_comparison_json"]),
            "coredsl_structural_mlir": str(paths["coredsl_structural_mlir"]),
            "coredsl_executable_mlir": str(paths["coredsl_executable_mlir"]),
            "coredsl_iss_structured_mlir": str(paths["coredsl_iss_structured_mlir"]),
            "coredsl_spechls_optimized_mlir": str(paths["coredsl_spechls_optimized_mlir"]),
            "coredsl_simulator_c": str(paths["coredsl_simulator_c"]),
            "coredsl_simulator_elf_runner_c": str(paths["coredsl_simulator_elf_runner_c"]),
            "coredsl_simulator_llvm": str(paths["coredsl_simulator_llvm"]),
            "coredsl_switch_loop_mlir": str(paths["coredsl_switch_loop_mlir"]),
            "coredsl_prelegalized_ohls": str(paths["coredsl_prelegalized_ohls"]),
            "coredsl_spechls_mlir": str(paths["coredsl_spechls_mlir"]),
        },
    )
    _write_project_json(
        project_json=paths["coredsl_array_value_project_json"],
        project_name=project_name,
        top_function=top_function,
        coredsl_file=coredsl_file,
        coredsl_isa=str(payload["coredsl_isa"]).strip(),
        program_words=program_words,
        memory_depth=int(memory_depth),
        instruction_width=int(source.instruction_width),
        instruction_count=len(source.instructions),
        ohls_untimed=paths["coredsl_array_value_ohls"],
        ohls_text=array_value_text,
        simulator_c=paths["coredsl_simulator_c"],
        simulator_elf_runner_c=paths["coredsl_simulator_elf_runner_c"],
        simulator_llvm=paths["coredsl_simulator_llvm"],
        llvm_riscv_asm_mlir=llvm_riscv_asm_mlir,
        llvm_riscv_tablegen=llvm_riscv_tablegen,
        switch_loop_mlir=paths["coredsl_switch_loop_mlir"],
        prelegalized_ohls=paths["coredsl_prelegalized_ohls"],
        spechls_mlir=paths["coredsl_spechls_mlir"],
        array_as_value=True,
        memory_objects=memory_objects,
        comparison_artifacts={
            "coredsl_baseline_ohls": str(paths["coredsl_baseline_ohls"]),
            "coredsl_array_value_ohls": str(paths["coredsl_array_value_ohls"]),
            "coredsl_array_value_project_json": str(paths["coredsl_array_value_project_json"]),
            "coredsl_array_value_comparison": str(paths["coredsl_comparison_json"]),
            "coredsl_structural_mlir": str(paths["coredsl_structural_mlir"]),
            "coredsl_executable_mlir": str(paths["coredsl_executable_mlir"]),
            "coredsl_iss_structured_mlir": str(paths["coredsl_iss_structured_mlir"]),
            "coredsl_spechls_optimized_mlir": str(paths["coredsl_spechls_optimized_mlir"]),
            "coredsl_simulator_c": str(paths["coredsl_simulator_c"]),
            "coredsl_simulator_elf_runner_c": str(paths["coredsl_simulator_elf_runner_c"]),
            "coredsl_simulator_llvm": str(paths["coredsl_simulator_llvm"]),
            "coredsl_switch_loop_mlir": str(paths["coredsl_switch_loop_mlir"]),
            "coredsl_prelegalized_ohls": str(paths["coredsl_prelegalized_ohls"]),
            "coredsl_spechls_mlir": str(paths["coredsl_spechls_mlir"]),
        },
    )
    return paths, project_name


def main(argv: list[str] | None = None) -> int:
    """Command-line entrypoint for the standalone CoreDSL frontend path."""

    ap = argparse.ArgumentParser(description="Lower CoreDSL projects to OHLS")
    ap.add_argument("target", choices=["coredsl2ohls", "schedule", "retarget-llvm"])
    ap.add_argument("--project", help="input CoreDSL project JSON")
    ap.add_argument("--coredsl-file", help="CoreDSL extension description for retarget-llvm")
    ap.add_argument("--isa", help="instruction-set name for retarget-llvm")
    ap.add_argument("--llvm-source", help="LLVM source directory for retarget-llvm")
    ap.add_argument("--llvm-build", help="configured LLVM build directory; rebuilds llvm-mc and llvm-objdump")
    ap.add_argument("--jobs", type=int, help="parallel jobs for the LLVM rebuild")
    args = ap.parse_args(argv)

    try:
        if args.target == "retarget-llvm":
            if not args.coredsl_file or not args.isa or not args.llvm_source:
                ap.error("retarget-llvm requires --coredsl-file, --isa, and --llvm-source")
            source = parse_file_with_imports(Path(args.coredsl_file))
            module = lower_iss_model_to_llvm_riscv_asm_module(build_iss_model(source, isa_name=args.isa))
            toolchain = retarget_llvm_riscv_toolchain(
                module,
                llvm_source=Path(args.llvm_source),
                llvm_build=Path(args.llvm_build) if args.llvm_build else None,
                jobs=args.jobs,
            )
            print(f"llvm_riscv_tablegen: {toolchain.extension_td}")
            print(f"llvm_riscv_include: {toolchain.instr_info_td}")
            if toolchain.llvm_mc is not None:
                print(f"llvm_mc: {toolchain.llvm_mc}")
                print(f"llvm_objdump: {toolchain.llvm_objdump}")
            return 0
        if not args.project:
            ap.error(f"{args.target} requires --project")
        paths, project_name = _lower_coredsl_project(Path(args.project))
        if args.target == "coredsl2ohls":
            print(paths["project_json"])
            print(f"baseline_ohls: {paths['coredsl_baseline_ohls']}")
            print(f"array_value_ohls: {paths['coredsl_array_value_ohls']}")
            print(f"array_value_project_json: {paths['coredsl_array_value_project_json']}")
            print(f"comparison_json: {paths['coredsl_comparison_json']}")
            print(f"structural_mlir: {paths['coredsl_structural_mlir']}")
            print(f"executable_mlir: {paths['coredsl_executable_mlir']}")
            print(f"iss_structured_mlir: {paths['coredsl_iss_structured_mlir']}")
            print(f"spechls_mlir: {paths['coredsl_spechls_mlir']}")
            print(f"spechls_optimized_mlir: {paths['coredsl_spechls_optimized_mlir']}")
            print(f"prelegalized_ohls: {paths['coredsl_prelegalized_ohls']}")
            print(f"simulator_c: {paths['coredsl_simulator_c']}")
            print(f"simulator_elf_runner_c: {paths['coredsl_simulator_elf_runner_c']}")
            print(f"simulator_llvm: {paths['coredsl_simulator_llvm']}")
            if paths["coredsl_llvm_riscv_tablegen"].exists():
                print(f"llvm_riscv_asm_mlir: {paths['coredsl_llvm_riscv_asm_mlir']}")
                print(f"llvm_riscv_tablegen: {paths['coredsl_llvm_riscv_tablegen']}")
            print(f"switch_loop_mlir: {paths['coredsl_switch_loop_mlir']}")
            return 0
        rc = schedule_main(
            [
                "--project",
                str(paths["project_json"]),
                "--project-out",
                str(paths["project_json"]),
                "--ohls-out",
                str(paths["ohls_dir"] / f"{project_name}.ohls.scheduled.l3.mlir"),
                "--output-level",
                "l3",
                "-o",
                str(paths["schedule_json"]),
                "--report-md",
                str(paths["schedule_report"]),
                "--schedule-log",
                str(paths["schedule_log"]),
                "--clock",
                "1000",
            ]
        )
        return int(rc)
    except ManifestError as exc:
        print(f"coredsl-cli: {exc}")
        return 2
