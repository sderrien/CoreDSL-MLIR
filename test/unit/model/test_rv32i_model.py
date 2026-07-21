from __future__ import annotations

from pathlib import Path

from coredsl.dialect import build_iss_model
from coredsl.parser.ast import FunctionDef
from coredsl.parser import parse_file_with_imports


FIXTURE_DIR = Path(__file__).resolve().parents[2] / "inputs" / "rv32i"


def test_rv32i_fixture_resolves_imports_inheritance_and_split_fields() -> None:
    """Load the Seal5-pinned RV32I CoreDSL model into the typed ISS model.

    This test covers the real multi-file shape used by Seal5: `RV32I` imports
    `RISCVBase`, which imports `RISCVEncoding`; `RV32I` then inherits register,
    PC, memory, and cause-code declarations from those bases.  It also checks
    split immediates so decode information is assembled from typed encoding
    entries rather than from source text.
    """

    source = parse_file_with_imports(FIXTURE_DIR / "RV32I.core_desc")
    model = build_iss_model(source, isa_name="RV32I")

    assert [definition.name for definition in source.definitions[:3]] == ["RISCVEncoding", "RISCVBase", "RV32I"]
    assert model.instruction_width == 32
    assert len(model.instructions) == 42
    assert model.pc_name == "PC"
    assert model.constants["XLEN"] == 32
    assert model.constants["RFS"] == 32

    rv32i = next(definition for definition in source.definitions if definition.name == "RV32I")
    functions = [item for section in rv32i.sections if section.kind == "functions" for item in section.items if isinstance(item, FunctionDef)]
    fetch = next(function for function in functions if function.name == "rv32i_fetch")
    assert not fetch.extern
    assert fetch.body is not None

    state = {spec.name: spec for spec in model.state}
    assert state["X"].depth == 32
    assert state["PC"].depth == 1
    assert state["MEM"].depth == 1 << 32

    by_name = {spec.instruction.name: spec for spec in model.instructions}
    jal = next(field for field in by_name["JAL"].encoding.fields if field.name == "imm")
    beq = next(field for field in by_name["BEQ"].encoding.fields if field.name == "imm")
    lui = next(field for field in by_name["LUI"].encoding.fields if field.name == "imm")

    assert jal.width == 21
    assert [(segment.declared_left, segment.declared_right) for segment in jal.segments] == [
        (20, 20),
        (10, 1),
        (11, 11),
        (19, 12),
    ]
    assert beq.width == 13
    assert lui.width == 32
    assert by_name["ADDI"].encoding.mask == 0x707F
    assert by_name["ADDI"].encoding.match == 0x13
