#include <stdint.h>
#include <stddef.h>
#include <string.h>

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

void rv32i_init(rv32i_state *state, uint8_t *memory, uint32_t memory_size) {
    memset(state, 0, sizeof(*state));
    state->MEM = memory;
    state->MEM_SIZE = memory_size;
    state->PRIV = 3;
}

static uint32_t rv32i_sign_extend(uint32_t value, unsigned bits) {
    uint32_t mask = 1u << (bits - 1u);
    return (value ^ mask) - mask;
}

static void rv32i_raise(rv32i_state *state, uint32_t cause) {
    state->trap = 1;
    state->trap_cause = cause;
}

static void rv32i_write_reg(rv32i_state *state, uint32_t rd, uint32_t value) {
    if ((rd & 31u) != 0) state->X[rd & 31u] = value;
}

static uint32_t rv32i_load_u8(rv32i_state *state, uint32_t addr) {
    if (addr >= state->MEM_SIZE) {
        rv32i_raise(state, 5);
        return 0;
    }
    return state->MEM[addr];
}

static uint32_t rv32i_load_u16(rv32i_state *state, uint32_t addr) {
    if (addr + 1u >= state->MEM_SIZE) {
        rv32i_raise(state, 5);
        return 0;
    }
    return (uint32_t)state->MEM[addr] | ((uint32_t)state->MEM[addr + 1u] << 8);
}

static uint32_t rv32i_load_u32(rv32i_state *state, uint32_t addr) {
    if (addr + 3u >= state->MEM_SIZE) {
        rv32i_raise(state, 5);
        return 0;
    }
    return (uint32_t)state->MEM[addr] | ((uint32_t)state->MEM[addr + 1u] << 8) |
           ((uint32_t)state->MEM[addr + 2u] << 16) | ((uint32_t)state->MEM[addr + 3u] << 24);
}

static void rv32i_store_u8(rv32i_state *state, uint32_t addr, uint32_t value) {
    if (addr >= state->MEM_SIZE) {
        rv32i_raise(state, 7);
        return;
    }
    state->MEM[addr] = (uint8_t)value;
}

static void rv32i_store_u16(rv32i_state *state, uint32_t addr, uint32_t value) {
    if (addr + 1u >= state->MEM_SIZE) {
        rv32i_raise(state, 7);
        return;
    }
    state->MEM[addr] = (uint8_t)value;
    state->MEM[addr + 1u] = (uint8_t)(value >> 8);
}

static void rv32i_store_u32(rv32i_state *state, uint32_t addr, uint32_t value) {
    if (addr + 3u >= state->MEM_SIZE) {
        rv32i_raise(state, 7);
        return;
    }
    state->MEM[addr] = (uint8_t)value;
    state->MEM[addr + 1u] = (uint8_t)(value >> 8);
    state->MEM[addr + 2u] = (uint8_t)(value >> 16);
    state->MEM[addr + 3u] = (uint8_t)(value >> 24);
}

