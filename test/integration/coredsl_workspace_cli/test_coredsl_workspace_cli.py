from __future__ import annotations

import importlib.util
from pathlib import Path
import json

from coredsl.cli import _canonicalize_spechls_source_module
from coredsl.dialect import lower_coredsl_module_to_spechls, lower_source_to_switch_loop_coredsl_module
from coredsl.parser import parse_file_with_imports
from spechls.dialect import TaskOp

FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"
CLI_PATH = Path(__file__).resolve().parents[3] / "tools" / "coredsl_cli.py"


def _cli_main():
    """Load the repository CLI without resolving a sibling workspace tools package."""

    spec = importlib.util.spec_from_file_location("coredsl_workspace_cli", CLI_PATH)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module.main


def test_simulator_and_synthesis_workspaces_are_emitted(tmp_path: Path) -> None:
    """Build the requested source-tree simulator and synthesis workspaces."""

    simulator = tmp_path / "sim"
    synthesis = tmp_path / "synthesis"
    description = FIXTURE_DIR / "RV32I.core_desc"

    main = _cli_main()
    assert main(["-simulator", str(description), "--memory-depth", "64", "--output", str(simulator)]) == 0
    manifest = json.loads((simulator / "manifest.json").read_text(encoding="utf-8"))
    assert manifest["isa"] == "RV32I"
    assert (simulator / "iss" / "iss.optimized.spechls.mlir").is_file()
    assert (simulator / "iss" / "elf_harness.c").is_file()
    assert (simulator / "iss" / "Makefile").is_file()
    assert (simulator / "prog" / "smoke.c").is_file()
    generated_tests = json.loads((simulator / "prog" / "generated-tests.json").read_text(encoding="utf-8"))
    assert "ECALL" in generated_tests["instructions"]

    # This is the runtime product of `make -C sim/iss profile-run`: one selector
    # vector per profiled task iteration. Supply a deterministic trace here so the
    # integration test exercises synthesis grouping independently of local C++ tools.
    (simulator / "iss" / "gamma-trace.csv").write_text("0,1\n0,1\n1,0\n", encoding="utf-8")

    assert main(["-synthesis", str(description), "--simulator", str(simulator), "--output", str(synthesis)]) == 0
    profile = json.loads((synthesis / "gamma-profile.json").read_text(encoding="utf-8"))
    assert profile["input"].endswith("iss.optimized.spechls.mlir")
    assert profile["gamma_count"] > 0
    assert profile["configurations"] == [
        {"selectors": [0, 1], "iterations": 2, "probability": 2 / 3},
        {"selectors": [1, 0], "iterations": 1, "probability": 1 / 3},
    ]
    markdown = (synthesis / "gamma-configurations.md").read_text(encoding="utf-8")
    html = (synthesis / "gamma-configurations.html").read_text(encoding="utf-8")
    assert "| `0, 1` | 2 | 0.666667 |" in markdown
    assert "<td>0.666667</td>" in html


def test_simd128_simulator_workspace_lowers_vector_slices_to_spechls(tmp_path: Path) -> None:
    """Lower packed vector lane writes and shuffle part-selects through SpecHLS."""

    simulator = tmp_path / "simd128-sim"
    main = _cli_main()
    assert main(
        [
            "-simulator",
            str(FIXTURE_DIR / "SIMD128.core_desc"),
            "--isa",
            "SIMD128",
            "--memory-depth",
            "256",
            "--output",
            str(simulator),
        ]
    ) == 0
    optimized = (simulator / "iss" / "iss.optimized.spechls.mlir").read_text(encoding="utf-8")
    assert "spechls.kernel @simd128_run" in optimized
    assert not (simulator / "iss" / "iss.ll").exists()
    assert "does not implement instruction 'VADD8'" in (simulator / "iss" / "llvm-iss-unavailable.txt").read_text(encoding="utf-8")
    generated_tests = json.loads((simulator / "prog" / "generated-tests.json").read_text(encoding="utf-8"))
    assert any(path.endswith("VADD8/smoke.s") for path in generated_tests["generated_smoke_tests"])


def test_spechls_lowering_extracts_recurrence_scc_tasks() -> None:
    """Outline typed SCC tasks before the serialized gamma-exploration input exists."""

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    structured = lower_source_to_switch_loop_coredsl_module(source, isa_name="RV32I", state_depth_overrides={"MEM": 64})
    _canonicalize_spechls_source_module(structured)
    lowered = lower_coredsl_module_to_spechls(structured)

    task_names = [task.sym_name.data for task in lowered.walk() if isinstance(task, TaskOp)]
    assert "scc_0" in task_names
    assert "rv32i_run_gamma_profile" in task_names
