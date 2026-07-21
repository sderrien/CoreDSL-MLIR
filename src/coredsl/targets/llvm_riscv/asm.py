"""xDSL flow for generating LLVM RISC-V assembler extension support.

Role:
Lower custom-opcode instruction encodings from a typed CoreDSL `IssModel` into
an inspectable xDSL module, then render that module as an LLVM TableGen fragment.

Goal:
Generate assembler and disassembler support for conventional R- and I-format
RISC-V custom instructions without recovering encodings from printed CoreDSL.
"""

from __future__ import annotations

import re
import shutil
import subprocess
import tempfile
from collections.abc import Sequence
from pathlib import Path

from xdsl.dialects.builtin import ArrayAttr, IntAttr, ModuleOp, StringAttr
from xdsl.ir import Block, Dialect, Region
from xdsl.irdl import IRDLOperation, irdl_op_definition, prop_def, region_def, traits_def
from xdsl.traits import NoTerminator

from coredsl.parser.ast import SourceFile

from coredsl.model.iss_model import FieldSpec, InstructionSpec, IssModel, build_iss_model
from coredsl.lowering.semantic import CoreDSLLoweringError


_CUSTOM_OPCODES = {0x0B: "OPC_CUSTOM_0", 0x2B: "OPC_CUSTOM_1", 0x5B: "OPC_CUSTOM_2", 0x7B: "OPC_CUSTOM_3"}
_IDENTIFIER_RE = re.compile(r"^[A-Za-z][A-Za-z0-9_]*$")


def _strings(values: Sequence[str]) -> ArrayAttr[StringAttr]:
    return ArrayAttr([StringAttr(value) for value in values])


@irdl_op_definition
class RISCVExtensionOp(IRDLOperation):
    """One LLVM RISC-V vendor extension generated from CoreDSL.

    Its body contains instruction records that are ready for deterministic
    TableGen rendering.  The op is deliberately descriptive rather than
    executable: LLVM TableGen remains the backend integration format.
    """

    name = "coredsl_llvm_riscv.extension"
    extension_name = prop_def(StringAttr)
    feature_name = prop_def(StringAttr)
    xlen = prop_def(IntAttr)
    body = region_def()
    traits = traits_def(NoTerminator())
    assembly_format = "`<` $extension_name `,` $feature_name `,` $xlen `>` $body attr-dict"

    def __init__(self, extension_name: str, feature_name: str, xlen: int, body: Region):
        super().__init__(properties={"extension_name": StringAttr(extension_name), "feature_name": StringAttr(feature_name), "xlen": IntAttr(xlen)}, regions=[body])


@irdl_op_definition
class RISCVInstructionOp(IRDLOperation):
    """One canonical R- or I-format custom RISC-V instruction description."""

    name = "coredsl_llvm_riscv.instruction"
    symbol = prop_def(StringAttr)
    mnemonic = prop_def(StringAttr)
    form = prop_def(StringAttr)
    opcode = prop_def(IntAttr)
    funct3 = prop_def(IntAttr)
    funct7 = prop_def(IntAttr)
    mask = prop_def(IntAttr)
    match = prop_def(IntAttr)
    operand_names = prop_def(ArrayAttr[StringAttr])
    assembly = prop_def(StringAttr)
    assembly_format = "`<` $symbol `,` $mnemonic `,` $form `,` $opcode `,` $funct3 `,` $funct7 `,` $mask `,` $match `,` $operand_names `,` $assembly `>` attr-dict"

    def __init__(self, *, symbol: str, mnemonic: str, form: str, opcode: int, funct3: int, funct7: int, mask: int, match: int, operands: Sequence[str], assembly: str):
        super().__init__(
            properties={
                "symbol": StringAttr(symbol),
                "mnemonic": StringAttr(mnemonic),
                "form": StringAttr(form),
                "opcode": IntAttr(opcode),
                "funct3": IntAttr(funct3),
                "funct7": IntAttr(funct7),
                "mask": IntAttr(mask),
                "match": IntAttr(match),
                "operand_names": _strings(operands),
                "assembly": StringAttr(assembly),
            }
        )


