# LLVM RISC-V Integration Tests

Exercises CoreDSL custom RISC-V instruction lowering, TableGen generation, LLVM source retargeting, and the SIMD128 assembly flow.

- `test_llvm_riscv_asm_lowering.py` validates typed instruction records and idempotent LLVM source installation.
- `test_simd128_llvm_asm_integration.py` validates SIMD128 TableGen, ELF generation, and execution in the generated ISS.

Some checks require `llvm-tblgen`, `llvm-mc`, `ld.lld`, and a host C compiler; unavailable tools cause the relevant test to skip.

Run with:

```sh
pytest -q test/integration/llvm_riscv
```

Or run every integration suite through Python lit:

```sh
lit -sv test/integration
```
