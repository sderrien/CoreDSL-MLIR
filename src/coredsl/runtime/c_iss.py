"""Generate a C-callable RV32I ISS from a typed CoreDSL model.

Role:
Turn the `IssModel` extracted from the CoreDSL RV32I description into C source
that can be compiled and instantiated by a normal C harness.  The generated C
contains architectural state, instruction fetch, mask/match decode, field
extraction, and executable RV32I behavior for the base integer instructions used
by OpenHLS end-to-end tests.

Goal:
Exercise the CoreDSL ISA model through a real compiled boundary without parsing
printed CoreDSL, MLIR, or LLVM text.  Decode information comes from typed
`InstructionSpec` objects.  The semantic emitter is intentionally strict: it
supports the RV32I base instruction names and required fields, and raises
`CoreDSLLoweringError` if the model contains an unexpected instruction shape.
"""

from __future__ import annotations

from collections.abc import Iterable, Sequence

from coredsl.model.iss_model import FieldSpec, InstructionSpec, IssModel
from coredsl.lowering.semantic import CoreDSLLoweringError


RV32I_INSTRUCTIONS = frozenset(
    {
        "LUI",
        "AUIPC",
        "JAL",
        "JALR",
        "BEQ",
        "BNE",
        "BLT",
        "BGE",
        "BLTU",
        "BGEU",
        "LB",
        "LH",
        "LW",
        "LBU",
        "LHU",
        "SB",
        "SH",
        "SW",
        "ADDI",
        "SLTI",
        "SLTIU",
        "XORI",
        "ORI",
        "ANDI",
        "SLLI",
        "SRLI",
        "SRAI",
        "ADD",
        "SUB",
        "SLL",
        "SLT",
        "SLTU",
        "XOR",
        "SRL",
        "SRA",
        "OR",
        "AND",
        "FENCE",
        "ECALL",
        "EBREAK",
        "MRET",
        "WFI",
    }
)

SIMD128_INSTRUCTIONS = frozenset(
    {"VADD8", "VADD16", "VADD32", "VMUL8", "VMUL16", "VMUL32", "VSHUFFLE", "VAMSK8", "VAMSK16", "VAMSK32", "VLOAD", "VSTORE"}
)


def generate_rv32i_c_iss(model: IssModel, *, prefix: str = "rv32i") -> str:
    """Generate standalone C source for one RV32I ISS model.

    The C ABI is small by design: users allocate a memory buffer, call
    `<prefix>_init`, and then call `<prefix>_run` or `<prefix>_step`.  Program
    bytes live in the same memory as data so a C harness can instantiate the ISS
    and run hand-encoded or toolchain-produced RV32I binaries.
    """

    _validate_rv32i_model(model)
    lines: list[str] = []
    lines.extend(_c_prelude(prefix, simd128=bool({spec.instruction.name for spec in model.instructions} & SIMD128_INSTRUCTIONS)))
    lines.extend(_c_run(prefix, model))
    lines.extend(_c_step(prefix))
    return "\n".join(lines) + "\n"


def _validate_rv32i_model(model: IssModel) -> None:
    """Reject models that do not match the supported RV32I base ISA shape."""

    simd128 = bool({spec.instruction.name for spec in model.instructions} & SIMD128_INSTRUCTIONS)
    if model.isa.name != "RV32I" and not simd128:
        raise CoreDSLLoweringError(f"C ISS generation currently supports RV32I or an RV32I SIMD128 extension, got '{model.isa.name}'")
    if model.instruction_width != 32:
        raise CoreDSLLoweringError(f"RV32I C ISS requires 32-bit instructions, got {model.instruction_width}")
    state_names = {state.name for state in model.state}
    for required in ("X", "PC", "MEM") + (("V",) if simd128 else ()):
        if required not in state_names:
            raise CoreDSLLoweringError(f"RV32I C ISS model is missing architectural state '{required}'")
    instruction_names = {instruction.instruction.name for instruction in model.instructions}
    unsupported = sorted(instruction_names - RV32I_INSTRUCTIONS - SIMD128_INSTRUCTIONS)
    if unsupported:
        raise CoreDSLLoweringError(f"RV32I C ISS does not support instructions: {', '.join(unsupported)}")
    _validate_instruction_fields(model.instructions)


