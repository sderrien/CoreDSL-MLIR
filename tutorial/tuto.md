# Lab: Designing a SIMD ISA Extension with CoreDSL

This lab introduces two related ideas:

1. An ISA extension is a contract between software and hardware: it defines
   state, instruction bits, assembly syntax, and architectural effects.
2. CoreDSL keeps that contract in one description, then derives toolchain,
   simulator, and SpecHLS artifacts from it.

The lab uses the project SIMD128 example:

```sh
source ./settings.sh
```

Run commands from the repository root. `settings.sh` prepends this repository's
`tools/` directory to `PATH`, making `coredsl-cli` available in the current
shell. The source-tree CLI configures its own import path, but the environment
must provide the OpenHLS/SpecHLS Python packages used by CoreDSL lowering.

## Tutorial Scripts

The tutorial directory contains executable versions of the lab commands:

```text
tutorial/build-toolchain.sh       generate the SIMD128 LLVM extension
tutorial/build-simd128-elf.sh     assemble, link, and disassemble the workload
tutorial/build-simulator.sh       generate and run the C ISS workspace
tutorial/profile-workload.sh      profile one ELF and create HTML/Markdown reports
tutorial/run-simd128-lab.sh       run the complete self-checking SIMD128 lab
```

All generated tutorial artifacts are isolated under `tutorial/output/`:

```text
tutorial/output/llvm-build/       tutorial-specific LLVM build
tutorial/output/toolchain/        generated LLVM extension workspace
tutorial/output/build/            assembled object files and ELF workloads
tutorial/output/sim/              generated simulator workspace and trace
tutorial/output/synthesis/        JSON, Markdown, and HTML profile reports
```

For example, run the full flow with:

```sh
tutorial/run-simd128-lab.sh
```

To compare workload-specific speculation data, profile each ELF into a distinct
report directory:

```sh
tutorial/profile-workload.sh tutorial/output/build/simd128.elf simd128-self-check
tutorial/profile-workload.sh tutorial/output/build/another-workload.elf another-workload
```

## Learning Goals

After completing the lab, you should be able to:

- Explain why an ISA extension needs more than an instruction encoding.
- Read a CoreDSL instruction declaration as a precise architectural contract.
- Distinguish the project SIMD128 extension from standard RISC-V Vector (RVV).
- Generate an LLVM assembler/disassembler extension for custom instructions.
- Generate an executable ISS workspace and run a RISC-V ELF image.
- Read the important state, control, and memory concepts in SpecHLS IR.

## 0. Mental Model: One Description, Several Consumers

An ISA is not just an opcode table. At minimum, an implementation needs to
agree on all of the following:

| Contract part | Why it matters | CoreDSL representation |
| --- | --- | --- |
| Architectural state | Defines what persists between instructions | `architectural_state` |
| Encoding | Lets hardware and tools recognize an instruction | `encoding` |
| Assembly language | Lets programmers write and read the instruction | `assembly` |
| Semantics | Defines the observable state change | `behavior` |
| Tool support | Lets programs be assembled and inspected | LLVM TableGen lowering |
| Executable model | Lets software be tested before hardware exists | C/LLVM ISS and SpecHLS lowering |

Keeping these independently in a compiler backend, handwritten simulator, and
RTL creates a maintenance problem: a later encoding or semantic change can be
applied to only one copy. CoreDSL is intended to make the ISA description the
common input to each consumer.

The flow used in this lab is:

```text
SIMD128.core_desc
       |
       +--> LLVM RISC-V records --> TableGen --> llvm-mc / llvm-objdump
       |
       +--> C / LLVM ISS --> ELF runner --> functional execution
       |
       +--> structured CoreDSL ISS --> SpecHLS --> optimization / C++ / HLS
```

## 1. Inspect the SIMD128 Architectural Contract

Open [`test/inputs/rv32i/SIMD128.core_desc`](../test/inputs/rv32i/SIMD128.core_desc).
It imports RV32I, then extends it:

```coredsl
InstructionSet SIMD128 extends RV32I {
    architectural_state {
        unsigned<128> V[32];
    }
}
```

### Why add `V[32]`?

RV32I has 32-bit general-purpose registers, `X[32]`. Packed arithmetic needs
more data per instruction, so SIMD128 adds 32 registers that are each exactly
128 bits. The extension therefore has two register files:

- `X[0]` through `X[31]`: scalar RV32I integer registers, written in assembly
  as `x0` through `x31`.