int rv32i_run(rv32i_state *state, uint32_t max_steps) {
    for (uint32_t step = 0; step < max_steps; ++step) {
        if (state->trap) return 1;
        uint32_t instr = rv32i_load_u32(state, state->PC);
        if (state->trap) return 1;
        uint32_t next_pc = state->PC + 4u;
        int pc_written = 0;
        int matched = 0;

        switch (instr & 0x0000007cu) {
        case 0x00000000u:
            switch (instr & 0x00007000u) {
            case 0x00000000u:
                if ((instr & 0x0000707fu) == 0x00000003u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    uint32_t value = rv32i_load_u8(state, addr);
                    if (!state->trap) rv32i_write_reg(state, rd, rv32i_sign_extend(value, 8));
                }
                break;
            case 0x00001000u:
                if ((instr & 0x0000707fu) == 0x00001003u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    uint32_t value = rv32i_load_u16(state, addr);
                    if (!state->trap) rv32i_write_reg(state, rd, rv32i_sign_extend(value, 16));
                }
                break;
            case 0x00002000u:
                if ((instr & 0x0000707fu) == 0x00002003u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    uint32_t value = rv32i_load_u32(state, addr);
                    if (!state->trap) rv32i_write_reg(state, rd, value);
                }
                break;
            case 0x00004000u:
                if ((instr & 0x0000707fu) == 0x00004003u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    uint32_t value = rv32i_load_u8(state, addr);
                    if (!state->trap) rv32i_write_reg(state, rd, value);
                }
                break;
            case 0x00005000u:
                if ((instr & 0x0000707fu) == 0x00005003u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    uint32_t value = rv32i_load_u16(state, addr);
                    if (!state->trap) rv32i_write_reg(state, rd, value);
                }
                break;
            default:
                break;
            }
            break;
        case 0x0000000cu:
            if ((instr & 0x0000707fu) == 0x0000000fu) {
                matched = 1;
                uint32_t fm = ((instr >> 28u) & 0xfu);
                uint32_t pred = ((instr >> 24u) & 0xfu);
                uint32_t succ = ((instr >> 20u) & 0xfu);
                uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                uint32_t rd = ((instr >> 7u) & 0x1fu);
                state->FENCE[0] = (pred << 4u) | succ;
            }
            break;
        case 0x00000010u:
            switch (instr & 0x00007000u) {
            case 0x00000000u:
                if ((instr & 0x0000707fu) == 0x00000013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12));
                }
                break;
            case 0x00001000u:
                if ((instr & 0xfe00707fu) == 0x00001013u) {
                    matched = 1;
                    uint32_t shamt = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] << (shamt & 31u));
                }
                break;
            case 0x00002000u:
                if ((instr & 0x0000707fu) == 0x00002013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, ((int32_t)state->X[rs1 & 31u] < (int32_t)rv32i_sign_extend(imm, 12)) ? 1u : 0u);
                }
                break;
            case 0x00003000u:
                if ((instr & 0x0000707fu) == 0x00003013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, (state->X[rs1 & 31u] < rv32i_sign_extend(imm, 12)) ? 1u : 0u);
                }
                break;
            case 0x00004000u:
                if ((instr & 0x0000707fu) == 0x00004013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] ^ rv32i_sign_extend(imm, 12));
                }
                break;
            case 0x00005000u:
                switch (instr & 0x40000000u) {
                case 0x00000000u:
                    if ((instr & 0xfe00707fu) == 0x00005013u) {
                        matched = 1;
                        uint32_t shamt = ((instr >> 20u) & 0x1fu);
                        uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                        uint32_t rd = ((instr >> 7u) & 0x1fu);
                        rv32i_write_reg(state, rd, state->X[rs1 & 31u] >> (shamt & 31u));
                    }
                    break;
                case 0x40000000u:
                    if ((instr & 0xfe00707fu) == 0x40005013u) {
                        matched = 1;
                        uint32_t shamt = ((instr >> 20u) & 0x1fu);
                        uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                        uint32_t rd = ((instr >> 7u) & 0x1fu);
                        rv32i_write_reg(state, rd, (uint32_t)((int32_t)state->X[rs1 & 31u] >> (shamt & 31u)));
                    }
                    break;
                default:
                    break;
                }
                break;
            case 0x00006000u:
                if ((instr & 0x0000707fu) == 0x00006013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] | rv32i_sign_extend(imm, 12));
                }
                break;
            case 0x00007000u:
                if ((instr & 0x0000707fu) == 0x00007013u) {
                    matched = 1;
                    uint32_t imm = ((instr >> 20u) & 0xfffu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] & rv32i_sign_extend(imm, 12));
                }
                break;
            default:
                break;
            }
            break;
        case 0x00000014u:
            if ((instr & 0x0000007fu) == 0x00000017u) {
                matched = 1;
                uint32_t imm = (((instr >> 12u) & 0xfffffu) << 12u);
                uint32_t rd = ((instr >> 7u) & 0x1fu);
                rv32i_write_reg(state, rd, state->PC + imm);
            }
            break;
        case 0x00000020u:
            switch (instr & 0x00003000u) {
            case 0x00000000u:
                if ((instr & 0x0000707fu) == 0x00000023u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 25u) & 0x7fu) << 5u) | ((instr >> 7u) & 0x1fu);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    rv32i_store_u8(state, addr, state->X[rs2 & 31u]);
                }
                break;
            case 0x00001000u:
                if ((instr & 0x0000707fu) == 0x00001023u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 25u) & 0x7fu) << 5u) | ((instr >> 7u) & 0x1fu);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    rv32i_store_u16(state, addr, state->X[rs2 & 31u]);
                }
                break;
            case 0x00002000u:
                if ((instr & 0x0000707fu) == 0x00002023u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 25u) & 0x7fu) << 5u) | ((instr >> 7u) & 0x1fu);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t addr = state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12);
                    rv32i_store_u32(state, addr, state->X[rs2 & 31u]);
                }
                break;
            default:
                break;
            }
            break;
        case 0x00000030u:
            switch (instr & 0x40007000u) {
            case 0x00000000u:
                if ((instr & 0xfe00707fu) == 0x00000033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] + state->X[rs2 & 31u]);
                }
                break;
            case 0x00001000u:
                if ((instr & 0xfe00707fu) == 0x00001033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] << (state->X[rs2 & 31u] & 31u));
                }
                break;
            case 0x00002000u:
                if ((instr & 0xfe00707fu) == 0x00002033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, ((int32_t)state->X[rs1 & 31u] < (int32_t)state->X[rs2 & 31u]) ? 1u : 0u);
                }
                break;
            case 0x00003000u:
                if ((instr & 0xfe00707fu) == 0x00003033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, (state->X[rs1 & 31u] < state->X[rs2 & 31u]) ? 1u : 0u);
                }
                break;
            case 0x00004000u:
                if ((instr & 0xfe00707fu) == 0x00004033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] ^ state->X[rs2 & 31u]);
                }
                break;
            case 0x00005000u:
                if ((instr & 0xfe00707fu) == 0x00005033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] >> (state->X[rs2 & 31u] & 31u));
                }
                break;
            case 0x00006000u:
                if ((instr & 0xfe00707fu) == 0x00006033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] | state->X[rs2 & 31u]);
                }
                break;
            case 0x00007000u:
                if ((instr & 0xfe00707fu) == 0x00007033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] & state->X[rs2 & 31u]);
                }
                break;
            case 0x40000000u:
                if ((instr & 0xfe00707fu) == 0x40000033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, state->X[rs1 & 31u] - state->X[rs2 & 31u]);
                }
                break;
            case 0x40005000u:
                if ((instr & 0xfe00707fu) == 0x40005033u) {
                    matched = 1;
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    uint32_t rd = ((instr >> 7u) & 0x1fu);
                    rv32i_write_reg(state, rd, (uint32_t)((int32_t)state->X[rs1 & 31u] >> (state->X[rs2 & 31u] & 31u)));
                }
                break;
            default:
                break;
            }
            break;
        case 0x00000034u:
            if ((instr & 0x0000007fu) == 0x00000037u) {
                matched = 1;
                uint32_t imm = (((instr >> 12u) & 0xfffffu) << 12u);
                uint32_t rd = ((instr >> 7u) & 0x1fu);
                rv32i_write_reg(state, rd, imm);
            }
            break;
        case 0x00000060u:
            switch (instr & 0x00007000u) {
            case 0x00000000u:
                if ((instr & 0x0000707fu) == 0x00000063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if (state->X[rs1 & 31u] == state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            case 0x00001000u:
                if ((instr & 0x0000707fu) == 0x00001063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if (state->X[rs1 & 31u] != state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            case 0x00004000u:
                if ((instr & 0x0000707fu) == 0x00004063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if ((int32_t)state->X[rs1 & 31u] < (int32_t)state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            case 0x00005000u:
                if ((instr & 0x0000707fu) == 0x00005063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if ((int32_t)state->X[rs1 & 31u] >= (int32_t)state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            case 0x00006000u:
                if ((instr & 0x0000707fu) == 0x00006063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if (state->X[rs1 & 31u] < state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            case 0x00007000u:
                if ((instr & 0x0000707fu) == 0x00007063u) {
                    matched = 1;
                    uint32_t imm = (((instr >> 31u) & 0x1u) << 12u) | (((instr >> 25u) & 0x3fu) << 5u) | (((instr >> 8u) & 0xfu) << 1u) | (((instr >> 7u) & 0x1u) << 11u);
                    uint32_t rs2 = ((instr >> 20u) & 0x1fu);
                    uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                    if (state->X[rs1 & 31u] >= state->X[rs2 & 31u]) {
                        uint32_t offset = rv32i_sign_extend(imm, 13);
                        if (offset & 3u) { rv32i_raise(state, 0); }
                        else {
                            state->PC = state->PC + offset;
                            pc_written = 1;
                        }
                    }
                }
                break;
            default:
                break;
            }
            break;
        case 0x00000064u:
            if ((instr & 0x0000707fu) == 0x00000067u) {
                matched = 1;
                uint32_t imm = ((instr >> 20u) & 0xfffu);
                uint32_t rs1 = ((instr >> 15u) & 0x1fu);
                uint32_t rd = ((instr >> 7u) & 0x1fu);
                uint32_t target = (state->X[rs1 & 31u] + rv32i_sign_extend(imm, 12)) & ~1u;
                if (target & 3u) { rv32i_raise(state, 0); }
                else {
                    rv32i_write_reg(state, rd, state->PC + 4u);
                    state->PC = target;
                    pc_written = 1;
                }
            }
            break;
        case 0x0000006cu:
            if ((instr & 0x0000007fu) == 0x0000006fu) {
                matched = 1;
                uint32_t imm = (((instr >> 31u) & 0x1u) << 20u) | (((instr >> 21u) & 0x3ffu) << 1u) | (((instr >> 20u) & 0x1u) << 11u) | (((instr >> 12u) & 0xffu) << 12u);
                uint32_t rd = ((instr >> 7u) & 0x1fu);
                uint32_t offset = rv32i_sign_extend(imm, 21);
                if (offset & 3u) { rv32i_raise(state, 0); }
                else {
                    rv32i_write_reg(state, rd, state->PC + 4u);
                    state->PC = state->PC + offset;
                    pc_written = 1;
                }
            }
            break;
        case 0x00000070u:
            switch (instr & 0x30700000u) {
            case 0x00000000u:
                if ((instr & 0xffffffffu) == 0x00000073u) {
                    matched = 1;
                    rv32i_raise(state, 11);
                }
                break;
            case 0x00100000u:
                if ((instr & 0xffffffffu) == 0x00100073u) {
                    matched = 1;
                    rv32i_raise(state, 3);
                }
                break;
            case 0x10500000u:
                if ((instr & 0xffffffffu) == 0x10500073u) {
                    matched = 1;
                    /* wait-for-interrupt is a no-op in the test ISS environment. */
                }
                break;
            case 0x30200000u:
                if ((instr & 0xffffffffu) == 0x30200073u) {
                    matched = 1;
                    rv32i_raise(state, 2);
                }
                break;
            default:
                break;
            }
            break;
        default:
            break;
        }

        if (!matched) {
            state->illegal_instruction = instr;
            rv32i_raise(state, 2);
        }

        state->X[0] = 0;
        if (!state->trap && !pc_written) state->PC = next_pc;
        if (state->trap) return 1;
    }
    return state->trap ? 1 : 0;
}

int rv32i_step(rv32i_state *state) {
    return rv32i_run(state, 1);
}