def _validate_instruction_fields(instructions: Iterable[InstructionSpec]) -> None:
    """Ensure every instruction supplies the fields used by its C semantic block."""

    required_fields = {
        "LUI": {"imm", "rd"},
        "AUIPC": {"imm", "rd"},
        "JAL": {"imm", "rd"},
        "JALR": {"imm", "rs1", "rd"},
        "BEQ": {"imm", "rs1", "rs2"},
        "BNE": {"imm", "rs1", "rs2"},
        "BLT": {"imm", "rs1", "rs2"},
        "BGE": {"imm", "rs1", "rs2"},
        "BLTU": {"imm", "rs1", "rs2"},
        "BGEU": {"imm", "rs1", "rs2"},
        "LB": {"imm", "rs1", "rd"},
        "LH": {"imm", "rs1", "rd"},
        "LW": {"imm", "rs1", "rd"},
        "LBU": {"imm", "rs1", "rd"},
        "LHU": {"imm", "rs1", "rd"},
        "SB": {"imm", "rs1", "rs2"},
        "SH": {"imm", "rs1", "rs2"},
        "SW": {"imm", "rs1", "rs2"},
        "ADDI": {"imm", "rs1", "rd"},
        "SLTI": {"imm", "rs1", "rd"},
        "SLTIU": {"imm", "rs1", "rd"},
        "XORI": {"imm", "rs1", "rd"},
        "ORI": {"imm", "rs1", "rd"},
        "ANDI": {"imm", "rs1", "rd"},
        "SLLI": {"shamt", "rs1", "rd"},
        "SRLI": {"shamt", "rs1", "rd"},
        "SRAI": {"shamt", "rs1", "rd"},
        "ADD": {"rs1", "rs2", "rd"},
        "SUB": {"rs1", "rs2", "rd"},
        "SLL": {"rs1", "rs2", "rd"},
        "SLT": {"rs1", "rs2", "rd"},
        "SLTU": {"rs1", "rs2", "rd"},
        "XOR": {"rs1", "rs2", "rd"},
        "SRL": {"rs1", "rs2", "rd"},
        "SRA": {"rs1", "rs2", "rd"},
        "OR": {"rs1", "rs2", "rd"},
        "AND": {"rs1", "rs2", "rd"},
        "FENCE": {"pred", "succ"},
        "ECALL": set(),
        "EBREAK": set(),
        "MRET": set(),
        "WFI": set(),
        "VADD8": {"vd", "vs1", "vs2"},
        "VADD16": {"vd", "vs1", "vs2"},
        "VADD32": {"vd", "vs1", "vs2"},
        "VMUL8": {"vd", "vs1", "vs2"},
        "VMUL16": {"vd", "vs1", "vs2"},
        "VMUL32": {"vd", "vs1", "vs2"},
        "VSHUFFLE": {"vd", "vs1", "vs2", "imm"},
        "VAMSK8": {"rd", "vs1"},
        "VAMSK16": {"rd", "vs1"},
        "VAMSK32": {"rd", "vs1"},
        "VLOAD": {"vd", "rs1", "imm"},
        "VSTORE": {"vs2", "rs1", "imm"},
    }
    for instruction in instructions:
        name = instruction.instruction.name
        available = {field.name for field in instruction.encoding.fields}
        missing = sorted(required_fields[name] - available)
        if missing:
            raise CoreDSLLoweringError(f"instruction '{name}' is missing fields: {', '.join(missing)}")


