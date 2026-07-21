from __future__ import annotations

from pathlib import Path

from coredsl.dialect import RISCVExtensionOp, RISCVInstructionOp, generate_llvm_riscv_tablegen, lower_source_to_llvm_riscv_asm_module, retarget_llvm_riscv_toolchain
from coredsl.parser import parse_text


def test_custom_riscv_instructions_lower_to_xdsl_and_tablegen() -> None:
    """Generate LLVM assembler records from typed custom CoreDSL encodings."""

    module = lower_source_to_llvm_riscv_asm_module(parse_text(_custom_isa()), isa_name="Demo")
    module.verify()

    extension = module.body.block.first_op
    assert isinstance(extension, RISCVExtensionOp)
    assert extension.extension_name.data == "xdemo"
    records = list(extension.body.block.ops)
    assert len(records) == 2
    assert all(isinstance(record, RISCVInstructionOp) for record in records)
    assert records[0].form.data == "R"
    assert records[1].form.data == "I"

    tablegen = generate_llvm_riscv_tablegen(module)
    assert "def FeatureVendorXdemo : RISCVExtension" in tablegen
    assert "def CDSL_MYADD : RVInstR<0b0000000, 0b000, OPC_CUSTOM_0," in tablegen
    assert '(outs GPR:$rd), (ins GPR:$rs1, GPR:$rs2), "myadd", "$rd, $rs1, $rs2"' in tablegen
    assert "def CDSL_MYADDI : RVInstI<0b001, OPC_CUSTOM_0," in tablegen
    assert '(outs GPR:$rd), (ins GPR:$rs1, simm12:$imm), "myaddi", "$rd, $rs1, $imm"' in tablegen
    assert "let Predicates = [HasVendorXdemo];" in tablegen


def test_retarget_llvm_installs_generated_extension_idempotently(tmp_path: Path) -> None:
    """Install a CoreDSL fragment at LLVM's stable RISC-V include boundary."""

    module = lower_source_to_llvm_riscv_asm_module(parse_text(_custom_isa()), isa_name="Demo")
    riscv_dir = tmp_path / "llvm" / "lib" / "Target" / "RISCV"
    riscv_dir.mkdir(parents=True)
    instr_info = riscv_dir / "RISCVInstrInfo.td"
    instr_info.write_text('// upstream instructions\ninclude "RISCVInstrGISel.td"\n', encoding="utf-8")

    toolchain = retarget_llvm_riscv_toolchain(module, llvm_source=tmp_path / "llvm")
    second = retarget_llvm_riscv_toolchain(module, llvm_source=tmp_path / "llvm")

    assert toolchain.extension_td == riscv_dir / "CoreDSLXdemo.td"
    assert toolchain.extension_td.read_text(encoding="utf-8") == generate_llvm_riscv_tablegen(module)
    assert second.llvm_mc is None
    assert instr_info.read_text(encoding="utf-8").count('include "CoreDSLXdemo.td"') == 1


def _custom_isa() -> str:
    """Return an RV32 custom-opcode CoreDSL model with R and I instruction forms."""

    return r'''
InstructionSet Demo {
    architectural_state {
        unsigned<32> X[32];
        unsigned<32> PC;
        unsigned<8> MEM[64];
    }
    instructions {
        MYADD [[mnemonic("myadd")]] {
            encoding: 7'b0000000 :: rs2[4:0] :: rs1[4:0] :: 3'b000 :: rd[4:0] :: 7'b0001011;
            assembly: "{name(rd)}, {name(rs1)}, {name(rs2)}";
            behavior: X[rd] = X[rs1] + X[rs2];
        }
        MYADDI [[mnemonic("myaddi")]] {
            encoding: imm[11:0] :: rs1[4:0] :: 3'b001 :: rd[4:0] :: 7'b0001011;
            assembly: "{name(rd)}, {name(rs1)}, {imm}";
            behavior: X[rd] = X[rs1] + imm;
        }
    }
}
'''
