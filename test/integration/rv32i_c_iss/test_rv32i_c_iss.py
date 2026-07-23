from __future__ import annotations

from pathlib import Path
import shutil
import subprocess

import pytest

from coredsl.dialect import build_iss_model, generate_rv32i_c_iss
from coredsl.parser import parse_file_with_imports


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def test_generated_rv32i_c_iss_runs_c_harness_binaries(tmp_path: Path) -> None:
    """Compile and execute a C harness that instantiates the generated ISS.

    The generated C source comes from the typed RV32I CoreDSL model.  The harness
    loads two small RV32I binaries into the ISS memory: one tests arithmetic and
    branch control flow, the other tests little-endian word stores/loads.  ECALL
    terminates each program through the generated trap path.
    """

    cc = shutil.which("cc") or shutil.which("gcc") or shutil.which("clang")
    if cc is None:
        pytest.skip("no host C compiler available for generated RV32I ISS test")

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    model = build_iss_model(source, isa_name="RV32I")
    generated_c = generate_rv32i_c_iss(model)
    harness_c = _c_harness()

    assert "for (uint32_t step = 0; step < max_steps; ++step)" in generated_c
    assert "switch (instr &" in generated_c
    assert "return rv32i_run(state, 1);" in generated_c
    assert "if (rv32i_step(state))" not in generated_c

    c_path = tmp_path / "rv32i_iss_e2e.c"
    exe_path = tmp_path / "rv32i_iss_e2e"
    c_path.write_text(generated_c + "\n" + harness_c)

    compile_run = subprocess.run(
        [cc, "-std=c99", "-Wall", "-Wextra", str(c_path), "-o", str(exe_path)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert compile_run.returncode == 0, compile_run.stderr

    run = subprocess.run([str(exe_path)], capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stdout + run.stderr


def _c_harness() -> str:
    """Return the C program that instantiates and checks the generated ISS."""

    return r'''
static void load_program(uint8_t *memory, const uint32_t *program, uint32_t words) {
    for (uint32_t i = 0; i < words; ++i) {
        memory[i * 4u + 0u] = (uint8_t)program[i];
        memory[i * 4u + 1u] = (uint8_t)(program[i] >> 8);
        memory[i * 4u + 2u] = (uint8_t)(program[i] >> 16);
        memory[i * 4u + 3u] = (uint8_t)(program[i] >> 24);
    }
}

static int run_arith_branch_binary(void) {
    uint8_t memory[256] = {0};
    const uint32_t program[] = {
        0x00500093u, /* addi x1, x0, 5 */
        0x00700113u, /* addi x2, x0, 7 */
        0x002081b3u, /* add  x3, x1, x2 */
        0x00218463u, /* beq  x3, x2, +8, not taken */
        0x00118213u, /* addi x4, x3, 1 */
        0x00420463u, /* beq  x4, x4, +8, taken */
        0x06300213u, /* addi x4, x0, 99, skipped */
        0x00000073u, /* ecall */
    };
    rv32i_state cpu;
    rv32i_init(&cpu, memory, sizeof(memory));
    load_program(memory, program, (uint32_t)(sizeof(program) / sizeof(program[0])));
    if (!rv32i_run(&cpu, 64)) return 10;
    if (cpu.trap_cause != 11u) return 11;
    if (cpu.X[3] != 12u) return 12;
    if (cpu.X[4] != 13u) return 13;
    if (cpu.X[0] != 0u) return 14;
    return 0;
}

static int run_memory_binary(void) {
    uint8_t memory[256] = {0};
    const uint32_t program[] = {
        0x04000093u, /* addi x1, x0, 64 */
        0x02a00113u, /* addi x2, x0, 42 */
        0x0020a023u, /* sw   x2, 0(x1) */
        0x0000a183u, /* lw   x3, 0(x1) */
        0x00000073u, /* ecall */
    };
    rv32i_state cpu;
    rv32i_init(&cpu, memory, sizeof(memory));
    load_program(memory, program, (uint32_t)(sizeof(program) / sizeof(program[0])));
    if (!rv32i_run(&cpu, 64)) return 20;
    if (cpu.trap_cause != 11u) return 21;
    if (cpu.X[3] != 42u) return 22;
    if (memory[64] != 42u || memory[65] != 0u || memory[66] != 0u || memory[67] != 0u) return 23;
    return 0;
}

static int run_illegal_binary(void) {
    uint8_t memory[256] = {0};
    const uint32_t program[] = {
        0xffffffffu, /* illegal base-RV32I opcode */
    };
    rv32i_state cpu;
    rv32i_init(&cpu, memory, sizeof(memory));
    load_program(memory, program, (uint32_t)(sizeof(program) / sizeof(program[0])));
    if (!rv32i_run(&cpu, 4)) return 30;
    if (cpu.trap_cause != 2u) return 31;
    if (cpu.illegal_instruction != 0xffffffffu) return 32;
    if (cpu.PC != 0u) return 33;
    return 0;
}

int main(void) {
    int rc = run_arith_branch_binary();
    if (rc != 0) return rc;
    rc = run_memory_binary();
    if (rc != 0) return rc;
    return run_illegal_binary();
}
'''