CoreDSLLVMRISCV = Dialect("coredsl_llvm_riscv", [RISCVExtensionOp, RISCVInstructionOp], [])


def lower_source_to_llvm_riscv_asm_module(source: SourceFile, *, isa_name: str | None = None, extension_name: str | None = None) -> ModuleOp:
    """Lower CoreDSL custom instructions into an xDSL LLVM-assembler module."""

    return lower_iss_model_to_llvm_riscv_asm_module(build_iss_model(source, isa_name=isa_name), extension_name=extension_name)


def lower_iss_model_to_llvm_riscv_asm_module(model: IssModel, *, extension_name: str | None = None) -> ModuleOp:
    """Build an xDSL description of custom-opcode instructions in one ISS model.

    Only RISC-V's four architecturally reserved custom opcode spaces are selected.
    Standard instructions stay owned by LLVM's upstream RISC-V backend and are not
    redefined in the generated fragment.
    """

    if model.instruction_width != 32:
        raise CoreDSLLoweringError(f"LLVM RISC-V assembler lowering requires 32-bit instructions, got {model.instruction_width}")
    extension = _extension_name(extension_name or model.isa.name)
    feature = f"FeatureVendor{_tablegen_identifier(extension)}"
    records = [_lower_instruction(instruction) for instruction in model.instructions if _opcode(instruction) in _CUSTOM_OPCODES]
    if not records:
        raise CoreDSLLoweringError(
            f"CoreDSL ISA '{model.isa.name}' defines no instructions in RISC-V custom opcode spaces "
            "(CUSTOM_0..CUSTOM_3)"
        )
    return ModuleOp([RISCVExtensionOp(extension, feature, 32, Region(Block(records)))])


