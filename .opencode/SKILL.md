---
name: coredsl
description: Use when working on OpenHLS CoreDSL parsing, CoreDSL semantics, RV32I CoreDSL models, or the coredsl2ohls bridge from CoreDSL ISA descriptions to OHLS IR.
---

# CoreDSL Flow

Use this skill when changing or debugging the OpenHLS CoreDSL frontend, the
typed CoreDSL AST/model extraction, the pinned RV32I CoreDSL fixture, or the
`ohls-cli coredsl2ohls` path.

## Core Rule

Work from typed CoreDSL AST/model objects and typed xDSL/OHLS operations.

Do not parse CoreDSL, LLVM IR, MLIR, OHLS, Verilog, or schedules with regex,
string splitting, or line-oriented parsing. For CoreDSL, parse into the typed AST
with `coredsl.parser`. For OHLS, inspect and transform xDSL operation, type, and
attribute classes.

Do not add fallback paths that skip an unsupported CoreDSL feature, drop an
instruction, shrink architectural state, ignore memory/trap behavior, or make a
scheduling problem disappear by changing the input problem. If the typed API does
not expose a needed concept, extend the typed API first. If unsupported, fail
explicitly with a diagnostic.

## Primary Files

- `coredsl/parser/CoreDSL2.g4`: reference grammar for the CoreDSL2 language.
- `coredsl/parser/ast.py`: typed CoreDSL AST classes.
- `coredsl/parser/parser.py`: handwritten parser used by tests and flow.
- `coredsl/parser/imports.py`: filesystem import resolver for multi-file models.
- `coredsl/dialect/iss_model.py`: typed ISA/model extraction, inheritance, constants, architectural state, decode masks, split fields.
- `coredsl/dialect/ohls_cpu_lowering.py`: typed CoreDSL/RV32I ISS-to-OHLS lowering.
- `coredsl/dialect/c_iss_lowering.py`: strict generated C ISS for RV32I tests.
- `coredsl/dialect/semantic_lowering.py`: CoreDSL behavior-to-xDSL semantic lowering subset.
- `ohls_flow/manifest.py`: strict manifest schema, CoreDSL manifest fields.
- `ohls_flow/config.py`: `BuildConfig` CoreDSL frontend fields.
- `ohls_flow/engine.py`: reusable project config/target dispatch.
- `ohls_flow/driver.py`: `action_coredsl2ohls` and schedule wiring.
- `tools/ohls_cli.py`: canonical user-facing CLI.
- `test/coredsl/inputs/rv32i/`: pinned RV32I CoreDSL fixture and license.
- `test/coredsl/test_rv32i_model.py`: real RV32I model extraction coverage.
- `test/coredsl/test_rv32i_c_iss.py`: generated C ISS compile/run coverage.
- `test/coredsl/test_ohls_cpu_lowering.py`: typed OHLS CPU lowering coverage.
- `test/coredsl/test_ohls_cli_coredsl_flow.py`: `ohls-cli` CoreDSL flow coverage.

## CoreDSL Language Notes

CoreDSL sources are parsed into a typed AST. Important AST concepts include:

- `SourceFile`: one parsed unit after import resolution.
- `IsaDef`: `InstructionSet` or related ISA definition, with optional `extends` bases.
- Sections: `architectural_state`, `instructions`, and `functions`.
- `Declaration` and `Declarator`: state, constants, arrays, references, and extern declarations.
- `InstructionDef`: instruction name, attributes, encoding, assembly string, and behavior.
- Encoding entries: fixed bit values and named fields such as `imm[12:12]` or `rd[4:0]`.
- Expressions/statements: typed AST nodes such as `BinaryExpr`, `AssignmentExpr`, `SliceExpr`, `IfStatement`, and `CallExpr`.

Semantic constraints in the active flow:

- Imports are filesystem-only and resolved by `parse_file_with_imports`.
- ISA inheritance is semantic; `build_iss_model` flattens inherited sections in typed AST order.
- Integer constants such as `XLEN`, `RFS`, and cause codes are evaluated from typed expressions.
- Architectural state currently supports scalar and one-dimensional integer/bool storage.
- Split logical fields are represented by `FieldSpec` and `FieldSegment`, not by source text.

