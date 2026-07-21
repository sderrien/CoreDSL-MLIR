#!/usr/bin/env python3
"""Dump the typed RV32I CoreDSL-to-OHLS frontend flow.

Role:
Provide a small, inspectable example that starts from the pinned RV32I CoreDSL
model and writes each major frontend representation: the typed Python AST, the
CoreDSL xDSL/MLIR dialect, and the two OHLS variants used for the array-value
experiment.

Goal:
Make the CoreDSL frontend pipeline visible without recovering semantics from
text dumps.  The script constructs every artifact from typed parser/model/xDSL
objects and prints only at the final artifact boundary.
"""

from __future__ import annotations

import argparse
from dataclasses import fields, is_dataclass
import json
from io import StringIO
from pathlib import Path
import sys
from typing import Any, Mapping, Sequence


def _repo_root() -> Path:
    """Return the repository root containing the CoreDSL tooling.

    Role:
    Let the example run both from the repository root and directly from this
    fixture directory.

    Goal:
    Avoid depending on the caller's current working directory while keeping the
    script self-contained for documentation and tests.
    """

    for parent in Path(__file__).resolve().parents:
        if (parent / "pyproject.toml").is_file() and (parent / "src" / "coredsl").is_dir():
            return parent
    raise RuntimeError("could not locate the CoreDSL repository root")


REPO_ROOT = _repo_root()
XDSL_DIR = REPO_ROOT / "thirdparties" / "xdsl"
for path in (REPO_ROOT, XDSL_DIR):
    if str(path) not in sys.path:
        sys.path.insert(0, str(path))

from coredsl.dialect import CoreDSLDecodeHWSlicingPass, CoreDSLFactorSelectNPass, CoreDSLFlattenCombLogicPass, CoreDSLLowerPcAdvancePass, build_iss_model, lower_iss_model_to_ohls_cpu_task, lower_source_to_executable_coredsl_module, lower_source_to_module, lower_source_to_switch_loop_coredsl_module
from coredsl.parser import parse_file_with_imports
from scheduling.ir.ohls_dialect import ArrayReadOp, ArraySyncOp, ArrayUpdateOp, LoadOp, ScratchpadOp, StoreOp, UntimedLoopOp
from scheduling.ir.ohls_tool import make_context
from xdsl.dialects.builtin import ModuleOp
from xdsl.ir import Operation
from xdsl.printer import Printer
from xdsl.transforms.canonicalize import CanonicalizePass
from xdsl.transforms.common_subexpression_elimination import CommonSubexpressionElimination


def _ast_to_json(value: Any) -> Any:
    """Convert typed CoreDSL AST/dataclass objects into JSON data.

    Role:
    Preserve the parsed AST structure in an inspectable artifact, including node
    class names and source spans, without falling back to CoreDSL source text.

    Goal:
    Produce deterministic JSON that is useful for debugging and compact enough to
    inspect: the `SourceFile.text` payload is represented by its length because
    the source is already available next to the dump.
    """

    if isinstance(value, Path):
        return str(value)
    if is_dataclass(value):
        out: dict[str, Any] = {"node": type(value).__name__}
        for item in fields(value):
            field_value = getattr(value, item.name)
            if type(value).__name__ == "SourceFile" and item.name == "text":
                out["text_length"] = len(field_value)
                continue
            out[item.name] = _ast_to_json(field_value)
        return out
    if isinstance(value, list | tuple):
        return [_ast_to_json(item) for item in value]
    if isinstance(value, dict):
        return {str(key): _ast_to_json(item) for key, item in value.items()}
    return value


def _collect_ast_counts(value: Any, counts: dict[str, int] | None = None) -> dict[str, int]:
    """Count typed AST/dataclass node kinds recursively.

    Role:
    Add a lightweight summary to the AST JSON manifest so users can quickly see
    the scale of the parsed RV32I model.

    Goal:
    Keep the summary derived from typed Python objects instead of scanning the
    generated JSON or source text.
    """

    if counts is None:
        counts = {}
    if is_dataclass(value):
        name = type(value).__name__
        counts[name] = counts.get(name, 0) + 1
        for item in fields(value):
            if name == "SourceFile" and item.name == "text":
                continue
            _collect_ast_counts(getattr(value, item.name), counts)
    elif isinstance(value, list | tuple):
        for item in value:
            _collect_ast_counts(item, counts)
    elif isinstance(value, dict):
        for item in value.values():
            _collect_ast_counts(item, counts)
    return counts


def _render_module(module: ModuleOp) -> str:
    """Verify and render one xDSL module as MLIR text.

    Role:
    Keep serialization at the final artifact boundary after the module has been
    built and verified through typed xDSL APIs.

    Goal:
    Give users MLIR files they can inspect while preserving the internal typed
    flow up to this point.
    """

    module.verify()
    stream = StringIO()
    Printer(stream=stream).print_op(module)
    stream.write("\n")
    return stream.getvalue()