def generate_llvm_riscv_tablegen(module: ModuleOp) -> str:
    """Render a typed xDSL LLVM-RISC-V module as an includable TableGen fragment."""

    extensions = [op for op in module.ops if isinstance(op, RISCVExtensionOp)]
    if len(extensions) != 1:
        raise CoreDSLLoweringError("LLVM RISC-V TableGen rendering requires exactly one coredsl_llvm_riscv.extension op")
    extension = extensions[0]
    if int(extension.xlen.data) != 32:
        raise CoreDSLLoweringError("LLVM RISC-V TableGen rendering currently supports RV32 extensions only")
    name = extension.extension_name.data
    feature = extension.feature_name.data
    predicate = f"HasVendor{_tablegen_identifier(name)}"
    records = [op for op in extension.body.block.ops if isinstance(op, RISCVInstructionOp)]
    if not records:
        raise CoreDSLLoweringError("LLVM RISC-V extension contains no instruction records")

    lines = [
        "// Generated by CoreDSL. Include this file from llvm/lib/Target/RISCV/RISCVInstrInfo.td.",
        "// This fragment provides assembler/disassembler support only; add SelectionDAG or",
        "// GlobalISel patterns separately when C/LLVM IR should select these instructions.",
        "",
        f"def {feature} : RISCVExtension<1, 0, \"CoreDSL vendor extension {name}\">;",
        f"def {predicate} : Predicate<\"Subtarget->hasVendor{_tablegen_identifier(name)}()\">,",
        f"    AssemblerPredicate<(all_of {feature}), \"'{name}' (CoreDSL vendor extension)\">;",
        "",
    ]
    if any(record.form.data.startswith("V") for record in records):
        lines.extend(
            [
                "// CoreDSL fixed-width SIMD register file: 32 architectural 128-bit registers.",
                "foreach Index = 0-31 in",
                "  def CDSL_Q#Index : RISCVReg<Index, \"q\" # Index>;",
                "def CDSL_VR128 : RISCVRegisterClass<[untyped], 128,",
                "    (add (sequence \"CDSL_Q%u\", 0, 31))>;",
                "",
                "class CDSLInstVR<bits<7> funct7, bits<3> funct3, RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {",
                "  bits<5> rs2; bits<5> rs1; bits<5> rd;",
                "  let Inst{31-25} = funct7; let Inst{24-20} = rs2; let Inst{19-15} = rs1;",
                "  let Inst{14-12} = funct3; let Inst{11-7} = rd; let Inst{6-0} = opcode.Value;",
                "}",
                "class CDSLInstVR1<bits<7> funct7, bits<3> funct3, RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {",
                "  bits<5> rs1; bits<5> rd;",
                "  let Inst{31-25} = funct7; let Inst{24-20} = 0; let Inst{19-15} = rs1;",
                "  let Inst{14-12} = funct3; let Inst{11-7} = rd; let Inst{6-0} = opcode.Value;",
                "}",
                "class CDSLInstVMask<bits<7> funct7, bits<3> funct3, RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {",
                "  bits<5> rs1; bits<5> rd;",
                "  let Inst{31-25} = funct7; let Inst{24-20} = 0; let Inst{19-15} = rs1;",
                "  let Inst{14-12} = funct3; let Inst{11-7} = rd; let Inst{6-0} = opcode.Value;",
                "}",
                "class CDSLInstVI<bits<3> funct3, RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatI> {",
                "  bits<12> imm12; bits<5> rs1; bits<5> rd;",
                "  let Inst{31-20} = imm12; let Inst{19-15} = rs1; let Inst{14-12} = funct3;",
                "  let Inst{11-7} = rd; let Inst{6-0} = opcode.Value;",
                "}",
                "class CDSLInstVS<bits<3> funct3, RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatS> {",
                "  bits<12> imm12; bits<5> rs2; bits<5> rs1;",
                "  let Inst{31-25} = imm12{11-5}; let Inst{24-20} = rs2; let Inst{19-15} = rs1;",
                "  let Inst{14-12} = funct3; let Inst{11-7} = imm12{4-0}; let Inst{6-0} = opcode.Value;",
                "}",
                "",
                "// An SSE shufps-style immediate occupies bits [31:25] and bit 14.",
                "class CDSLInstShuffle<RISCVOpcode opcode, dag outs, dag ins, string opcodestr, string argstr>",
                "    : RVInst<outs, ins, opcodestr, argstr, [], InstFormatR> {",
                "  bits<8> imm;",
                "  bits<5> vs2;",
                "  bits<5> vs1;",
                "  bits<5> vd;",
                "  let Inst{31-25} = imm{7-1};",
                "  let Inst{24-20} = vs2;",
                "  let Inst{19-15} = vs1;",
                "  let Inst{14} = imm{0};",
                "  let Inst{13-12} = 0;",
                "  let Inst{11-7} = vd;",
                "  let Inst{6-0} = opcode.Value;",
                "}",
                "",
            ]
        )
    for record in records:
        lines.extend(_render_instruction(record, predicate))
        lines.append("")
    return "\n".join(lines)


def assemble_llvm_riscv_custom_assembly(module: ModuleOp, assembly: str) -> bytes:
    """Assemble custom-extension source with the typed xDSL instruction records.

    This reference assembler is intentionally small and only covers the operand
    forms emitted by this backend.  It makes generated extension encodings
    executable in tests without requiring pytest to rebuild a local LLVM tree.
    Production LLVM assembly remains provided by the generated TableGen fragment.
    """

    records = _module_records(module)
    by_mnemonic = {record.mnemonic.data: record for record in records}
    output = bytearray()
    for line_number, source_line in enumerate(assembly.splitlines(), start=1):
        line = source_line.split("#", 1)[0].strip()
        if not line:
            continue
        parts = line.split(None, 1)
        mnemonic = parts[0]
        record = by_mnemonic.get(mnemonic)
        if record is None:
            raise CoreDSLLoweringError(f"assembly line {line_number}: unknown CoreDSL custom mnemonic '{mnemonic}'")
        operands = _split_assembly_operands(parts[1] if len(parts) == 2 else "", line_number)
        word = _encode_assembly_record(record, operands, line_number)
        output.extend(word.to_bytes(4, "little"))
    return bytes(output)


