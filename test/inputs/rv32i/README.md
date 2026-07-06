RV32I CoreDSL fixtures for OpenHLS tests.

Source repository: https://github.com/tum-ei-eda/RISCV_ISA_CoreDSL
Pinned commit: eb3ab4bce0f6fabf2894a750aedd8a01066b71a5
Seal5 submodule path: examples/common/cdsl/rv_base

These files are copied unchanged from the pinned upstream commit so tests can run
offline and exercise the same CoreDSL model version referenced by Seal5.  The
repository is a fork of https://github.com/Minres/RISCV_ISA_CoreDSL, whose
GitHub metadata declares Apache-2.0 licensing.

Frontend representation dump:

```bash
PYTHONDONTWRITEBYTECODE=1 python test/coredsl/inputs/rv32i/dump_flow.py
```

This starts from `RV32I.core_desc` and writes the main typed frontend layers to
`test/coredsl/inputs/rv32i/output/flow/`:

- `01-rv32i.ast.json`: parsed CoreDSL Python AST with node kinds and source spans.
- `02-rv32i.coredsl.mlir`: structural MLIR using the `coredsl` xDSL dialect.
- `03-rv32i.coredsl.executable.mlir`: executable CoreDSL-container MLIR with `arith`/`memref`/`scf` bodies and `coredsl.array.*` array-value state instead of `coredsl.expr_stmt` / `#coredsl.expr` behavior.
- `04-rv32i.ohls.scratchpad.mlir`: baseline OHLS with architectural state as scratchpads.
- `05-rv32i.ohls.array_value.mlir`: OHLS with architectural state as `ohls.array.*` values.
- `manifest.json`: paths and typed operation-count summaries for the generated artifacts.

The flow is intentionally typed at each step: parser objects are lowered to the
structural CoreDSL dialect with `coredsl.dialect.lower_source_to_module`, to the
executable CoreDSL-container form with `lower_source_to_executable_coredsl_module`,
then the typed ISS model is lowered to OHLS with `lower_iss_model_to_ohls_cpu_task`.

Array-by-value OHLS example:

```bash
PYTHONDONTWRITEBYTECODE=1 python tools/coredsl_cli.py coredsl2ohls --project test/coredsl/inputs/rv32i/ohls_project.json
```

The example manifest runs a one-word RV32I ECALL program (`0x00000073`, stored as
decimal `115`) with a finite 64-byte MEM depth. The standalone CoreDSL CLI emits
both the scratchpad baseline and the array-by-value variant:

- Baseline scheduler artifact: `output/ohls/rv32i_coredsl_array_value.ohls.mlir`
- Baseline comparison copy: `output/coredsl/array_by_value_off/rv32i_coredsl_array_value.ohls.mlir`
- Array-by-value IR: `output/coredsl/array_by_value_on/rv32i_coredsl_array_value.ohls.mlir`
- IR-size comparison: `output/coredsl/rv32i_coredsl_array_value.array_value_compare.json`

The array-by-value file contains `ohls.array.read`, `ohls.array.sync`, and
`ohls.array.update` operations for architectural state instead of direct
`ohls.load` / `ohls.store` state accesses.

Measured IR-size impact for this ECALL example after the CoreDSL CLI's typed
canonicalization/CSE cleanup:

| Metric | Scratchpad baseline | Array-by-value | Delta |
| --- | ---: | ---: | ---: |
| Total typed ops | 2008 | 2088 | +80 |
| Untimed loop body ops | 1993 | 2073 | +80 |
| Scratchpads | 7 | 0 | -7 |
| `ohls.load` / `ohls.store` | 68 / 76 | 0 / 0 | -68 / -76 |
| `ohls.array.read` / `sync` / `update` | 0 / 0 / 0 | 68 / 27 / 76 | +68 / +27 / +76 |
| Rendered MLIR bytes | 101117 | 97395 | -3722 |

The generic CSE cleanup factors repeated field-extraction arithmetic and common
constants before the artifacts are written. The remaining typed operation count
growth comes from array-by-value state needing loop-carried vector constants and
explicit `ohls.array.sync` dependencies, while the rendered MLIR text is still
smaller because the baseline scratchpad memory types and load/store syntax are
verbose.