def _c_prelude(prefix: str, *, simd128: bool = False) -> list[str]:
    """Emit C declarations and helpers shared by `step` and `run`."""

    state_guard = f"{_c_macro_part(prefix)}_ISS_STATE_DEFINED"
    return [
        "#include <stdint.h>",
        "#include <stddef.h>",
        "#include <string.h>",
        "",
        f"#ifndef {state_guard}",
        f"#define {state_guard}",
        f"typedef struct {prefix}_state {{",
        "    uint32_t X[32];",
        *( ["    uint8_t V[32][16];"] if simd128 else [] ),
        "    uint32_t PC;",
        "    uint8_t *MEM;",
        "    uint32_t MEM_SIZE;",
        "    uint32_t FENCE[8];",
        "    uint32_t DPC;",
        "    uint8_t PRIV;",
        "    uint8_t trap;",
        "    uint32_t trap_cause;",
        "    uint32_t illegal_instruction;",
        f"}} {prefix}_state;",
        "#endif",
        "",
        f"void {prefix}_init({prefix}_state *state, uint8_t *memory, uint32_t memory_size) {{",
        "    memset(state, 0, sizeof(*state));",
        "    state->MEM = memory;",
        "    state->MEM_SIZE = memory_size;",
        "    state->PRIV = 3;",
        "}",
        "",
        f"static uint32_t {prefix}_sign_extend(uint32_t value, unsigned bits) {{",
        "    uint32_t mask = 1u << (bits - 1u);",
        "    return (value ^ mask) - mask;",
        "}",
        "",
        f"static void {prefix}_raise({prefix}_state *state, uint32_t cause) {{",
        "    state->trap = 1;",
        "    state->trap_cause = cause;",
        "}",
        "",
        f"static void {prefix}_write_reg({prefix}_state *state, uint32_t rd, uint32_t value) {{",
        "    if ((rd & 31u) != 0) state->X[rd & 31u] = value;",
        "}",
        "",
        f"static uint32_t {prefix}_load_u8({prefix}_state *state, uint32_t addr) {{",
        "    if (addr >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 5);",
        "        return 0;",
        "    }",
        "    return state->MEM[addr];",
        "}",
        "",
        f"static uint32_t {prefix}_load_u16({prefix}_state *state, uint32_t addr) {{",
        "    if (addr + 1u >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 5);",
        "        return 0;",
        "    }",
        "    return (uint32_t)state->MEM[addr] | ((uint32_t)state->MEM[addr + 1u] << 8);",
        "}",
        "",
        f"static uint32_t {prefix}_load_u32({prefix}_state *state, uint32_t addr) {{",
        "    if (addr + 3u >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 5);",
        "        return 0;",
        "    }",
        "    return (uint32_t)state->MEM[addr] | ((uint32_t)state->MEM[addr + 1u] << 8) |",
        "           ((uint32_t)state->MEM[addr + 2u] << 16) | ((uint32_t)state->MEM[addr + 3u] << 24);",
        "}",
        "",
        f"static void {prefix}_store_u8({prefix}_state *state, uint32_t addr, uint32_t value) {{",
        "    if (addr >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 7);",
        "        return;",
        "    }",
        "    state->MEM[addr] = (uint8_t)value;",
        "}",
        "",
        f"static void {prefix}_store_u16({prefix}_state *state, uint32_t addr, uint32_t value) {{",
        "    if (addr + 1u >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 7);",
        "        return;",
        "    }",
        "    state->MEM[addr] = (uint8_t)value;",
        "    state->MEM[addr + 1u] = (uint8_t)(value >> 8);",
        "}",
        "",
        f"static void {prefix}_store_u32({prefix}_state *state, uint32_t addr, uint32_t value) {{",
        "    if (addr + 3u >= state->MEM_SIZE) {",
        f"        {prefix}_raise(state, 7);",
        "        return;",
        "    }",
        "    state->MEM[addr] = (uint8_t)value;",
        "    state->MEM[addr + 1u] = (uint8_t)(value >> 8);",
        "    state->MEM[addr + 2u] = (uint8_t)(value >> 16);",
        "    state->MEM[addr + 3u] = (uint8_t)(value >> 24);",
        "}",
        "",
    ]