- `V[0]` through `V[31]`: fixed-width SIMD registers, written in this project
  as `q0` through `q31`.

The width is deliberately fixed. That makes a `VADD8` instruction unambiguous:
it always performs sixteen byte-lane operations.

### Lab 1: Read one instruction end to end

Study the `VADD8` declaration:

```coredsl
VADD8 {
    encoding: 7'b0000000 :: vs2[4:0] :: vs1[4:0] :: 3'b000
              :: vd[4:0] :: 7'b0001011;
    assembly: {"vadd.b", "{name(vd)}, {name(vs1)}, {name(vs2)}"};
    behavior: {
        V[vd][7:0] = V[vs1][7:0] + V[vs2][7:0];
        // The description continues for all sixteen byte lanes.
    }
}
```

Answer these questions before reading on:

1. Which bits select the destination register?
2. Why is the final seven-bit field significant?
3. Why does the behavior use slices such as `[7:0]` instead of `V[vd] = ...`?

### Explanation

`::` concatenates fields from bit 31 down to bit 0. `vd`, `vs1`, and `vs2` are
five-bit fields. The final `7'b0001011` is RISC-V `CUSTOM_0`, an opcode space
reserved for non-standard extensions. It avoids colliding with base RV32I
instructions.

The assembly template produces:

```asm
vadd.b q3, q1, q2
```

The slices make the arithmetic architectural, not host-language dependent. The
first assignment adds two eight-bit values and writes an eight-bit result. The
other fifteen assignments do the same for the remaining lanes. Each lane wraps
at eight bits, as packed integer arithmetic normally does.

### Lab 2: Change the lane width mentally

`VADD16` has eight 16-bit slice assignments; `VADD32` has four 32-bit slice
assignments. This is the fundamental packed-SIMD design pattern:

```coredsl
V[vd][31:0]   = V[vs1][31:0]   + V[vs2][31:0];
V[vd][63:32]  = V[vs1][63:32]  + V[vs2][63:32];
V[vd][95:64]  = V[vs1][95:64]  + V[vs2][95:64];
V[vd][127:96] = V[vs1][127:96] + V[vs2][127:96];
```

When designing a new instruction, use this sequence:

1. Choose a non-overlapping encoding, preferably in `CUSTOM_0` through
   `CUSTOM_3` for a RISC-V extension.
2. Declare every decoded field and its position.
3. Define a mnemonic and operands that match the fields.
4. Describe each architectural write in `behavior`.
5. Use explicit slices for packed data so widths and wraparound are visible.

## 2. SIMD128 Is Not RISC-V Vector (RVV)

SIMD128 borrows the *idea* of vector arithmetic, but is a compact project ISA,
not the ratified RISC-V V extension. This distinction matters when writing
software and when interpreting toolchain support.

| Topic | SIMD128 | Standard RISC-V V extension |
| --- | --- | --- |
| Register spelling | `q0` to `q31` | `v0` to `v31` |
| Register width | Always 128 bits | VLEN is implementation-defined |
| Active vector length | Entire register every time | `vl` is set by `vsetvli` / `vsetivli` |
| Element width | Encoded by mnemonic: `.b`, `.h`, `.w` | Configured in `vtype` with SEW and LMUL |
| Predication | No mask operand or tail policy | Predication via `v0.t`, tail and mask policy |
| Instruction bits | Custom RISC-V opcode spaces | Official vector opcode encoding |
| Shuffle | Immediate, SSE `shufps`-style lane selection | RVV gather/permute instructions |
| Compiler support | Generated vendor extension | Standard upstream toolchain support |

For example:

```asm
vshuffle q9, q7, q8, 0x1b
```

selects four 32-bit lanes with an immediate. It is intentionally similar to an
SSE `shufps` control word. It is not an RVV `vrgather` instruction, and it does
not depend on `vl`, `vtype`, or an RVV mask register.

### Design takeaway

Fixed-width SIMD makes an early extension easier to specify and implement:
there is no vector-length state machine, no tail policy, and no scalable
register grouping. RVV offers much greater portability and flexibility, but its
architectural contract is correspondingly larger.

## 3. Before the Toolchain Lab: LLVM in Plain Language

You do not need to understand LLVM internals to complete this lab. The following
terms are enough:

| Term | Meaning in this lab |
| --- | --- |
| LLVM | A collection of compiler tools. We use its RISC-V assembler and disassembler, not its optimizer internals. |
| Assembler | Reads text such as `vadd.b q3, q1, q2` and produces machine-code bytes. |
| Disassembler | Reads machine-code bytes and prints assembly text. It is the reverse of the assembler. |
| Object file | An intermediate binary file, usually ending in `.o`, produced by the assembler. |
| Linker | Combines object files and assigns their final addresses to make an executable ELF file. |
| ELF | The executable file format used by the RISC-V simulator in this lab. |
| `llvm-mc` | LLVM's assembler/disassembler command-line tool. |
| `ld.lld` | LLVM's linker command-line tool. |
| TableGen | LLVM's input language for declaring instructions, registers, and assembly syntax. CoreDSL generates this input; you do not write it in this lab. |

The ordinary LLVM RISC-V assembler knows standard RV32I instructions such as
`addi` and `ecall`. It does not know a project-specific mnemonic like `vadd.b`
until it has been rebuilt with the instruction description generated from
CoreDSL.

Think of the custom-toolchain step as teaching two programs the same new words:

- The assembler learns that `vadd.b q3, q1, q2` is legal text and how to encode
  it as a 32-bit instruction.
- The disassembler learns that the same 32-bit encoding should print as
  `vadd.b q3, q1, q2`, rather than an unknown numeric instruction.

You supply two directories because LLVM separates editable source files from
compiled tools:

```text
../llvm-20.0/llvm              LLVM source files that CoreDSL updates
./tutorial/output/llvm-build    Tutorial LLVM build directory containing generated tools
```

CoreDSL writes a generated instruction-description file into the source tree,
asks the build directory to rebuild the two affected command-line tools, and
records their locations in `tutorial/output/toolchain/manifest.json`.

## 4. Lab: Generate a Custom LLVM Toolchain

### Why a toolchain is needed

CoreDSL can encode an instruction, but users also need to write it in assembly
and recognize it in a disassembly. LLVM needs TableGen records that explain the
custom instruction forms, register class, mnemonic, feature gate, and decoder.

The tutorial toolchain script creates `tutorial/output/toolchain/`, containing a generated TableGen
copy, Makefile, and manifest. It installs the same generated fragment into the
LLVM source/build pair you select, then rebuilds `llvm-mc` and `llvm-objdump`.

```sh
coredsl-cli -toolchain test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 --jobs 8
```

You may set the locations once instead:

```sh
coredsl-cli -toolchain test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 --jobs 8
```

After `source ./settings.sh`, `LLVM_SOURCE_DIR` defaults to the sibling LLVM 20
source tree (`../llvm-20.0/llvm`) and `LLVM_BUILD_DIR` defaults to this
repository's `./build` directory. When that build directory has no LLVM CMake
configuration, `coredsl-cli -toolchain` configures it for the RISC-V target
before rebuilding the tools. Override either variable before invoking the
command when using another LLVM checkout or build.

The equivalent explicit settings are:

```sh
export LLVM_SOURCE_DIR="$(pwd)/../llvm-20.0/llvm"
export LLVM_BUILD_DIR="$(pwd)/tutorial/output/llvm-build"
```

### Checkpoint: What changed?

Inspect the generated workspace:

```sh
cat tutorial/output/toolchain/manifest.json
ls tutorial/output/toolchain
```

The manifest records the generated TableGen path and the actual rebuilt
`llvm-mc` / `llvm-objdump` paths. The workspace does not copy an entire LLVM
checkout; the explicitly provided LLVM source tree is the customized toolchain
source and its build directory contains the executable tools.

Set shell variables to those rebuilt tools:

```sh
LLVM_MC=./tutorial/output/llvm-build/bin/llvm-mc
LLVM_OBJDUMP=./tutorial/output/llvm-build/bin/llvm-objdump
LD_LLD=$(command -v ld.lld)
```

### Lab 4: Assemble, link, and disassemble

The generated extension feature is `+xsimd128`. In the following commands:

- `-triple=riscv32` selects 32-bit RISC-V output.
- `-mattr=+xsimd128` enables the newly generated SIMD128 instruction names.
- `-filetype=obj` asks the assembler for an object file rather than final ELF.
- `-e _start` tells the linker that `_start` is where execution begins.
- `-Ttext=0` places code at address zero, matching the small flat-memory ISS
  examples used in this repository.

Assemble the self-checking example, link it as an RV32 ELF, then disassemble it:

```sh
mkdir -p tutorial/output/build
"$LLVM_MC" -triple=riscv32 -mattr=+xsimd128 -filetype=obj \
  test/inputs/rv32i/SIMD128_program.s -o tutorial/output/build/simd128.o
"$LD_LLD" -m elf32lriscv -e _start -Ttext=0 \
  tutorial/output/build/simd128.o -o tutorial/output/build/simd128.elf
"$LLVM_OBJDUMP" -d --mattr=+xsimd128 tutorial/output/build/simd128.elf
```

Look for `vload`, `vadd.b`, `vshuffle`, `vamsk.b`, and `vstore` in the output.
If custom words display as unknown `.word` values, check that the rebuilt tools
rather than an upstream system LLVM installation are being used and that
`+xsimd128` is present.

### Before LLVM is rebuilt

CoreDSL also has a bring-up path that rewrites custom mnemonics to `.word`
directives while ordinary RV32I assembly is handled by `llvm-mc`. This supports
mixed-assembly ELF production before native mnemonic support exists. It is a
useful bootstrap mechanism, not a replacement for the generated toolchain:
native assembly and disassembly require the TableGen-enabled LLVM build.

## 5. Lab: Generate and Run a Simulator

### Why have an ISS before HLS?

An instruction-set simulator is a fast feedback loop. It lets software execute
against the architectural contract before a synthesized design exists. CoreDSL
generates a C ISS for host execution, emits an LLVM ISS when that backend
supports the selected ISA, and also produces a SpecHLS form for the HLS path.

Generate a workspace with a finite memory size:

```sh
coredsl-cli -simulator test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 \
  --output tutorial/output/sim
```

The default `MEM` depth is 16 MiB (`16777216` bytes). This accommodates normal
small bare-metal ELF code, data, and stack layouts while keeping memory finite
for SpecHLS. Pass `--memory-depth <bytes>` only when a deliberately smaller or
larger architectural memory is required.

The output is deliberately split by role:

```text
tutorial/output/sim/
  manifest.json                 # Records description hash and artifact paths
  iss/
    iss.c                       # Generated C ISS
    iss.ll                      # Generated LLVM ISS, when supported by the ISA
    llvm-iss-unavailable.txt    # Explanation when the LLVM ISS backend lacks ISA support
    elf_harness.c               # Host ELF loader for C/LLVM ISS ABI
    iss.spechls.mlir            # Raw SpecHLS lowering
    iss.optimized.spechls.mlir  # Canonicalized and CSE'd SpecHLS
    Makefile                    # SpecHLS-to-C++ conversion recipe
  prog/
    smoke.c                     # Minimal target program
    generated-tests/            # Per-custom-instruction assembly smoke cases
    generated-tests.json        # Test-generation manifest
```

### Lab 5: Run the C ISS on the ELF

Build the host runner and execute the ELF created in Lab 4:

```sh
cc -std=c11 -O2 tutorial/output/sim/iss/iss.c tutorial/output/sim/iss/elf_harness.c -o tutorial/output/sim/iss/elf-runner
tutorial/output/sim/iss/elf-runner tutorial/output/build/simd128.elf 100 16777216
```

The final two arguments are maximum instruction steps and byte-addressed ISS
memory size. Use the same 16 MiB value selected for the simulator workspace.
The runner loads ELF `PT_LOAD` segments into that memory, sets `PC`
from the ELF entry point, and executes until the program terminates or reaches
the step bound. A bare-metal `ecall` ends execution; the low eight bits of `x10`
become the host exit status. `SIMD128_program.s` uses this convention and exits
with zero when its checks pass.

### Checkpoint: Generated functional tests

Inspect the generated tests:

```sh
cat tutorial/output/sim/prog/generated-tests.json
find tutorial/output/sim/prog/generated-tests -name smoke.s -print
```

For supported LLVM custom instruction forms, CoreDSL emits one assembly smoke
case per instruction. These cases test that custom mnemonics, operands, and
encodings can travel through the toolchain and reach execution.

They are not automatically complete semantic proofs for arbitrary new CoreDSL
behavior. A complete self-checking test needs an expected result. That result
must come from either a semantic reference executor or test vectors supplied by
the ISA author. This distinction is important: successfully executing an opcode
proves integration reachability, not necessarily correctness.

### Current SIMD128 example limitation

The checked-in SIMD128 file is a useful flow example, but is not yet a complete
single semantic source of truth. `VAMSK*` currently writes zero in the CoreDSL
description, and `VLOAD`/`VSTORE` are self-assignments. The specialized C ISS
contains compatibility implementations that instead calculate sign-bit masks
and perform 16-byte transfers. Therefore `SIMD128_program.s` validates that C
ISS compatibility behavior; it is not yet a C-ISS-versus-SpecHLS conformance
test. A real new extension should express those complete semantics in CoreDSL
before treating generated backends as equivalent.