def compile_llvm_riscv_mixed_assembly(module: ModuleOp, assembly: str, output: Path) -> None:
    """Compile RV32I assembly plus CoreDSL custom instructions into an ELF32 image.

    Until the generated TableGen fragment is built into LLVM, custom instructions
    are encoded as `.word` directives and the upstream `llvm-mc` assembles the
    ordinary RV32I code, labels, and data directives around them.
    """

    llvm_mc = shutil.which("llvm-mc")
    lld = shutil.which("ld.lld")
    if llvm_mc is None or lld is None:
        raise CoreDSLLoweringError("mixed RV32I/CoreDSL assembly requires llvm-mc and ld.lld on PATH")
    records = {record.mnemonic.data: record for record in _module_records(module)}
    translated: list[str] = []
    for line_number, source_line in enumerate(assembly.splitlines(), start=1):
        code, separator, comment = source_line.partition("#")
        parts = code.strip().split(None, 1)
        record = records.get(parts[0]) if parts else None
        if record is None:
            translated.append(source_line)
            continue
        operands = _split_assembly_operands(parts[1] if len(parts) == 2 else "", line_number)
        word = _encode_assembly_record(record, operands, line_number)
        translated.append(f".word 0x{word:08x}" + (f"  #{comment}" if separator else ""))
    output = Path(output)
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="coredsl-rv32i-") as directory:
        directory_path = Path(directory)
        source = directory_path / "program.s"
        object_file = directory_path / "program.o"
        source.write_text("\n".join(translated) + "\n", encoding="utf-8")
        for command in (
            [llvm_mc, "-triple=riscv32", "-filetype=obj", str(source), "-o", str(object_file)],
            [lld, "-m", "elf32lriscv", "-e", "_start", "-Ttext=0", "-o", str(output), str(object_file)],
        ):
            run = subprocess.run(command, capture_output=True, text=True, check=False)
            if run.returncode:
                raise CoreDSLLoweringError(f"{' '.join(command[:2])} failed:\n{run.stdout}{run.stderr}")


def disassemble_llvm_riscv_custom_binary(module: ModuleOp, binary: bytes) -> str:
    """Disassemble words produced for a typed custom-extension xDSL module."""

    if len(binary) % 4:
        raise CoreDSLLoweringError("custom RISC-V binary length must be a multiple of four bytes")
    records = _module_records(module)
    lines: list[str] = []
    for offset in range(0, len(binary), 4):
        word = int.from_bytes(binary[offset : offset + 4], "little")
        record = next((candidate for candidate in records if (word & int(candidate.mask.data)) == int(candidate.match.data)), None)
        if record is None:
            lines.append(f"{offset:08x}: {word:08x}  .word 0x{word:08x}")
            continue
        lines.append(f"{offset:08x}: {word:08x}  {_format_disassembly(record, word)}")
    return "\n".join(lines) + ("\n" if lines else "")


def _module_records(module: ModuleOp) -> tuple[RISCVInstructionOp, ...]:
    """Return instruction records from the module's sole extension container."""

    extensions = [op for op in module.ops if isinstance(op, RISCVExtensionOp)]
    if len(extensions) != 1:
        raise CoreDSLLoweringError("custom assembly requires exactly one coredsl_llvm_riscv.extension op")
    records = tuple(op for op in extensions[0].body.block.ops if isinstance(op, RISCVInstructionOp))
    if not records:
        raise CoreDSLLoweringError("custom assembly requires at least one instruction record")
    return records


def _split_assembly_operands(text: str, line_number: int) -> tuple[str, ...]:
    """Split a comma-separated source operand list without splitting memory syntax."""

    values = tuple(value.strip() for value in text.split(",") if value.strip())
    if not values:
        raise CoreDSLLoweringError(f"assembly line {line_number}: instruction requires operands")
    return values


