from __future__ import annotations

from coredsl.dialect import ImportOp, InstructionOp, IsaOp, ProgramOp, ReturnOp, lower_source_to_module
from coredsl.parser import parse_text


def test_core_dsl_parser_and_lowering_smoke() -> None:
    source = parse_text(
        '''
import "base.core_desc"

InstructionSet MySet extends Base {
  architectural_state {
    unsigned int XLEN = 32;
    foo = bar;
  }

  functions {
    extern int helper(int a);
    int add(int a, int b) { return a + b; }
  }

  instructions {
    ADD {
      encoding: 0b0001 :: opcode[1:0];
      assembly: "add";
      behavior: { return a; }
    }
  }

  always {
    Reset {
      x = 0;
    }
  }
}
'''
    )

    assert len(source.imports) == 1
    assert source.definitions[0].name == "MySet"

    module = lower_source_to_module(source)
    program = module.ops.first
    assert isinstance(program, ProgramOp)

    program_ops = list(program.body.block.ops)
    assert isinstance(program_ops[0], ImportOp)
    assert isinstance(program_ops[1], IsaOp)

    isa_ops = list(program_ops[1].body.block.ops)
    instruction_sections = [op for op in isa_ops if getattr(op, "name", None) == "coredsl.section"]
    assert instruction_sections, "expected section ops in lowered ISA"

    instruction_ops = [op for section in instruction_sections for op in section.body.block.ops if isinstance(op, InstructionOp)]
    assert len(instruction_ops) == 1
    assert instruction_ops[0].instruction_name.data == "ADD"
    assert [entry.kind.data for entry in instruction_ops[0].encoding.data] == ["value", "field"]
    assert any(isinstance(op, ReturnOp) for op in instruction_ops[0].body.block.ops)
