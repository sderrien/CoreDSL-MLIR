CoreDSL MLIR/XDSL frontend

## Tutorial

See [`tutorial/tuto.md`](tutorial/tuto.md) for an end-to-end SIMD128 extension
tutorial covering CoreDSL instruction semantics, custom LLVM toolchains,
simulator generation, ELF execution, and SpecHLS IR.

## Source layout

Implementation code lives in `src/coredsl/`. The package is separated by role:
`parser/` owns syntax and ASTs, `model/` extracts ISA models, `ir/` defines xDSL
operations, `lowering/` produces target IR, `transforms/` contains xDSL rewrites,
`runtime/` provides executable ISS backends, and `targets/llvm_riscv/` owns LLVM
assembler and toolchain retargeting support. The root `coredsl` and
`coredsl.dialect` modules remain compatibility facades for existing callers.

## LLVM RISC-V assembler extensions

CoreDSL custom instructions encoded in RISC-V `CUSTOM_0` through `CUSTOM_3`
opcode spaces can be lowered to a typed `coredsl_llvm_riscv` xDSL module and
rendered as an LLVM TableGen fragment. The current backend supports canonical
32-bit scalar R format (`rd, rs1, rs2`) and I format (`rd, rs1, imm[11:0]`),
plus fixed-width SIMD `q0`-`q31` forms: vector R, unary vector R, vector load,
and vector store. SIMD TableGen fragments define a 32-register, 128-bit
`CDSL_VR128` register class.

```python
from coredsl.dialect import (
    generate_llvm_riscv_tablegen,
    lower_source_to_llvm_riscv_asm_module,
)

module = lower_source_to_llvm_riscv_asm_module(source, isa_name="MyISA")
tablegen = generate_llvm_riscv_tablegen(module)
```

`retarget_llvm_riscv_toolchain` automates installation and rebuilding. It writes
`CoreDSL<Extension>.td` into LLVM's RISC-V target directory, inserts one managed
include before `RISCVInstrGISel.td`, and, when given a configured build directory,
rebuilds `llvm-mc` and `llvm-objdump`:

```sh
coredsl-cli -toolchain test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 \
  --llvm-source ../llvm-20.0/llvm --llvm-build ./build
```

The generated feature emits a
`FeatureVendorX...` feature and assembler predicate, so custom assembly is
enabled with `llvm-mc -triple=riscv32 -mattr=+xmyisa`.

This produces assembler/disassembler records only. SelectionDAG or GlobalISel
patterns are still required before LLVM can select custom instructions from C
or LLVM IR.

`assemble_llvm_riscv_custom_assembly` and
`disassemble_llvm_riscv_custom_binary` provide a small xDSL-record-driven
reference assembler/disassembler for integration testing before LLVM is rebuilt
with the generated TableGen fragment.