## RV32I Model Context

The active fixture is copied from Seal5's pinned CoreDSL repository:

- Upstream repository: `https://github.com/tum-ei-eda/RISCV_ISA_CoreDSL.git`
- Pinned commit: `eb3ab4bce0f6fabf2894a750aedd8a01066b71a5`
- Local fixture path: `test/coredsl/inputs/rv32i/`
- Primary ISA file: `test/coredsl/inputs/rv32i/RV32I.core_desc`

Current supported integrated scope:

- Base `InstructionSet RV32I` only.
- 32-bit instructions and `XLEN = 32`.
- Register file `X[32]`, scalar `PC`, byte-addressed `MEM`, plus inherited state such as `FENCE`, `RES`, `PRIV`, and `DPC`.
- Full base RV32I instruction names from `coredsl/dialect/c_iss_lowering.py::RV32I_INSTRUCTIONS`.
- Unsupported in the integrated OHLS path: `Zicsr`, `Zifencei`, `RVNMode`, `RVSMode`, `RVDebug`, and extension ISAs in the fixture.

Important RV32I semantics in the OHLS bridge:

- `MEM` is byte-addressed and little-endian.
- Fetch reads four bytes from `MEM[PC + 0..3]`.
- `PC` is byte-addressed and normally increments by 4.
- `x0` is hardwired zero by suppressing writes to `rd == 0`.
- Jumps/branches use sign-extended split immediates from typed `FieldSpec` data.
- Invalid fetch/access/decode paths trap rather than silently continuing.
- The generated ISS loop is one flattened `ohls.untimed.loop`, marked `pipeline_enable = 1`, `pipeline_ii = 1`.
- CoreDSL sub-behavior is flattened by construction; do not introduce nested untimed loops for instruction semantics unless the pipeline contract is deliberately redesigned.

## coredsl2ohls Manifest Contract

CoreDSL projects use `tools/ohls_cli.py` with `frontend: "coredsl"` in
`ohls_project.json`.

Required fields:

- `project_name`: output/artifact base name.
- `frontend`: must be `"coredsl"`.
- `top_function`: emitted OHLS task symbol, for example `"rv32i_cpu"`.
- `coredsl_file`: path to the `.core_desc` model, relative to the manifest or absolute.
- `coredsl_isa`: currently must be `"RV32I"`.
- `coredsl_program_words`: non-empty list of uint32 instruction words.
- `coredsl_memory_depth`: positive i32-sized finite byte depth for RV32I `MEM`.

Why `coredsl_memory_depth` is required:

- The CoreDSL RV32I model declares `MEM[1 << XLEN]`, i.e. 4 GiB for XLEN=32.
- OHLS `ohls.scratchpad` has a finite `i32` depth attribute.
- The flow must not silently shrink architectural memory; the manifest must state the synthesizable depth.

Example minimal manifest:

```json
{
  "project_name": "rv32i_min",
  "frontend": "coredsl",
  "top_function": "rv32i_cpu",
  "coredsl_file": "test/coredsl/inputs/rv32i/RV32I.core_desc",
  "coredsl_isa": "RV32I",
  "coredsl_program_words": [115],
  "coredsl_memory_depth": 64,
  "target_clock_period_ps": 20000
}
```

`115` is `0x00000073`, an RV32I `ECALL` instruction.

## Bridge Architecture

The CoreDSL-to-OHLS path is:

1. `tools/ohls_cli.py` reads and validates `ohls_project.json`.
2. `ohls_flow.manifest` resolves CoreDSL fields and rejects malformed projects.
3. `ohls_flow.config.BuildConfig` carries `frontend`, `coredsl_file`, `coredsl_isa`, `coredsl_program_words`, and `coredsl_memory_depth`.
4. `ohls_flow.driver.action_coredsl2ohls` parses with `parse_file_with_imports`.
5. `build_iss_model` extracts the typed ISA model.
6. `lower_iss_model_to_ohls_cpu_task` emits a typed OHLS `TaskOp` and flattened pipelined `UntimedLoopOp`.
7. The xDSL module is verified, printed once at the output boundary, and written to `output/ohls/<project>.ohls.mlir`.
8. Project JSON records `source.frontend = "coredsl"`, CoreDSL inputs, and `source.ohls_untimed_path/text`.
9. `ohls-cli schedule` calls `coredsl2ohls` instead of `llvm`/`cf2ohls` for CoreDSL projects.
10. The scheduler consumes the existing project JSON OHLS contract through `scheduling.run_cfg_scheduler`.