def _encode_assembly_record(record: RISCVInstructionOp, operands: tuple[str, ...], line_number: int) -> int:
    """Encode one parsed source instruction using its typed xDSL form."""

    form = record.form.data
    word = int(record.match.data)
    if form == "VR":
        _expect_operands(operands, 3, line_number)
        return word | (_vector_reg(operands[0], line_number) << 7) | (_vector_reg(operands[1], line_number) << 15) | (_vector_reg(operands[2], line_number) << 20)
    if form == "VR1":
        _expect_operands(operands, 2, line_number)
        return word | (_vector_reg(operands[0], line_number) << 7) | (_vector_reg(operands[1], line_number) << 15)
    if form == "VMSK":
        _expect_operands(operands, 2, line_number)
        return word | (_gpr(operands[0], line_number) << 7) | (_vector_reg(operands[1], line_number) << 15)
    if form == "VSHUF":
        _expect_operands(operands, 4, line_number)
        immediate = _uimm8(operands[3], line_number)
        return word | (_vector_reg(operands[0], line_number) << 7) | (_vector_reg(operands[1], line_number) << 15) | (_vector_reg(operands[2], line_number) << 20) | ((immediate >> 1) << 25) | ((immediate & 1) << 14)
    if form == "VI":
        _expect_operands(operands, 2, line_number)
        immediate, base = _memory_operand(operands[1], line_number)
        return word | (_vector_reg(operands[0], line_number) << 7) | (_gpr(base, line_number) << 15) | (_imm12(immediate, line_number) << 20)
    if form == "VS":
        _expect_operands(operands, 2, line_number)
        immediate, base = _memory_operand(operands[1], line_number)
        imm = _imm12(immediate, line_number)
        return word | ((imm & 0x1F) << 7) | (_gpr(base, line_number) << 15) | (_vector_reg(operands[0], line_number) << 20) | ((imm >> 5) << 25)
    raise CoreDSLLoweringError(f"assembly line {line_number}: unsupported CoreDSL custom form '{form}'")


def _format_disassembly(record: RISCVInstructionOp, word: int) -> str:
    """Format one matched custom instruction in its canonical assembly syntax."""

    form = record.form.data
    mnemonic = record.mnemonic.data
    rd = (word >> 7) & 0x1F
    rs1 = (word >> 15) & 0x1F
    rs2 = (word >> 20) & 0x1F
    if form == "VR":
        return f"{mnemonic} q{rd}, q{rs1}, q{rs2}"
    if form == "VR1":
        return f"{mnemonic} q{rd}, q{rs1}"
    if form == "VMSK":
        return f"{mnemonic} x{rd}, q{rs1}"
    if form == "VSHUF":
        immediate = (((word >> 25) & 0x7F) << 1) | ((word >> 14) & 1)
        return f"{mnemonic} q{rd}, q{rs1}, q{rs2}, 0x{immediate:02x}"
    if form == "VI":
        return f"{mnemonic} q{rd}, {_signed((word >> 20) & 0xFFF, 12)}(x{rs1})"
    if form == "VS":
        immediate = ((word >> 25) << 5) | ((word >> 7) & 0x1F)
        return f"{mnemonic} q{rs2}, {_signed(immediate, 12)}(x{rs1})"
    raise CoreDSLLoweringError(f"cannot disassemble unsupported CoreDSL custom form '{form}'")


def _expect_operands(operands: tuple[str, ...], expected: int, line_number: int) -> None:
    if len(operands) != expected:
        raise CoreDSLLoweringError(f"assembly line {line_number}: expected {expected} operands, got {len(operands)}")


def _vector_reg(value: str, line_number: int) -> int:
    if not re.fullmatch(r"q(?:[0-9]|[12][0-9]|3[01])", value):
        raise CoreDSLLoweringError(f"assembly line {line_number}: expected q0 through q31, got '{value}'")
    return int(value[1:])


def _gpr(value: str, line_number: int) -> int:
    if not re.fullmatch(r"x(?:[0-9]|[12][0-9]|3[01])", value):
        raise CoreDSLLoweringError(f"assembly line {line_number}: expected x0 through x31, got '{value}'")
    return int(value[1:])