The LLVM-text ISS backend currently implements RV32I only. A SIMD128 workspace
therefore contains `llvm-iss-unavailable.txt` instead of `iss.ll`; this does not
affect the generated C ISS or SpecHLS artifacts used in this lab.

## 6. Lab: Explore the SpecHLS Representation

### Why lower an ISS to SpecHLS?

The C ISS prioritizes quick functional execution. SpecHLS instead makes the
loop-carried state, memory operations, and control choices explicit enough for
scheduling, speculation analysis, and hardware-oriented transformations.

The simulator flow creates two files:

```sh
less tutorial/output/sim/iss/iss.spechls.mlir
less tutorial/output/sim/iss/iss.optimized.spechls.mlir
```

The second is produced with canonicalization, common-subexpression elimination,
and gamma-arm simplification:

```sh
spechls-opt iss.spechls.mlir --canonicalize --cse --simplify-gammas \
  --canonicalize --cse --verify-each \
  -o iss.optimized.spechls.mlir
```

`--simplify-gammas` removes a gamma with identical arms and replaces repeated
non-uniform arms with a LUT-remapped selector and a gamma with one arm per
distinct SSA value.

Before the native optimizer runs, CoreDSL applies SpecHLS xDSL's
`ExtractTasksPass`. It uses typed Tarjan SCC analysis to outline legal
loop-carried recurrence components as `spechls.task` operations such as
`scc_0`; gamma exploration therefore sees explicit task boundaries rather than
the original monolithic kernel graph.

### Lab 6: Identify the important IR concepts

Search the optimized IR for the following operations:

| SpecHLS concept | ISA meaning | Why HLS cares |
| --- | --- | --- |
| `spechls.kernel` | Bounded ISS execution entry point | Defines the hardware candidate and state interface |
| `spechls.mu` | Loop-carried architectural state | Makes dependencies across instruction iterations explicit |
| `spechls.load` | Array read, such as an instruction byte from `MEM` | Identifies memory latency and ordering constraints |
| `spechls.alpha` | Guarded array update | Represents conditional register or memory writes |
| `spechls.gamma` | Control-dependent value choice | Exposes decode/control alternatives to speculation and scheduling |
| `spechls.exit` | Loop termination | Defines when the bounded execution kernel stops |

For example, instruction decode selects one of many alternative next-state
values. In a sequential C program this may be hidden in `if` or `switch` code.
In SpecHLS a `gamma` explicitly records the selection. That explicit structure
is what later analysis can profile and transform.

CoreDSL maps architectural vector state to finite SpecHLS arrays. It expands
transient vector reads into scalar lanes before serialization because the
SpecHLS optimizer does not consume xDSL vector operations. MLIR `index` values
at the kernel boundary are normalized to `i32`, matching RV32 addressing and
allowing the C++ exporter to emit a concrete integer type.

### Optional: Translate to C++ and host LLVM

`tutorial/output/sim/iss/Makefile` captures the external conversion step:

```sh
make -C tutorial/output/sim/iss \
  SPECHLS_TRANSLATE=/path/to/spechls-translate \
  CXX=/path/to/clang++ \
  AP_INT_INCLUDE=/path/to/OpenHLS/library/include \
  SPECHLS_SUPPORT_INCLUDE=/path/to/spechls-circt/codegen
```

This produces `iss.cpp` and host LLVM `iss.ll`. The translated C++ kernel uses a
static-array ABI determined by `--memory-depth`. It is not yet ABI-compatible
with `elf_harness.c`, which targets the generated C/LLVM ISS state structure.
Use the C ISS runner for ELF execution in this lab; the C++ translation is the
bridge toward a hardware-oriented flow.

The shared SpecHLS support helper constructs extraction masks in the operand
type, so translated SIMD128 values do not truncate masks through a 64-bit host
literal. The generated profile harness uses static RAM storage because the
default 16 MiB simulator memory exceeds common host stack limits.

## 7. Lab: Structural Gamma Profiling for Synthesis

### Why profile gamma nodes?

Gamma nodes summarize control alternatives: decode paths, conditional writes,
and other selected values. Their count and shape give a first indication of how
much control-selection structure a hardware schedule must consider.

Generate the synthesis workspace from the same description and simulator:

```sh
coredsl-cli -synthesis test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 \
  --simulator tutorial/output/sim --output tutorial/output/synthesis
cat tutorial/output/synthesis/gamma-profile.json
```

The command verifies that `tutorial/output/sim/manifest.json` was generated from the same
description hash, copies the optimized SpecHLS input, and writes a structural
gamma profile. The JSON separates architectural gamma nodes from profiling-only
task mirrors.

To collect dynamic selector configurations, build and run the instrumented C++
profile target before synthesis. It writes one CSV line per kernel iteration:

```sh
make -C tutorial/output/sim/iss profile-run \
  PROFILE_ELF=tutorial/output/build/simd128.elf \
  SPECHLS_OPT=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-opt \
  SPECHLS_TRANSLATE=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-translate \
  CXX=/home/s/sderrien3/.local/bin/clang++ \
  AP_INT_INCLUDE=/home/s/sderrien3/OpenHLS/library/include \
  SPECHLS_SUPPORT_INCLUDE=/home/s/sderrien3/LOTR/setup/spechls-circt/codegen
```

`PROFILE_ELF` is passed to the generated `gamma_profile_harness.cpp`. The
harness validates the ELF32/RISC-V header, loads every `PT_LOAD` segment into
the same finite memory used by the translated kernel, initializes `PC` from the
ELF entry point, then runs the instrumented ISS. It writes one selector vector
per kernel iteration to `tutorial/output/sim/iss/gamma-trace.csv`.

### Lab 7: Compare workloads

Gamma probabilities are workload-dependent. An ECALL-only program, an
integer-heavy program, and a SIMD128 vector program can take different decode,
memory, and guarded-update paths. Always profile each representative ELF rather
than treating one trace as an ISA-wide probability distribution.

For the SIMD128 self-checking workload:

```sh
make -C tutorial/output/sim/iss profile-run PROFILE_ELF=tutorial/output/build/simd128.elf \
  SPECHLS_OPT=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-opt \
  SPECHLS_TRANSLATE=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-translate \
  CXX=/home/s/sderrien3/.local/bin/clang++ \
  AP_INT_INCLUDE=/home/s/sderrien3/OpenHLS/library/include \
  SPECHLS_SUPPORT_INCLUDE=/home/s/sderrien3/LOTR/setup/spechls-circt/codegen
coredsl-cli -synthesis test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 \
  --simulator tutorial/output/sim --output tutorial/output/synthesis/simd128-self-check
```

For a second ELF, repeat the same two commands with its path and a distinct
synthesis output directory:

```sh
make -C tutorial/output/sim/iss profile-run PROFILE_ELF=tutorial/output/build/another-workload.elf \
  SPECHLS_OPT=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-opt \
  SPECHLS_TRANSLATE=/home/s/sderrien3/LOTR/setup/spechls-circt/build/bin/spechls-translate \
  CXX=/home/s/sderrien3/.local/bin/clang++ \
  AP_INT_INCLUDE=/home/s/sderrien3/OpenHLS/library/include \
  SPECHLS_SUPPORT_INCLUDE=/home/s/sderrien3/LOTR/setup/spechls-circt/codegen
coredsl-cli -synthesis test/inputs/rv32i/SIMD128.core_desc --isa SIMD128 \
  --simulator tutorial/output/sim --output tutorial/output/synthesis/another-workload
```

Each synthesis directory contains:

```text
gamma-profile.json             machine-readable grouped configurations
```

Open the HTML report in a browser or compare the Markdown tables. A configuration
is one complete ordered selector vector; its probability is its occurrence count

This profile is intentionally structural, not a cycle-accurate dynamic profile.
The local SpecHLS source exposes profiling IDs but this repository does not yet
depend on one universal external gamma-profiling driver. If your SpecHLS setup
provides one, use `tutorial/output/synthesis/iss.optimized.spechls.mlir` as its input and retain
the resulting report alongside `gamma-profile.json`.

## Next Experiments

1. Add a new custom packed operation in `SIMD128.core_desc`, with a unique
   custom encoding and explicit lane semantics.
2. Regenerate the toolchain and verify its mnemonic appears in disassembly.
3. Regenerate `tutorial/output/sim/` and inspect the emitted custom smoke test.
4. Add a self-checking assembly program with known expected values.
5. Compare the C ISS result with the intended CoreDSL behavior before relying on
   the SpecHLS lowering for synthesis.

The key lesson is that ISA extension work is a co-design task: instruction bits,
software tools, executable semantics, and hardware lowering must evolve as one
contract.