Do not route CoreDSL projects through C/LLVM actions. C-only targets should fail
explicitly on `frontend: "coredsl"` unless a real CoreDSL-specific equivalent is
implemented.

## Pipeline Contract

The CoreDSL-generated main ISS loop should be pipelined.

- Emit one `UntimedLoopOp` for the main fetch/decode/execute loop.
- Set `pipeline_enable=True` and `pipeline_ii=1` on the loop.
- Keep all instruction behavior in the single flattened loop body.
- Do not add nested untimed loops for instruction decode/semantics.
- In schedule logs, a correctly marked CoreDSL ISS loop should be scheduled with IMS, not LS.

Large RV32I models may currently make IMS scheduling slow. A timeout does not
mean the pipeline contract is absent; inspect typed loop attributes and scheduler
logs to distinguish pipeline intent from scheduler performance.

## Testing Workflow

Focused tests:

```bash
PYTHONDONTWRITEBYTECODE=1 python -m pytest -q test/coredsl
```

Useful targeted tests:

```bash
PYTHONDONTWRITEBYTECODE=1 python -m pytest -q test/coredsl/test_rv32i_model.py
PYTHONDONTWRITEBYTECODE=1 python -m pytest -q test/coredsl/test_ohls_cpu_lowering.py
PYTHONDONTWRITEBYTECODE=1 python -m pytest -q test/coredsl/test_ohls_cli_coredsl_flow.py
```

Manual temporary schedule smoke test:

```bash
PYTHONDONTWRITEBYTECODE=1 python tools/ohls_cli.py schedule --project /tmp/opencode/rv32i_coredsl_schedule/ohls_project.json --clean --timeout 300
```

Expected observations:

- `coredsl2ohls` emits and verifies untimed OHLS.
- The RV32I module has exactly one `UntimedLoopOp`.
- That loop has `pipeline_enable = 1` and `pipeline_ii = 1`.
- The scheduler reports `using IMS` for `rv32i_fetch_decode_execute`.

After pytest, check that no bytecode was generated under the CoreDSL paths:

```bash
PYTHONDONTWRITEBYTECODE=1 python -m pytest -q test/coredsl
```

Then verify there are no `coredsl/**/__pycache__` or `test/coredsl/**/__pycache__` directories.

## Common Failure Modes

- Missing `coredsl_memory_depth`: fail explicitly; do not infer or shrink `MEM`.
- Selecting an extension ISA: fail explicitly unless support is implemented through typed model/lowering changes.
- Decode field bugs: inspect `FieldSpec.segments`; do not derive split immediates from source text.
- Parser/import bugs: reproduce with `parse_file_with_imports`, not manual file concatenation.
- Large initialized memory output: omit dense zero initializers; only non-zero initializers need dense attributes.
- Schedule uses LS: check `UntimedLoopOp.pipeline_enable` and `pipeline_ii` typed attributes.
- IMS timeout on RV32I: classify as scheduler scalability/performance, not missing pipeline intent, if the loop attributes and log show IMS.
- C-only verification target on CoreDSL project: should fail clearly until a CoreDSL-specific verification path exists.

## Related Skills

- Use `front-skill` for OHLS dialect, frontend metadata, or xDSL/MLIR dialect parity changes.
- Use `ims-scheduler` when the generated CoreDSL OHLS reaches IMS and the issue is scheduling legality, RecMII, memory dependencies, continue/exit placement, or pipeline phases.
- Use `debug-rtl` when scheduled CoreDSL OHLS reaches RTL/CycleSim and fails in backend simulation or Verilator.