def _memory_operand(value: str, line_number: int) -> tuple[int, str]:
    match = re.fullmatch(r"(.+)\((x(?:[0-9]|[12][0-9]|3[01]))\)", value)
    if match is None:
        raise CoreDSLLoweringError(f"assembly line {line_number}: expected offset(xN), got '{value}'")
    try:
        immediate = int(match.group(1), 0)
    except ValueError as exc:
        raise CoreDSLLoweringError(f"assembly line {line_number}: invalid offset '{match.group(1)}'") from exc
    return immediate, match.group(2)


def _imm12(value: int, line_number: int) -> int:
    if not -(1 << 11) <= value < (1 << 11):
        raise CoreDSLLoweringError(f"assembly line {line_number}: immediate {value} does not fit signed 12 bits")
    return value & 0xFFF


def _uimm8(value: str, line_number: int) -> int:
    """Parse one unsigned 8-bit shuffle control immediate."""

    try:
        immediate = int(value, 0)
    except ValueError as exc:
        raise CoreDSLLoweringError(f"assembly line {line_number}: invalid 8-bit immediate '{value}'") from exc
    if not 0 <= immediate < (1 << 8):
        raise CoreDSLLoweringError(f"assembly line {line_number}: immediate {immediate} does not fit unsigned 8 bits")
    return immediate


def _signed(value: int, bits: int) -> int:
    sign = 1 << (bits - 1)
    return (value ^ sign) - sign


def _lower_instruction(instruction: InstructionSpec) -> RISCVInstructionOp:
    """Convert one recognized typed custom encoding to a TableGen-ready xDSL op."""

    opcode = _opcode(instruction)
    if opcode not in _CUSTOM_OPCODES:
        raise CoreDSLLoweringError(f"instruction '{instruction.instruction.name}' does not use a RISC-V custom opcode")
    form, operands = _instruction_form(instruction)
    mnemonic = instruction.instruction.mnemonic or instruction.instruction.name.lower()
    symbol = f"CDSL_{_tablegen_identifier(instruction.instruction.name)}"
    return RISCVInstructionOp(
        symbol=symbol,
        mnemonic=mnemonic,
        form=form,
        opcode=opcode,
        funct3=(instruction.encoding.match >> 12) & 0x7,
        funct7=(instruction.encoding.match >> 25) & 0x7F,
        mask=instruction.encoding.mask,
        match=instruction.encoding.match,
        operands=operands,
        assembly=instruction.instruction.assembly or ", ".join(operands),
    )


def _instruction_form(instruction: InstructionSpec) -> tuple[str, tuple[str, ...]]:
    """Recognize the canonical field placements accepted by LLVM's RVInst classes."""

    fields = {field.name: field for field in instruction.encoding.fields}
    if set(fields) == {"rd", "rs1", "rs2"} and _field_at(fields["rd"], 7, 5) and _field_at(fields["rs1"], 15, 5) and _field_at(fields["rs2"], 20, 5):
        return "R", ("rd", "rs1", "rs2")
    if set(fields) == {"vd", "vs1", "vs2"} and _field_at(fields["vd"], 7, 5) and _field_at(fields["vs1"], 15, 5) and _field_at(fields["vs2"], 20, 5):
        return "VR", ("vd", "vs1", "vs2")
    if set(fields) == {"vd", "vs1", "vs2", "imm"} and _field_at(fields["vd"], 7, 5) and _field_at(fields["vs1"], 15, 5) and _field_at(fields["vs2"], 20, 5) and _split_shuffle_immediate(fields["imm"]):
        return "VSHUF", ("vd", "vs1", "vs2", "imm")
    if set(fields) == {"vd", "vs1"} and _field_at(fields["vd"], 7, 5) and _field_at(fields["vs1"], 15, 5) and (instruction.encoding.mask & (0x1F << 20)) == (0x1F << 20):
        return "VR1", ("vd", "vs1")
    if set(fields) == {"rd", "vs1"} and _field_at(fields["rd"], 7, 5) and _field_at(fields["vs1"], 15, 5) and (instruction.encoding.mask & (0x1F << 20)) == (0x1F << 20):
        return "VMSK", ("rd", "vs1")
    immediate = [field for name, field in fields.items() if name not in {"rd", "rs1"}]
    if set(fields) >= {"rd", "rs1"} and len(immediate) == 1 and _field_at(fields["rd"], 7, 5) and _field_at(fields["rs1"], 15, 5) and _field_at(immediate[0], 20, 12):
        return "I", ("rd", "rs1", immediate[0].name)
    if set(fields) >= {"vd", "rs1"} and len([field for name, field in fields.items() if name not in {"vd", "rs1"}]) == 1:
        immediate = next(field for name, field in fields.items() if name not in {"vd", "rs1"})
        if _field_at(fields["vd"], 7, 5) and _field_at(fields["rs1"], 15, 5) and _field_at(immediate, 20, 12):
            return "VI", ("vd", "rs1", immediate.name)
    if set(fields) == {"vs2", "rs1", "imm"} and _field_at(fields["vs2"], 20, 5) and _field_at(fields["rs1"], 15, 5) and _split_s_immediate(fields["imm"]):
        return "VS", ("vs2", "rs1", "imm")
    raise CoreDSLLoweringError(
        f"instruction '{instruction.instruction.name}' has a custom opcode but unsupported LLVM assembler layout; "
        "supported layouts are scalar R/I and SIMD VR/VR1/VMSK/VSHUF/VI/VS"
    )