def _c_macro_part(value: str) -> str:
    """Return a conservative uppercase C macro component."""

    return "_".join("".join(char.upper() if char.isalnum() else "_" for char in value).split("_")) or "RV32I"


def _c_step(prefix: str) -> list[str]:
    """Emit a one-cycle compatibility wrapper around the global run loop.

    Role:
    Preserve the generated simulator ABI for callers that want to execute exactly
    one instruction at a time.

    Goal:
    Keep the real fetch/decode/execute implementation in the global simulation
    loop emitted by `_c_run`, avoiding a per-cycle call from `run` to `step`.
    """

    return [
        f"int {prefix}_step({prefix}_state *state) {{",
        f"    return {prefix}_run(state, 1);",
        "}",
        "",
    ]


def _c_step_body(prefix: str, model: IssModel, *, indent: int) -> list[str]:
    """Emit one inlined simulator-cycle body at the requested indentation.

    Role:
    Materialize the fetch, typed switch decode, instruction semantics, and PC/trap
    bookkeeping used inside the global C simulation loop.

    Goal:
    Share one implementation between the run loop body and any future generated
    loop forms while keeping decode miss as a post-switch `matched` check.
    """

    space = " " * indent
    lines = [
        f"{space}if (state->trap) return 1;",
        f"{space}uint32_t instr = {prefix}_load_u32(state, state->PC);",
        f"{space}if (state->trap) return 1;",
        f"{space}uint32_t next_pc = state->PC + 4u;",
        f"{space}int pc_written = 0;",
        f"{space}int matched = 0;",
        "",
    ]
    lines.extend(_decode_switch(prefix, model.instructions, model.instruction_width, indent=indent))
    lines.extend(
        [
            "",
            f"{space}if (!matched) {{",
            f"{space}    state->illegal_instruction = instr;",
            f"{space}    {prefix}_raise(state, 2);",
            f"{space}}}",
            "",
            f"{space}state->X[0] = 0;",
            f"{space}if (!state->trap && !pc_written) state->PC = next_pc;",
        ]
    )
    return lines


def _decode_switch(prefix: str, instructions: Sequence[InstructionSpec], instruction_width: int, *, indent: int) -> list[str]:
    """Emit a typed recursive C switch tree for instruction decode.

    Role:
    Turn typed CoreDSL mask/match encodings into nested `switch (instr & mask)`
    dispatch code for the generated C simulator, while preserving one exact
    mask/match guard at every semantic leaf.

    Goal:
    Make simulator decode a single-loop switch-case pattern without treating a
    non-selected instruction body as a trap.  Decode miss is represented solely by
    the post-dispatch `matched` flag check in the generated simulator-cycle body.
    """

    switch_mask = _select_decode_switch_mask(instructions, instruction_width)
    if switch_mask is None:
        return _decode_if_chain(prefix, instructions, indent=indent)

    groups = _group_by_masked_match(instructions, switch_mask)
    space = " " * indent
    lines = [f"{space}switch (instr & 0x{switch_mask:08x}u) {{"]
    for key, group in sorted(groups.items()):
        lines.append(f"{space}case 0x{key:08x}u:")
        if len(group) == 1:
            lines.extend(_decode_leaf(prefix, group[0], indent=indent + 4))
        else:
            lines.extend(_decode_switch(prefix, tuple(group), instruction_width, indent=indent + 4))
        lines.append(f"{space}    break;")
    lines.extend(
        [
            f"{space}default:",
            f"{space}    break;",
            f"{space}}}",
        ]
    )
    return lines