def _optimize_ohls_module(module: ModuleOp) -> None:
    """Run generic typed cleanup on OHLS modules before dumping them.

    Role:
    Match the standalone CoreDSL CLI artifact path by factoring common constants
    and repeated arithmetic through xDSL canonicalization/CSE.

    Goal:
    Make the dumped OHLS files representative of the current generated artifacts
    while keeping array-read-specific transformations separate from generic CSE.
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
    Keep the inspectable switch-loop CoreDSL artifact in the dump flow aligned with
    the standalone CLI structured ISS artifact cleanup sequence.

    Goal:
    Remove trivially redundant pure operations and common constants at the
    file-output boundary while preserving the typed lowering pipeline and CoreDSL
    decode operations.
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


def _lower_ohls_module(
    model: Any,
    *,
    program_words: Sequence[int],
    memory_depth: int,
    array_as_value: bool,
) -> ModuleOp:
    """Lower the typed RV32I ISS model into one OHLS module variant.

    Role:
    Share the same CoreDSL-to-OHLS lowering entrypoint for scratchpad and
    array-by-value dumps.

    Goal:
    Ensure the two OHLS artifacts differ only by state representation, not by
    parser/model setup or handwritten textual transformations.
    """

    task = lower_iss_model_to_ohls_cpu_task(
        model,
        program_words=tuple(int(word) for word in program_words),
        task_name="rv32i_cpu",
        state_depth_overrides={"MEM": int(memory_depth)},
        array_as_value=bool(array_as_value),
    )
    module = ModuleOp([task])
    _optimize_ohls_module(module)
    return module


def _op_counts(module: ModuleOp) -> dict[str, int]:
    """Return operation-name counts for one xDSL module.

    Role:
    Summarize generated MLIR artifacts in the flow manifest.

    Goal:
    Let users compare structural size without parsing the printed MLIR files.
    """

    counts: dict[str, int] = {}
    for op in module.walk():
        counts[str(op.name)] = counts.get(str(op.name), 0) + 1
    return dict(sorted(counts.items()))


def _ohls_summary(module: ModuleOp) -> dict[str, Any]:
    """Return a typed structural summary for one OHLS module.

    Role:
    Report the memory/array shape of the scratchpad and array-by-value variants.

    Goal:
    Make it obvious whether the dump contains scratchpads or `ohls.array.*`
    operations without text searching through the MLIR file.
    """

    loop_count = 0
    for op in module.walk():
        if isinstance(op, UntimedLoopOp):
            loop_count += 1
    return {
        "total_ops": sum(1 for _ in module.walk()),
        "untimed_loops": loop_count,
        "scratchpads": sum(1 for op in module.walk() if isinstance(op, ScratchpadOp)),
        "loads": sum(1 for op in module.walk() if isinstance(op, LoadOp)),
        "stores": sum(1 for op in module.walk() if isinstance(op, StoreOp)),
        "array_reads": sum(1 for op in module.walk() if isinstance(op, ArrayReadOp)),
        "array_syncs": sum(1 for op in module.walk() if isinstance(op, ArraySyncOp)),
        "array_updates": sum(1 for op in module.walk() if isinstance(op, ArrayUpdateOp)),
        "op_counts": _op_counts(module),
    }


def _write_text(path: Path, text: str) -> None:
    """Create parent directories and write one text artifact.

    Role:
    Keep output-file handling consistent across JSON and MLIR dumps.

    Goal:
    Make the script safe to run from a clean checkout where `output/flow` does
    not exist yet.
    """

    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def dump_flow(
    *,
    model_path: Path,
    out_dir: Path,
    isa_name: str = "RV32I",
    program_words: Sequence[int] = (0x00000073,),
    memory_depth: int = 64,
) -> Mapping[str, Any]:
    """Generate AST, CoreDSL MLIR, and OHLS MLIR artifacts for RV32I.

    Role:
    Provide the programmatic entrypoint used by both the command-line interface
    and the pytest coverage.

    Goal:
    Keep the example reproducible and testable while making each frontend layer
    available as a concrete file for manual inspection.
    """

    model_path = model_path.resolve()
    out_dir = out_dir.resolve()
    source = parse_file_with_imports(model_path)
    coredsl_module = lower_source_to_module(source)
    coredsl_module.verify()
    executable_coredsl_module = lower_source_to_executable_coredsl_module(source, isa_name=isa_name)
    executable_coredsl_module.verify()
    switch_loop_coredsl_module = lower_source_to_switch_loop_coredsl_module(source, isa_name=isa_name)
    _canonicalize_structured_coredsl_module(switch_loop_coredsl_module)
    iss_model = build_iss_model(source, isa_name=isa_name)
    scratchpad_module = _lower_ohls_module(
        iss_model,
        program_words=program_words,
        memory_depth=memory_depth,
        array_as_value=False,
    )
    array_value_module = _lower_ohls_module(
        iss_model,
        program_words=program_words,
        memory_depth=memory_depth,
        array_as_value=True,
    )

    paths = {
        "ast_json": out_dir / "01-rv32i.ast.json",
        "coredsl_mlir": out_dir / "02-rv32i.coredsl.mlir",
        "coredsl_executable_mlir": out_dir / "03-rv32i.coredsl.executable.mlir",
        "ohls_scratchpad_mlir": out_dir / "04-rv32i.ohls.scratchpad.mlir",
        "ohls_array_value_mlir": out_dir / "05-rv32i.ohls.array_value.mlir",
        "coredsl_switch_loop_mlir": out_dir / "06-rv32i.coredsl.switch_loop.mlir",
        "manifest_json": out_dir / "manifest.json",
    }

    ast_payload = {
        "version": "openhls-coredsl-ast-dump-v1",
        "model_path": str(model_path),
        "ast": _ast_to_json(source),
        "node_counts": dict(sorted(_collect_ast_counts(source).items())),
    }
    _write_text(paths["ast_json"], json.dumps(ast_payload, indent=2, sort_keys=True) + "\n")
    _write_text(paths["coredsl_mlir"], _render_module(coredsl_module))
    _write_text(paths["coredsl_executable_mlir"], _render_module(executable_coredsl_module))
    _write_text(paths["ohls_scratchpad_mlir"], _render_module(scratchpad_module))
    _write_text(paths["ohls_array_value_mlir"], _render_module(array_value_module))
    _write_text(paths["coredsl_switch_loop_mlir"], _render_module(switch_loop_coredsl_module))

    manifest = {
        "version": "openhls-coredsl-rv32i-flow-dump-v2",
        "model_path": str(model_path),
        "isa_name": isa_name,
        "iss_instruction_count": len(iss_model.instructions),
        "program_words": [int(word) for word in program_words],
        "memory_depth": int(memory_depth),
        "artifacts": {key: str(path) for key, path in paths.items() if key != "manifest_json"},
        "ast_node_counts": ast_payload["node_counts"],
        "coredsl_mlir_op_counts": _op_counts(coredsl_module),
        "coredsl_executable_mlir_op_counts": _op_counts(executable_coredsl_module),
        "coredsl_switch_loop_mlir_op_counts": _op_counts(switch_loop_coredsl_module),
        "ohls_scratchpad": _ohls_summary(scratchpad_module),
        "ohls_array_value": _ohls_summary(array_value_module),
    }
    _write_text(paths["manifest_json"], json.dumps(manifest, indent=2, sort_keys=True) + "\n")
    return manifest


def _parse_program_words(values: Sequence[str] | None) -> tuple[int, ...]:
    """Parse command-line RV32I program words.

    Role:
    Let users override the default ECALL program with decimal or `0x` literals.

    Goal:
    Keep the example flexible without adding a separate binary loader.
    """

    if not values:
        return (0x00000073,)
    return tuple(int(value, 0) for value in values)


def main(argv: Sequence[str] | None = None) -> int:
    """Command-line entrypoint for the RV32I CoreDSL flow dump."""

    fixture_dir = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser(description="Dump RV32I CoreDSL frontend flow artifacts")
    parser.add_argument("--model", default=str(fixture_dir / "RV32I.core_desc"), help="CoreDSL model entry file")
    parser.add_argument("--isa", default="RV32I", help="CoreDSL ISA name to extract")
    parser.add_argument("--out-dir", default=str(fixture_dir / "output" / "flow"), help="artifact output directory")
    parser.add_argument("--memory-depth", type=int, default=64, help="finite RV32I MEM byte depth")
    parser.add_argument("--program-word", action="append", help="RV32I instruction word, decimal or 0x-prefixed")
    args = parser.parse_args(argv)

    manifest = dump_flow(
        model_path=Path(args.model),
        out_dir=Path(args.out_dir),
        isa_name=str(args.isa),
        program_words=_parse_program_words(args.program_word),
        memory_depth=int(args.memory_depth),
    )
    print(manifest["artifacts"]["ast_json"])
    print(manifest["artifacts"]["coredsl_mlir"])
    print(manifest["artifacts"]["coredsl_executable_mlir"])
    print(manifest["artifacts"]["ohls_scratchpad_mlir"])
    print(manifest["artifacts"]["ohls_array_value_mlir"])
    print(Path(args.out_dir).resolve() / "manifest.json")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
