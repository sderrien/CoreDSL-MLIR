from __future__ import annotations

from pathlib import Path
import shutil
import subprocess

import pytest

from coredsl.dialect import build_iss_model, generate_rv32i_llvm_iss
from coredsl.parser import parse_file_with_imports


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def test_generated_rv32i_llvm_iss_runs_c_harness_binaries(tmp_path: Path) -> None:
    """Compile generated LLVM IR and execute the RV32I ISS harness."""

    clang = shutil.which("clang")
    if clang is None:
        pytest.skip("no clang available for generated RV32I LLVM ISS test")

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    model = build_iss_model(source, isa_name="RV32I")
    generated_ll = generate_rv32i_llvm_iss(model)

    assert "%rv32i_state = type" in generated_ll
    assert "define i32 @rv32i_run" in generated_ll
    assert "define i32 @rv32i_step" in generated_ll
    assert "@rv32i_load_u32" in generated_ll

    ll_path = tmp_path / "rv32i_iss.ll"
    harness_path = tmp_path / "rv32i_iss_harness.c"
    exe_path = tmp_path / "rv32i_iss_e2e"
    ll_path.write_text(generated_ll, encoding="utf-8")
    harness_path.write_text(_c_harness(), encoding="utf-8")

    compile_run = subprocess.run(
        [clang, "-std=c99", "-Wall", "-Wextra", "-Wno-override-module", str(harness_path), str(ll_path), "-o", str(exe_path)],
        capture_output=True,
        text=True,
        check=False,
    )
    assert compile_run.returncode == 0, compile_run.stderr

    run = subprocess.run([str(exe_path)], capture_output=True, text=True, check=False)
    assert run.returncode == 0, run.stdout + run.stderr


def _c_harness() -> str:
    """Return a C harness matching the generated LLVM ISS ABI."""

    return r'''
#include <stdint.h>

typedef struct rv32i_state {
    uint32_t X[32];
    uint32_t PC;
    uint8_t *MEM;
    uint32_t MEM_SIZE;
    uint32_t FENCE[8];
    uint32_t DPC;
    uint8_t PRIV;
    uint8_t trap;
    uint32_t trap_cause;
    uint32_t illegal_instruction;
} rv32i_state;

void rv32i_init(rv32i_state *state, uint8_t *memory, uint32_t memory_size);
int rv32i_run(rv32i_state *state, uint32_t max_steps);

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
        0x00500093u,
        0x00700113u,
        0x002081b3u,
        0x00218463u,
        0x00118213u,
        0x00420463u,
        0x06300213u,
        0x00000073u,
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
        0x04000093u,
        0x02a00113u,
        0x0020a023u,
        0x0000a183u,
        0x00000073u,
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
    const uint32_t program[] = {0xffffffffu};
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
