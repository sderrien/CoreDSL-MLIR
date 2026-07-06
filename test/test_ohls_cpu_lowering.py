from __future__ import annotations

import pytest

from xdsl.dialects.builtin import IntegerAttr, ModuleOp

from coredsl.dialect import CoreDSLLoweringError, ExtractMatchAnyOp, build_iss_model, lower_source_to_ohls_cpu_module
from coredsl.parser import parse_text

from scheduling.ir.ohls_dialect import (
    ArrayReadOp,
    ArraySyncOp,
    ArrayUpdateOp,
    IterYieldOp,
    LoadOp,
    OutputOp,
    ScratchpadOp,
    StoreOp,
    TaskOp,
    UntimedLoopOp,
)


def test_iss_model_computes_decode_mask_match_and_fields() -> None:
    source = parse_text(
        '''
InstructionSet Tiny {
  architectural_state {
    unsigned int R[4];
  }

  instructions {
    ADDI {
      encoding: 0b10 :: rd[1:0];
      behavior: { R[rd] = R[rd] + 1; }
    }
  }
}
'''
    )

    model = build_iss_model(source)
    inst = model.instructions[0]

    assert model.instruction_width == 4
    assert inst.encoding.mask == 0b1100
    assert inst.encoding.match == 0b1000
    assert inst.encoding.fields[0].name == "rd"
    assert inst.encoding.fields[0].instr_low == 0


def test_iss_model_rejects_overlapping_decode_patterns() -> None:
    source = parse_text(
        '''
InstructionSet Tiny {
  instructions {
    A {
      encoding: 0b0 :: rd[0:0];
      behavior: { return; }
    }
    B {
      encoding: 0b0 :: rs[0:0];
      behavior: { return; }
    }
  }
}
'''
    )

    with pytest.raises(CoreDSLLoweringError, match="overlaps"):
        build_iss_model(source)


def test_ohls_cpu_lowering_builds_full_loop_task_with_scratchpads() -> None:
    source = parse_text(
        '''
InstructionSet Tiny {
  architectural_state {
    unsigned int R[4];
  }

  instructions {
    ADDI {
      encoding: 0b0001 :: rd[1:0] :: rs[1:0] :: imm[3:0];
      behavior: { R[rd] = R[rs] + imm; }
    }
  }
}
'''
    )

    module = lower_source_to_ohls_cpu_module(source, program_words=[0b000101001, 0])
    module.verify()
    task = next(op for op in module.ops if isinstance(op, TaskOp))
    ops = list(task.body.blocks.first.ops)

    assert any(isinstance(op, ScratchpadOp) and op.mem.type.sym_name.data == "imem" for op in ops)
    assert any(isinstance(op, ScratchpadOp) and op.mem.type.sym_name.data == "R" for op in ops)
    assert any(isinstance(op, ScratchpadOp) and op.mem.type.sym_name.data == "pc" for op in ops)
    loops = [op for op in ops if isinstance(op, UntimedLoopOp)]
    assert len(loops) == 1
    assert _int_attr(loops[0].pipeline_enable) == 1
    assert _int_attr(loops[0].pipeline_ii) == 1
    assert any(isinstance(block.last_op, OutputOp) for block in task.body.blocks)


def test_ohls_cpu_lowering_can_emit_array_value_state() -> None:
    """Check the opt-in CoreDSL array-by-value state representation.

    Role:
    Exercise the same tiny ISS shape as the baseline test while asking the
    lowering to represent architectural state as loop-carried vectors.

    Goal:
    Prove the lowering emits typed `ohls.array.*` operations directly instead of
    only tagging or postprocessing scratchpad IR.
    """

    source = parse_text(
        '''
InstructionSet Tiny {
  architectural_state {
    unsigned int R[4];
  }

  instructions {
    ADDI {
      encoding: 0b0001 :: rd[1:0] :: rs[1:0] :: imm[3:0];
      behavior: { R[rd] = R[rs] + imm; }
    }
  }
}
'''
    )

    module = lower_source_to_ohls_cpu_module(source, program_words=[0b000101001, 0], array_as_value=True)
    module.verify()
    task = next(op for op in module.ops if isinstance(op, TaskOp))
    ops = list(task.walk())
    loops = [op for op in ops if isinstance(op, UntimedLoopOp)]

    assert len(loops) == 1
    assert len(loops[0].iter_args) == 2
    assert any(isinstance(op, ScratchpadOp) and op.mem.type.sym_name.data == "imem" for op in ops)
    assert not any(isinstance(op, ScratchpadOp) and op.mem.type.sym_name.data == "R" for op in ops)
    assert any(isinstance(op, ArrayReadOp) for op in ops)
    assert any(isinstance(op, ArraySyncOp) for op in ops)
    assert any(isinstance(op, ArrayUpdateOp) for op in ops)


def test_ohls_cpu_lowering_uses_explicit_decode_miss_and_body_guards() -> None:
    """Inspect the typed generic decode dispatch emitted into OHLS.

    Role:
    Build a two-instruction toy ISA so the lowering must create separate decode
    flags and separate predicated instruction bodies.

    Goal:
    Prove decode miss is represented by one explicit trap predicate and that
    state side effects from non-selected bodies are guarded by their own current
    instruction match flag instead of relying on body-level trap behavior.
    """

    source = parse_text(
        '''
InstructionSet Tiny {
  architectural_state {
    unsigned int R[4];
  }

  instructions {
    INC {
      encoding: 0b00 :: rd[1:0];
      behavior: { R[rd] = R[rd] + 1; }
    }
    DEC {
      encoding: 0b01 :: rd[1:0];
      behavior: { R[rd] = R[rd] - 1; }
    }
  }
}
'''
    )

    module = lower_source_to_ohls_cpu_module(source, program_words=[0b0000, 0b0100])
    module.verify()
    loop = _single_loop(module)
    ops = list(loop.body.blocks.first.ops)

    register_loads = [op for op in ops if isinstance(op, LoadOp) and op.mem.type.sym_name.data == "R"]
    register_stores = [op for op in ops if isinstance(op, StoreOp) and op.mem.type.sym_name.data == "R"]
    pc_stores = [op for op in ops if isinstance(op, StoreOp) and op.mem.type.sym_name.data == "pc"]

    assert len(register_loads) == 2
    assert len(register_stores) == 2
    assert len(pc_stores) == 2
    assert all(load.guard is not None for load in register_loads)
    assert all(store.guard is not None for store in [*register_stores, *pc_stores])

    register_store_guard_hints = {store.guard.name_hint for store in register_stores if store.guard is not None}
    assert register_store_guard_hints == {"INC_match", "DEC_match"}

    yield_op = next(op for op in ops if isinstance(op, IterYieldOp))
    assert yield_op.values[0].name_hint == "any_decode_match"
    assert yield_op.values[-1].name_hint == "decode_miss"
    assert not any(isinstance(op, ExtractMatchAnyOp) for op in loop.walk())


def _int_attr(attr: object) -> int:
    """Read an xDSL integer attribute used by CoreDSL OHLS tests."""

    assert isinstance(attr, IntegerAttr)
    return int(attr.value.data)


def _single_loop(module: ModuleOp) -> UntimedLoopOp:
    """Return the only untimed loop from a generated CoreDSL OHLS module."""

    task = next(op for op in module.ops if isinstance(op, TaskOp))
    loops = [op for op in task.walk() if isinstance(op, UntimedLoopOp)]
    assert len(loops) == 1
    return loops[0]