def _field_at(field: FieldSpec, instr_low: int, width: int) -> bool:
    """Return whether one logical field is one contiguous physical bit range."""

    return len(field.segments) == 1 and field.segments[0].instr_low == instr_low and field.segments[0].width == width and field.segments[0].logical_low == 0


def _split_s_immediate(field: FieldSpec) -> bool:
    """Return whether a logical immediate uses standard RISC-V S placement."""

    return len(field.segments) == 2 and {(segment.instr_low, segment.width, segment.logical_low) for segment in field.segments} == {(25, 7, 5), (7, 5, 0)}


def _split_shuffle_immediate(field: FieldSpec) -> bool:
    """Return whether an 8-bit shuffle control uses the custom VSHUF placement."""

    return len(field.segments) == 2 and {(segment.instr_low, segment.width, segment.logical_low) for segment in field.segments} == {(25, 7, 1), (14, 1, 0)}


def _opcode(instruction: InstructionSpec) -> int:
    """Extract and validate the fixed seven-bit RISC-V opcode from an encoding."""

    if (instruction.encoding.mask & 0x7F) != 0x7F:
        raise CoreDSLLoweringError(f"instruction '{instruction.instruction.name}' must fix RISC-V bits [6:0] for LLVM assembler lowering")
    return instruction.encoding.match & 0x7F