def _select_decode_switch_mask(instructions: Sequence[InstructionSpec], instruction_width: int) -> int | None:
    """Choose fixed encoding bits that split the current decode group.

    Role:
    Find bits that are fixed in every candidate instruction and have at least two
    different values across those candidates.  Such bits are safe to use in a C
    `switch` expression because each instruction maps to exactly one case.

    Goal:
    Build an opcode/funct-style decision tree from typed mask/match data without
    hardcoding RV32I field names or parsing instruction encoding text.
    """

    if len(instructions) < 2:
        return None
    all_bits = (1 << instruction_width) - 1
    common_fixed_mask = all_bits
    for instruction in instructions:
        common_fixed_mask &= instruction.encoding.mask

    varying_mask = 0
    bit = 1
    while bit <= all_bits:
        if common_fixed_mask & bit:
            values = {instruction.encoding.match & bit for instruction in instructions}
            if len(values) > 1:
                varying_mask |= bit
        bit <<= 1
    if varying_mask == 0:
        return None
    groups = _group_by_masked_match(instructions, varying_mask)
    if len(groups) <= 1:
        return None
    return varying_mask


def _group_by_masked_match(instructions: Sequence[InstructionSpec], mask: int) -> dict[int, list[InstructionSpec]]:
    """Group instruction specs by one typed switch-key mask."""

    groups: dict[int, list[InstructionSpec]] = {}
    for instruction in instructions:
        groups.setdefault(instruction.encoding.match & mask, []).append(instruction)
    return groups


def _decode_if_chain(prefix: str, instructions: Sequence[InstructionSpec], *, indent: int) -> list[str]:
    """Emit an exact-match fallback chain for groups a switch mask cannot split.

    Role:
    Preserve correctness for unusual encodings where no bit is fixed across every
    candidate in the current decode group.

    Goal:
    Keep the simulator strict and complete without inventing a fallback that skips
    instructions or changes illegal-op behavior.
    """

    space = " " * indent
    lines: list[str] = []
    for index, instruction in enumerate(instructions):
        keyword = "if" if index == 0 else "else if"
        lines.append(
            f"{space}{keyword} ((instr & 0x{instruction.encoding.mask:08x}u) == 0x{instruction.encoding.match:08x}u) {{"
        )
        lines.extend(_decode_leaf_body(prefix, instruction, indent=indent + 4))
        lines.append(f"{space}}}")
    return lines


def _decode_leaf(prefix: str, instruction: InstructionSpec, *, indent: int) -> list[str]:
    """Emit one exact instruction case inside the switch tree."""

    space = " " * indent
    lines = [
        f"{space}if ((instr & 0x{instruction.encoding.mask:08x}u) == 0x{instruction.encoding.match:08x}u) {{"
    ]
    lines.extend(_decode_leaf_body(prefix, instruction, indent=indent + 4))
    lines.append(f"{space}}}")
    return lines


def _decode_leaf_body(prefix: str, instruction: InstructionSpec, *, indent: int) -> list[str]:
    """Emit field extraction and semantics for one matched instruction.

    Role:
    Centralize the body shared by switch leaves and exact-match fallback leaves.

    Goal:
    Set `matched` before executing semantics so traps raised by a legal instruction
    are distinguished from decode-miss illegal-instruction traps.
    """

    space = " " * indent
    lines = [f"{space}matched = 1;"]
    for field in instruction.encoding.fields:
        lines.append(f"{space}uint32_t {field.name} = {_field_extract_expr(field)};")
    lines.extend(_reindent_semantics(_instruction_semantics(prefix, instruction.instruction.name), indent=indent))
    return lines


def _reindent_semantics(lines: Sequence[str], *, indent: int) -> list[str]:
    """Move existing semantic templates under the requested C block indent."""

    space = " " * indent
    base = "        "
    out: list[str] = []
    for line in lines:
        out.append(space + (line[len(base) :] if line.startswith(base) else line.lstrip()))
    return out


def _field_extract_expr(field: FieldSpec) -> str:
    """Return a C expression assembling one typed logical instruction field."""

    pieces = []
    for segment in field.segments:
        mask = (1 << segment.width) - 1
        piece = f"((instr >> {segment.instr_low}u) & 0x{mask:x}u)"
        if segment.logical_low:
            piece = f"({piece} << {segment.logical_low}u)"
        pieces.append(piece)
    return " | ".join(pieces) if pieces else "0u"


