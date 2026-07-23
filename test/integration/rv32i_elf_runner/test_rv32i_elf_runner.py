from __future__ import annotations

from pathlib import Path
import shutil
import struct
import subprocess

import pytest

from coredsl.dialect import build_iss_model, generate_rv32i_c_elf_runner, generate_rv32i_c_iss, generate_rv32i_llvm_iss
from coredsl.parser import parse_file_with_imports


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def test_generated_rv32i_elf_runner_loads_and_runs_elf(tmp_path: Path) -> None:
    """Compile the generated ISS plus ELF runner and execute an ELF image."""

    cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
    if cc is None:
        pytest.skip("no host C compiler available for generated RV32I ELF runner test")

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    model = build_iss_model(source, isa_name="RV32I")
    iss_c = generate_rv32i_c_iss(model)
    runner_c = generate_rv32i_c_elf_runner()

    assert "usage:" in runner_c
    assert "ELF32" in runner_c
    assert "PT_LOAD" in runner_c

    iss_path = tmp_path / "rv32i_iss.c"
    runner_path = tmp_path / "rv32i_elf_runner.c"
    elf_path = tmp_path / "exit7.elf"
    exe_path = tmp_path / "rv32i_elf_runner"
    iss_path.write_text(iss_c, encoding="utf-8")
    runner_path.write_text(runner_c, encoding="utf-8")
    elf_path.write_bytes(_rv32i_elf([0x00700513, 0x00000073]))

    compile_run = subprocess.run(
        [cc, "-std=c99", "-Wall", "-Wextra", str(iss_path), str(runner_path), "-o", str(exe_path)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert compile_run.returncode == 0, compile_run.stderr

    run = subprocess.run([str(exe_path), str(elf_path), "16", "1024"], capture_output=True, text=True, check=False)
    assert run.returncode == 7, run.stdout + run.stderr
    assert "trap_cause=11" in run.stderr
    assert "x10=7" in run.stderr


def test_generated_rv32i_elf_runner_links_with_llvm_iss(tmp_path: Path) -> None:
    """Use the same generated C ELF runner with the LLVM ISS artifact."""

    clang = shutil.which("clang")
    if clang is None:
        pytest.skip("no clang available for generated RV32I LLVM ISS ELF runner test")

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    model = build_iss_model(source, isa_name="RV32I")
    iss_ll = generate_rv32i_llvm_iss(model)
    runner_c = generate_rv32i_c_elf_runner()

    iss_path = tmp_path / "rv32i_iss.ll"
    runner_path = tmp_path / "rv32i_elf_runner.c"
    elf_path = tmp_path / "exit0.elf"
    exe_path = tmp_path / "rv32i_llvm_elf_runner"
    iss_path.write_text(iss_ll, encoding="utf-8")
    runner_path.write_text(runner_c, encoding="utf-8")
    elf_path.write_bytes(_rv32i_elf([0x00000513, 0x00000073]))

    compile_run = subprocess.run(
        [clang, "-std=c99", "-Wall", "-Wextra", "-Wno-override-module", str(runner_path), str(iss_path), "-o", str(exe_path)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert compile_run.returncode == 0, compile_run.stderr

    run = subprocess.run([str(exe_path), str(elf_path), "16", "1024"], capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stdout + run.stderr
    assert "trap_cause=11" in run.stderr


def _rv32i_elf(words: list[int], *, entry: int = 0, load_addr: int = 0) -> bytes:
    """Build a minimal ELF32 little-endian RISC-V executable with one PT_LOAD."""

    code = b"".join(struct.pack("<I", word) for word in words)
    elf_header_size = 52
    program_header_size = 32
    file_offset = 0x100
    header = bytearray(elf_header_size)
    header[0:4] = b"\x7fELF"
    header[4] = 1
    header[5] = 1
    header[6] = 1
    struct.pack_into(
        "<HHIIIIIHHHHHH",
        header,
        16,
        2,
        243,
        1,
        int(entry),
        elf_header_size,
        0,
        0,
        elf_header_size,
        program_header_size,
        1,
        0,
        0,
        0,
    )
    program_header = struct.pack("<IIIIIIII", 1, file_offset, int(load_addr), int(load_addr), len(code), len(code), 5, 4)
    padding = b"\x00" * (file_offset - elf_header_size - program_header_size)
    return bytes(header) + program_header + padding + code