def _render_instruction(op: RISCVInstructionOp, predicate: str) -> list[str]:
    """Render one xDSL instruction record using upstream LLVM RISC-V format classes."""

    opcode = int(op.opcode.data)
    opcode_name = _CUSTOM_OPCODES.get(opcode)
    if opcode_name is None:
        raise CoreDSLLoweringError(f"TableGen rendering does not support non-custom opcode 0x{opcode:02x}")
    symbol = op.symbol.data
    mnemonic = op.mnemonic.data
    form = op.form.data
    operands = tuple(operand.data for operand in op.operand_names.data)
    funct3 = _binary(int(op.funct3.data), 3)
    if form == "R":
        if operands != ("rd", "rs1", "rs2"):
            raise CoreDSLLoweringError(f"R-format TableGen record '{symbol}' has invalid operand order")
        return [
            f"def {symbol} : RVInstR<{_binary(int(op.funct7.data), 7)}, {funct3}, {opcode_name},",
            f"    (outs GPR:$rd), (ins GPR:$rs1, GPR:$rs2), \"{mnemonic}\", \"$rd, $rs1, $rs2\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "I":
        if len(operands) != 3 or operands[:2] != ("rd", "rs1"):
            raise CoreDSLLoweringError(f"I-format TableGen record '{symbol}' has invalid operand order")
        immediate = operands[2]
        return [
            f"def {symbol} : RVInstI<{funct3}, {opcode_name},",
            f"    (outs GPR:$rd), (ins GPR:$rs1, simm12:${immediate}), \"{mnemonic}\", \"$rd, $rs1, ${immediate}\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    vector_class = "CDSL_VR128"
    if form == "VR":
        return [
            f"def {symbol} : CDSLInstVR<{_binary(int(op.funct7.data), 7)}, {funct3}, {opcode_name},",
            f"    (outs {vector_class}:$rd), (ins {vector_class}:$rs1, {vector_class}:$rs2), \"{mnemonic}\", \"$rd, $rs1, $rs2\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "VR1":
        return [
            f"def {symbol} : CDSLInstVR1<{_binary(int(op.funct7.data), 7)}, {funct3}, {opcode_name},",
            f"    (outs {vector_class}:$rd), (ins {vector_class}:$rs1), \"{mnemonic}\", \"$rd, $rs1\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "VMSK":
        return [
            f"def {symbol} : CDSLInstVMask<{_binary(int(op.funct7.data), 7)}, {funct3}, {opcode_name},",
            f"    (outs GPR:$rd), (ins {vector_class}:$rs1), \"{mnemonic}\", \"$rd, $rs1\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "VSHUF":
        return [
            f"def {symbol} : CDSLInstShuffle<{opcode_name},",
            f"    (outs {vector_class}:$vd), (ins {vector_class}:$vs1, {vector_class}:$vs2, uimm8:$imm), \"{mnemonic}\", \"$vd, $vs1, $vs2, $imm\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "VI":
        immediate = operands[2]
        return [
            f"def {symbol} : CDSLInstVI<{funct3}, {opcode_name},",
            f"    (outs {vector_class}:$rd), (ins GPRMem:$rs1, simm12:$imm12), \"{mnemonic}\", \"$rd, ${{imm12}}(${{rs1}})\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 1;",
            "  let mayStore = 0;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    if form == "VS":
        return [
            f"def {symbol} : CDSLInstVS<{funct3}, {opcode_name},",
            f"    (outs), (ins {vector_class}:$rs2, GPRMem:$rs1, simm12:$imm12), \"{mnemonic}\", \"$rs2, ${{imm12}}(${{rs1}})\"> {{",
            "  let hasSideEffects = 0;",
            "  let mayLoad = 0;",
            "  let mayStore = 1;",
            f"  let Predicates = [{predicate}];",
            "}",
        ]
    raise CoreDSLLoweringError(f"TableGen rendering does not support instruction form '{form}'")


def _extension_name(value: str) -> str:
    """Return a conventional vendor extension name accepted by LLVM RISC-V."""

    compact = "".join(char.lower() for char in value if char.isalnum())
    if not compact:
        raise CoreDSLLoweringError("LLVM RISC-V extension name must contain an alphanumeric character")
    return compact if compact.startswith("x") else f"x{compact}"


def _tablegen_identifier(value: str) -> str:
    """Return a conservative non-empty TableGen identifier component."""

    compact = "".join(char if char.isalnum() else "_" for char in value)
    if not compact or not compact[0].isalpha():
        compact = f"X_{compact}"
    if not _IDENTIFIER_RE.match(compact):
        raise CoreDSLLoweringError(f"cannot derive a TableGen identifier from {value!r}")
    return compact[0].upper() + compact[1:]


def _binary(value: int, width: int) -> str:
    """Return a fixed-width TableGen binary literal."""

    return f"0b{value:0{width}b}"


__all__ = [
    "assemble_llvm_riscv_custom_assembly",
    "compile_llvm_riscv_mixed_assembly",
    "CoreDSLLVMRISCV",
    "disassemble_llvm_riscv_custom_binary",
    "RISCVExtensionOp",
    "RISCVInstructionOp",
    "generate_llvm_riscv_tablegen",
    "lower_iss_model_to_llvm_riscv_asm_module",
    "lower_source_to_llvm_riscv_asm_module",
]