def _instruction_semantics(prefix: str, name: str) -> list[str]:
    """Emit the C statements implementing one supported RV32I instruction."""

    if name in SIMD128_INSTRUCTIONS:
        return _simd128_semantics(prefix, name)

    sx12 = f"{prefix}_sign_extend(imm, 12)"
    sx13 = f"{prefix}_sign_extend(imm, 13)"
    sx21 = f"{prefix}_sign_extend(imm, 21)"
    semantic_lines = {
        "LUI": [f"        {prefix}_write_reg(state, rd, imm);"],
        "AUIPC": [f"        {prefix}_write_reg(state, rd, state->PC + imm);"],
        "JAL": [
            f"        uint32_t offset = {sx21};",
            f"        if (offset & 3u) {{ {prefix}_raise(state, 0); }}",
            "        else {",
            f"            {prefix}_write_reg(state, rd, state->PC + 4u);",
            "            state->PC = state->PC + offset;",
            "            pc_written = 1;",
            "        }",
        ],
        "JALR": [
            f"        uint32_t target = (state->X[rs1 & 31u] + {sx12}) & ~1u;",
            f"        if (target & 3u) {{ {prefix}_raise(state, 0); }}",
            "        else {",
            f"            {prefix}_write_reg(state, rd, state->PC + 4u);",
            "            state->PC = target;",
            "            pc_written = 1;",
            "        }",
        ],
        "BEQ": _branch(prefix, "state->X[rs1 & 31u] == state->X[rs2 & 31u]"),
        "BNE": _branch(prefix, "state->X[rs1 & 31u] != state->X[rs2 & 31u]"),
        "BLT": _branch(prefix, "(int32_t)state->X[rs1 & 31u] < (int32_t)state->X[rs2 & 31u]"),
        "BGE": _branch(prefix, "(int32_t)state->X[rs1 & 31u] >= (int32_t)state->X[rs2 & 31u]"),
        "BLTU": _branch(prefix, "state->X[rs1 & 31u] < state->X[rs2 & 31u]"),
        "BGEU": _branch(prefix, "state->X[rs1 & 31u] >= state->X[rs2 & 31u]"),
        "LB": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        uint32_t value = {prefix}_load_u8(state, addr);",
            f"        if (!state->trap) {prefix}_write_reg(state, rd, {prefix}_sign_extend(value, 8));",
        ],
        "LH": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        uint32_t value = {prefix}_load_u16(state, addr);",
            f"        if (!state->trap) {prefix}_write_reg(state, rd, {prefix}_sign_extend(value, 16));",
        ],
        "LW": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        uint32_t value = {prefix}_load_u32(state, addr);",
            f"        if (!state->trap) {prefix}_write_reg(state, rd, value);",
        ],
        "LBU": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        uint32_t value = {prefix}_load_u8(state, addr);",
            f"        if (!state->trap) {prefix}_write_reg(state, rd, value);",
        ],
        "LHU": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        uint32_t value = {prefix}_load_u16(state, addr);",
            f"        if (!state->trap) {prefix}_write_reg(state, rd, value);",
        ],
        "SB": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        {prefix}_store_u8(state, addr, state->X[rs2 & 31u]);",
        ],
        "SH": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        {prefix}_store_u16(state, addr, state->X[rs2 & 31u]);",
        ],
        "SW": [
            f"        uint32_t addr = state->X[rs1 & 31u] + {sx12};",
            f"        {prefix}_store_u32(state, addr, state->X[rs2 & 31u]);",
        ],
        "ADDI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] + {sx12});"],
        "SLTI": [f"        {prefix}_write_reg(state, rd, ((int32_t)state->X[rs1 & 31u] < (int32_t){sx12}) ? 1u : 0u);"],
        "SLTIU": [f"        {prefix}_write_reg(state, rd, (state->X[rs1 & 31u] < {sx12}) ? 1u : 0u);"],
        "XORI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] ^ {sx12});"],
        "ORI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] | {sx12});"],
        "ANDI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] & {sx12});"],
        "SLLI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] << (shamt & 31u));"],
        "SRLI": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] >> (shamt & 31u));"],
        "SRAI": [f"        {prefix}_write_reg(state, rd, (uint32_t)((int32_t)state->X[rs1 & 31u] >> (shamt & 31u)));"],
        "ADD": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] + state->X[rs2 & 31u]);"],
        "SUB": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] - state->X[rs2 & 31u]);"],
        "SLL": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] << (state->X[rs2 & 31u] & 31u));"],
        "SLT": [f"        {prefix}_write_reg(state, rd, ((int32_t)state->X[rs1 & 31u] < (int32_t)state->X[rs2 & 31u]) ? 1u : 0u);"],
        "SLTU": [f"        {prefix}_write_reg(state, rd, (state->X[rs1 & 31u] < state->X[rs2 & 31u]) ? 1u : 0u);"],
        "XOR": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] ^ state->X[rs2 & 31u]);"],
        "SRL": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] >> (state->X[rs2 & 31u] & 31u));"],
        "SRA": [f"        {prefix}_write_reg(state, rd, (uint32_t)((int32_t)state->X[rs1 & 31u] >> (state->X[rs2 & 31u] & 31u)));"],
        "OR": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] | state->X[rs2 & 31u]);"],
        "AND": [f"        {prefix}_write_reg(state, rd, state->X[rs1 & 31u] & state->X[rs2 & 31u]);"],
        "FENCE": ["        state->FENCE[0] = (pred << 4u) | succ;"],
        "ECALL": [f"        {prefix}_raise(state, 11);"],
        "EBREAK": [f"        {prefix}_raise(state, 3);"],
        "MRET": [f"        {prefix}_raise(state, 2);"],
        "WFI": ["        /* wait-for-interrupt is a no-op in the test ISS environment. */"],
    }
    return semantic_lines[name]


