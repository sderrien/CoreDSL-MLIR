from __future__ import annotations

from pathlib import Path
import os
import shutil
import subprocess

import pytest

from coredsl.dialect import assemble_llvm_riscv_custom_assembly, build_iss_model, compile_llvm_riscv_mixed_assembly, disassemble_llvm_riscv_custom_binary, generate_rv32i_c_elf_runner, generate_rv32i_c_iss, generate_llvm_riscv_tablegen, lower_source_to_llvm_riscv_asm_module
from coredsl.parser import parse_file_with_imports


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def test_simd128_extension_generates_tablegen_binary_and_disassembly(tmp_path: Path) -> None:
    """Generate a 128-bit SIMD assembler extension and exercise its program."""

    source = parse_file_with_imports(FIXTURE_DIR / "SIMD128.core_desc")
    module = lower_source_to_llvm_riscv_asm_module(source, isa_name="SIMD128")
    module.verify()

    tablegen = generate_llvm_riscv_tablegen(module)
    binary = assemble_llvm_riscv_custom_assembly(module, (FIXTURE_DIR / "SIMD128.s").read_text(encoding="utf-8"))
    disassembly = disassemble_llvm_riscv_custom_binary(module, binary)

    tablegen_path = tmp_path / "SIMD128.td"
    binary_path = tmp_path / "program.bin"
    disassembly_path = tmp_path / "program.dis"
    tablegen_path.write_text(tablegen, encoding="utf-8")
    binary_path.write_bytes(binary)
    disassembly_path.write_text(disassembly, encoding="utf-8")

    assert "def CDSL_VR128 : RISCVRegisterClass<[untyped], 128," in tablegen
    assert "def CDSL_Q#Index : RISCVReg<Index, \"q\" # Index>;" in tablegen
    for mnemonic in ("vadd.b", "vadd.h", "vadd.w", "vmul.b", "vmul.h", "vmul.w", "vload", "vstore", "vshuffle", "vamsk.b", "vamsk.h", "vamsk.w"):
        assert f'"{mnemonic}"' in tablegen
    assert binary_path.stat().st_size == 13 * 4
    assert disassembly == """\
00000000: 000520ab  vload q1, 0(x10)
00000004: 0105212b  vload q2, 16(x10)
00000008: 0020818b  vadd.b q3, q1, q2
0000000c: 0221820b  vadd.h q4, q3, q2
00000010: 0412028b  vadd.w q5, q4, q1
00000014: 0612830b  vmul.b q6, q5, q1
00000018: 0823038b  vmul.h q7, q6, q2
0000001c: 0a13840b  vmul.w q8, q7, q1
00000020: 1a83c4db  vshuffle q9, q7, q8, 0x1b
00000024: 0c04958b  vamsk.b x11, q9
00000028: 0e04960b  vamsk.h x12, q9
0000002c: 1004968b  vamsk.w x13, q9
00000030: 0295302b  vstore q9, 32(x10)
"""

    _verify_tablegen_fragment(tablegen_path, tmp_path)


def test_simd128_rv32i_program_compiles_and_self_checks_in_generated_iss(tmp_path: Path) -> None:
    """Generate a SIMD128 ISS, then run the mixed RV32I/SIMD self-checking ELF."""

    cc = shutil.which("cc")
    if cc is None or shutil.which("llvm-mc") is None or shutil.which("ld.lld") is None:
        pytest.skip("a C compiler, llvm-mc, and ld.lld are required for execution")
    source = parse_file_with_imports(FIXTURE_DIR / "SIMD128.core_desc")
    model = build_iss_model(source, isa_name="SIMD128")
    module = lower_source_to_llvm_riscv_asm_module(source, isa_name="SIMD128")
    elf = tmp_path / "simd128.elf"
    compile_llvm_riscv_mixed_assembly(module, (FIXTURE_DIR / "SIMD128_program.s").read_text(encoding="utf-8"), elf)

    simulator = generate_rv32i_c_iss(model, prefix="simd128")
    assert "uint8_t V[32][16];" in simulator
    assert "uint8_t shuffled[16];" in simulator
    assert "state->V[vd & 31u]" in simulator

    runner_source = tmp_path / "simd128_runner.c"
    runner_source.write_text(
        simulator
        + "\n"
        + generate_rv32i_c_elf_runner(prefix="simd128", simd128=True),
        encoding="utf-8",
    )
    runner = tmp_path / "simd128_runner"
    build = subprocess.run([cc, "-std=c11", "-O2", str(runner_source), "-o", str(runner)], capture_output=True, text=True, check=False)
    assert build.returncode == 0, build.stdout + build.stderr
    run = subprocess.run([str(runner), str(elf), "100"], capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stdout + run.stderr
    assert "trap_cause=11" in run.stderr
    assert "x10=0" in run.stderr


def _verify_tablegen_fragment(fragment: Path, tmp_path: Path) -> None:
    """Parse the generated fragment against local LLVM RISC-V TableGen sources."""

    tblgen = shutil.which("llvm-tblgen")
    llvm_source = _llvm_source_dir()
    if tblgen is None or llvm_source is None:
        pytest.skip("llvm-tblgen or local LLVM RISC-V TableGen sources are unavailable")

    riscv_dir = llvm_source / "lib" / "Target" / "RISCV"
    wrapper = tmp_path / "SIMD128-wrapper.td"
    instr_info = riscv_dir / "RISCVInstrInfo.td"
    includes = 'include "RISCV.td"\n' if 'include "CoreDSLXsimd128.td"' in instr_info.read_text(encoding="utf-8") else 'include "RISCV.td"\ninclude "SIMD128.td"\n'
    wrapper.write_text(includes, encoding="utf-8")
    run = subprocess.run(
        [
            tblgen,
            "-I",
            str(tmp_path),
            "-I",
            str(riscv_dir),
            "-I",
            str(llvm_source / "include"),
            "-gen-instr-info",
            str(wrapper),
            "-o",
            str(tmp_path / "SIMD128GenInstrInfo.inc"),
        ],
        capture_output=True,
        text=True,
        check=False,
    )
    assert run.returncode == 0, run.stdout + run.stderr


def _llvm_source_dir() -> Path | None:
    """Locate a sibling LLVM source checkout for optional TableGen validation."""

    configured = os.environ.get("LLVM_SOURCE_DIR")
    candidates = [Path(configured)] if configured else []
    workspace_parent = Path(__file__).resolve().parents[4]
    candidates.append(workspace_parent / "llvm-20.0" / "llvm")
    for candidate in candidates:
        if (candidate / "lib" / "Target" / "RISCV" / "RISCV.td").is_file():
            return candidate
    return None
