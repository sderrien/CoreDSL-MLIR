# Runtime Integration Tests

Exercises executable ISS artifacts generated from the RV32I CoreDSL model.

- `test_rv32i_c_iss.py` compiles and runs the generated C ISS.
- `test_rv32i_llvm_iss.py` compiles and runs the generated LLVM IR ISS.
- `test_rv32i_elf_runner.py` loads RISC-V ELF images through the generated runner.

These tests require a host C compiler. LLVM-backed tests additionally require `clang` and `llvm-mc`.

Run with:

```sh
pytest -q test/integration/runtime
```

Or run every integration suite through Python lit:

```sh
lit -sv test/integration
```
