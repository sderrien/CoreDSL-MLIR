"""Install a CoreDSL RISC-V extension into, and rebuild, an LLVM checkout."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path
import re
import subprocess

from xdsl.dialects.builtin import ModuleOp

from .asm import RISCVExtensionOp, generate_llvm_riscv_tablegen
from coredsl.lowering.semantic import CoreDSLLoweringError


_INCLUDE_ANCHOR = 'include "RISCVInstrGISel.td"'
_DISASSEMBLER_ANCHOR = '#include "RISCVGenDisassemblerTables.inc"'
_SIMD_DECODER_MARKER = "// CoreDSL SIMD128 register decoder."


@dataclass(frozen=True)
class LLVMRISCVToolchain:
    """Paths produced by installing one CoreDSL extension into LLVM."""

    llvm_source: Path
    extension_td: Path
    instr_info_td: Path
    llvm_mc: Path | None
    llvm_objdump: Path | None


def retarget_llvm_riscv_toolchain(
    module: ModuleOp,
    *,
    llvm_source: Path,
    llvm_build: Path | None = None,
    jobs: int | None = None,
) -> LLVMRISCVToolchain:
    """Install generated TableGen then optionally rebuild LLVM assembler tools.

    The LLVM source tree is intentionally changed only in two deterministic ways:
    one generated `CoreDSL*.td` file is written under the RISC-V target directory
    and one corresponding include is added to `RISCVInstrInfo.td`.  Repeated calls
    replace the generated file without adding duplicate includes.
    """

    source = Path(llvm_source).resolve()
    riscv_dir = source / "lib" / "Target" / "RISCV"
    instr_info = riscv_dir / "RISCVInstrInfo.td"
    if not instr_info.is_file():
        raise CoreDSLLoweringError(f"LLVM source directory has no RISC-V TableGen file: {instr_info}")
    extension = _extension(module)
    extension_name = extension.extension_name.data
    file_part = re.sub(r"[^A-Za-z0-9]", "", extension_name.title())
    extension_td = riscv_dir / f"CoreDSL{file_part}.td"
    extension_td.write_text(generate_llvm_riscv_tablegen(module), encoding="utf-8")

    include = f'include "{extension_td.name}"'
    instr_text = instr_info.read_text(encoding="utf-8")
    if include not in instr_text:
        if _INCLUDE_ANCHOR not in instr_text:
            raise CoreDSLLoweringError(f"LLVM RISC-V TableGen file has no insertion anchor: {instr_info}")
        instr_info.write_text(instr_text.replace(_INCLUDE_ANCHOR, f"{include}\n{_INCLUDE_ANCHOR}", 1), encoding="utf-8")
    if any(getattr(op, "form", None) is not None and op.form.data.startswith("V") for op in extension.body.block.ops):
        _install_simd_disassembler_decoder(riscv_dir)

    if llvm_build is None:
        return LLVMRISCVToolchain(source, extension_td, instr_info, None, None)
    build = Path(llvm_build).resolve()
    if not (build / "CMakeCache.txt").is_file():
        raise CoreDSLLoweringError(f"LLVM build directory is not configured: {build}")
    _enable_riscv_target(source, build)
    command = ["cmake", "--build", str(build), "--target", "llvm-mc", "llvm-objdump"]
    if jobs is not None:
        if jobs <= 0:
            raise CoreDSLLoweringError(f"LLVM build jobs must be positive, got {jobs}")
        command.extend(["--parallel", str(jobs)])
    run = subprocess.run(command, capture_output=True, text=True, check=False)
    if run.returncode:
        raise CoreDSLLoweringError(f"LLVM assembler-tool rebuild failed:\n{run.stdout}{run.stderr}")
    bin_dir = build / "bin"
    llvm_mc = bin_dir / "llvm-mc"
    version = subprocess.run([str(llvm_mc), "--version"], capture_output=True, text=True, check=False)
    if version.returncode or "riscv" not in version.stdout.lower():
        raise CoreDSLLoweringError("rebuilt llvm-mc does not include the RISC-V target")
    return LLVMRISCVToolchain(source, extension_td, instr_info, llvm_mc, bin_dir / "llvm-objdump")


def _enable_riscv_target(source: Path, build: Path) -> None:
    """Reconfigure an existing LLVM build when it omitted the RISC-V backend."""

    cache = (build / "CMakeCache.txt").read_text(encoding="utf-8")
    match = re.search(r"^LLVM_TARGETS_TO_BUILD:STRING=(.*)$", cache, flags=re.MULTILINE)
    targets = match.group(1).split(";") if match else []
    if any(target.upper() in {"RISCV", "ALL"} for target in targets):
        return
    configured = ";".join([*filter(None, targets), "RISCV"])
    run = subprocess.run(
        ["cmake", "-S", str(source), "-B", str(build), f"-DLLVM_TARGETS_TO_BUILD={configured}"],
        capture_output=True,
        text=True,
        check=False,
    )
    if run.returncode:
        raise CoreDSLLoweringError(f"LLVM RISC-V reconfiguration failed:\n{run.stdout}{run.stderr}")


def _install_simd_disassembler_decoder(riscv_dir: Path) -> None:
    """Add the generated register-class decoder required by LLVM disassembly."""

    source = riscv_dir / "Disassembler" / "RISCVDisassembler.cpp"
    if not source.is_file():
        raise CoreDSLLoweringError(f"LLVM RISC-V disassembler source is missing: {source}")
    text = source.read_text(encoding="utf-8")
    if _SIMD_DECODER_MARKER in text:
        return
    decoder = "\n".join(
        [
            _SIMD_DECODER_MARKER,
            "static DecodeStatus DecodeCDSL_VR128RegisterClass(MCInst &Inst, uint32_t RegNo,",
            "                                                    uint64_t Address,",
            "                                                    const MCDisassembler *Decoder) {",
            "  if (RegNo >= 32)",
            "    return MCDisassembler::Fail;",
            "  Inst.addOperand(MCOperand::createReg(RISCV::CDSL_Q0 + RegNo));",
            "  return MCDisassembler::Success;",
            "}",
            "",
        ]
    )
    if _DISASSEMBLER_ANCHOR not in text:
        raise CoreDSLLoweringError(f"LLVM RISC-V disassembler has no insertion anchor: {source}")
    source.write_text(text.replace(_DISASSEMBLER_ANCHOR, f"{decoder}{_DISASSEMBLER_ANCHOR}", 1), encoding="utf-8")


def _extension(module: ModuleOp) -> RISCVExtensionOp:
    """Return the single extension description expected by the installer."""

    extensions = [op for op in module.ops if isinstance(op, RISCVExtensionOp)]
    if len(extensions) != 1:
        raise CoreDSLLoweringError("LLVM retargeting requires exactly one coredsl_llvm_riscv.extension op")
    return extensions[0]


__all__ = ["LLVMRISCVToolchain", "retarget_llvm_riscv_toolchain"]