def _simd128_semantics(prefix: str, name: str) -> list[str]:
    """Emit byte-addressed semantics for the fixed 128-bit SIMD register file."""

    if name in {"VADD8", "VMUL8"}:
        operator = "+" if name == "VADD8" else "*"
        return [
            "        for (uint32_t lane = 0; lane < 16u; ++lane) {",
            f"            state->V[vd & 31u][lane] = (uint8_t)(state->V[vs1 & 31u][lane] {operator} state->V[vs2 & 31u][lane]);",
            "        }",
        ]
    if name in {"VADD16", "VMUL16"}:
        operator = "+" if name == "VADD16" else "*"
        return [
            "        for (uint32_t lane = 0; lane < 8u; ++lane) {",
            "            uint32_t byte = lane * 2u;",
            "            uint16_t lhs = (uint16_t)state->V[vs1 & 31u][byte] | ((uint16_t)state->V[vs1 & 31u][byte + 1u] << 8);",
            "            uint16_t rhs = (uint16_t)state->V[vs2 & 31u][byte] | ((uint16_t)state->V[vs2 & 31u][byte + 1u] << 8);",
            f"            uint16_t result = (uint16_t)(lhs {operator} rhs);",
            "            state->V[vd & 31u][byte] = (uint8_t)result;",
            "            state->V[vd & 31u][byte + 1u] = (uint8_t)(result >> 8);",
            "        }",
        ]
    if name in {"VADD32", "VMUL32"}:
        operator = "+" if name == "VADD32" else "*"
        return [
            "        for (uint32_t lane = 0; lane < 4u; ++lane) {",
            "            uint32_t byte = lane * 4u;",
            "            uint32_t lhs = (uint32_t)state->V[vs1 & 31u][byte] | ((uint32_t)state->V[vs1 & 31u][byte + 1u] << 8) | ((uint32_t)state->V[vs1 & 31u][byte + 2u] << 16) | ((uint32_t)state->V[vs1 & 31u][byte + 3u] << 24);",
            "            uint32_t rhs = (uint32_t)state->V[vs2 & 31u][byte] | ((uint32_t)state->V[vs2 & 31u][byte + 1u] << 8) | ((uint32_t)state->V[vs2 & 31u][byte + 2u] << 16) | ((uint32_t)state->V[vs2 & 31u][byte + 3u] << 24);",
            f"            uint32_t result = lhs {operator} rhs;",
            "            state->V[vd & 31u][byte] = (uint8_t)result;",
            "            state->V[vd & 31u][byte + 1u] = (uint8_t)(result >> 8);",
            "            state->V[vd & 31u][byte + 2u] = (uint8_t)(result >> 16);",
            "            state->V[vd & 31u][byte + 3u] = (uint8_t)(result >> 24);",
            "        }",
        ]
    if name == "VSHUFFLE":
        return [
            "        uint8_t shuffled[16];",
            "        for (uint32_t lane = 0; lane < 4u; ++lane) {",
            "            uint32_t source = lane < 2u ? (vs1 & 31u) : (vs2 & 31u);",
            "            uint32_t select = (imm >> (lane * 2u)) & 3u;",
            "            memcpy(shuffled + lane * 4u, state->V[source] + select * 4u, 4u);",
            "        }",
            "        memcpy(state->V[vd & 31u], shuffled, sizeof(shuffled));",
        ]
    if name in {"VAMSK8", "VAMSK16", "VAMSK32"}:
        width = {"VAMSK8": 1, "VAMSK16": 2, "VAMSK32": 4}[name]
        lanes = 16 // width
        sign_byte = width - 1
        return [
            "        uint32_t mask = 0;",
            f"        for (uint32_t lane = 0; lane < {lanes}u; ++lane) {{",
            f"            mask |= ((uint32_t)(state->V[vs1 & 31u][lane * {width}u + {sign_byte}u] >> 7) << lane);",
            "        }",
            f"        {prefix}_write_reg(state, rd, mask);",
        ]
    if name == "VLOAD":
        return [
            f"        uint32_t addr = state->X[rs1 & 31u] + {prefix}_sign_extend(imm, 12);",
            "        for (uint32_t byte = 0; byte < 16u; ++byte) state->V[vd & 31u][byte] = (uint8_t)" + f"{prefix}_load_u8(state, addr + byte);",
        ]
    if name == "VSTORE":
        return [
            f"        uint32_t addr = state->X[rs1 & 31u] + {prefix}_sign_extend(imm, 12);",
            "        for (uint32_t byte = 0; byte < 16u; ++byte) " + f"{prefix}_store_u8(state, addr + byte, state->V[vs2 & 31u][byte]);",
        ]
    raise AssertionError(f"unsupported SIMD128 instruction {name}")


