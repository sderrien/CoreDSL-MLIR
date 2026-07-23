# Integration Tests

Each folder is one independently runnable CoreDSL workflow:

- `coredsl_project_pipeline/`: project lowering, scheduling, and CoreDSL artifacts.
- `coredsl_workspace_cli/`: `tools/coredsl-cli.py` simulator and synthesis workspaces.
- `rv32i_artifact_dump/`: documented RV32I artifact-dump flow.
- `rv32i_c_iss/`: generated C ISS execution.
- `rv32i_llvm_iss/`: generated LLVM ISS execution.
- `rv32i_elf_runner/`: generated ISS ELF loading and execution.
- `llvm_riscv_extension/`: custom RISC-V TableGen and LLVM retargeting.
- `simd128_llvm_toolchain/`: SIMD128 assembly, ELF, and ISS execution.

Run all Python integration tests with `pytest -q test/integration` or all lit
wrappers with `llvm-lit -sv test/integration`.