def _branch(prefix: str, condition: str) -> list[str]:
    """Emit common RV32I branch behavior for one branch condition."""

    return [
        f"        if ({condition}) {{",
        f"            uint32_t offset = {prefix}_sign_extend(imm, 13);",
        f"            if (offset & 3u) {{ {prefix}_raise(state, 0); }}",
        "            else {",
        "                state->PC = state->PC + offset;",
        "                pc_written = 1;",
        "            }",
        "        }",
    ]


def _c_run(prefix: str, model: IssModel) -> list[str]:
    """Emit the global simulation loop with inlined decode/execute.

    Role:
    Generate the primary simulator entrypoint used by C harnesses to execute a
    bounded number of instructions.

    Goal:
    Keep the fetch/decode/execute cycle directly inside this loop so simulator
    execution is a single global loop plus typed switch-case decode, not a loop
    that calls a separate step function every iteration.
    """

    lines = [
        f"int {prefix}_run({prefix}_state *state, uint32_t max_steps) {{",
        "    for (uint32_t step = 0; step < max_steps; ++step) {",
    ]
    lines.extend(_c_step_body(prefix, model, indent=8))
    lines.extend(
        [
            "        if (state->trap) return 1;",
            "    }",
            "    return state->trap ? 1 : 0;",
            "}",
            "",
        ]
    )
    return lines


__all__ = ["generate_rv32i_c_iss"]
