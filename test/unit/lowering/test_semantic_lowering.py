from __future__ import annotations

import pytest

from coredsl.dialect import CoreDSLLoweringError, lower_source_to_semantic_module
from coredsl.parser import parse_text

from xdsl.dialects import arith, cf, func, memref
from xdsl.dialects.builtin import IntegerType


def _function_named(module, name: str) -> func.FuncOp:
    for op in module.ops:
        if isinstance(op, func.FuncOp) and op.sym_name.data == name:
            return op
    raise AssertionError(f"missing lowered function {name!r}")


def test_semantic_lowering_lowers_integer_function_body() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int add(int a, int b) {
      int tmp = a + b;
      tmp += 1;
      return tmp;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    add = _function_named(module, "add")
    ops = list(add.body.block.ops)

    assert add.function_type.outputs.data == (IntegerType(32),)
    assert any(isinstance(op, arith.AddiOp) for op in ops)
    assert any(isinstance(op, memref.AllocaOp) for op in ops)
    assert any(isinstance(op, memref.StoreOp) for op in ops)
    assert any(isinstance(op, memref.LoadOp) for op in ops)
    assert isinstance(ops[-1], func.ReturnOp)


def test_semantic_lowering_lowers_declared_function_calls() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    extern int helper(int x);
    int use(int a) {
      return helper(a) + 1;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    use = _function_named(module, "use")
    ops = list(use.body.block.ops)

    assert _function_named(module, "helper").is_declaration
    assert any(isinstance(op, func.CallOp) for op in ops)
    assert any(isinstance(op, arith.AddiOp) for op in ops)


def test_semantic_lowering_lowers_if_else_to_cf_blocks() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int choose(bool c, int a, int b) {
      int x = 0;
      if (c) {
        x = a;
      } else {
        x = b;
      }
      return x;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    choose = _function_named(module, "choose")
    blocks = list(choose.body.blocks)

    assert len(blocks) == 4
    assert isinstance(blocks[0].last_op, cf.ConditionalBranchOp)
    assert isinstance(blocks[1].last_op, cf.BranchOp)
    assert isinstance(blocks[2].last_op, cf.BranchOp)
    assert isinstance(blocks[3].last_op, func.ReturnOp)


def test_semantic_lowering_lowers_while_to_cf_loop_blocks() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int sum_down(int n) {
      int i = n;
      int acc = 0;
      while (i > 0) {
        acc += i;
        i -= 1;
      }
      return acc;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    sum_down = _function_named(module, "sum_down")
    blocks = list(sum_down.body.blocks)

    assert len(blocks) == 4
    assert isinstance(blocks[0].last_op, cf.BranchOp)
    assert isinstance(blocks[1].last_op, cf.ConditionalBranchOp)
    assert isinstance(blocks[2].last_op, cf.BranchOp)
    assert isinstance(blocks[3].last_op, func.ReturnOp)


def test_semantic_lowering_lowers_do_while_to_post_condition_cfg() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int at_least_once(int n) {
      int x = 0;
      do {
        x += 1;
      } while (x < n);
      return x;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    at_least_once = _function_named(module, "at_least_once")
    blocks = list(at_least_once.body.blocks)

    assert len(blocks) == 4
    assert isinstance(blocks[0].last_op, cf.BranchOp)
    assert isinstance(blocks[1].last_op, cf.BranchOp)
    assert isinstance(blocks[2].last_op, cf.ConditionalBranchOp)
    assert isinstance(blocks[3].last_op, func.ReturnOp)


def test_semantic_lowering_lowers_for_break_continue_targets() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int bounded_sum(int n) {
      int acc = 0;
      for (int i = 0; i < n; i += 1) {
        if (i == 2) {
          continue;
        }
        acc += i;
        if (i > 5) {
          break;
        }
      }
      return acc;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    bounded_sum = _function_named(module, "bounded_sum")
    blocks = list(bounded_sum.body.blocks)

    assert len(blocks) >= 8
    assert isinstance(blocks[0].last_op, cf.BranchOp)
    assert isinstance(blocks[1].last_op, cf.ConditionalBranchOp)
    return_block = next(block for block in blocks if isinstance(block.last_op, func.ReturnOp))
    step_block = blocks[3]
    assert blocks[1].last_op.else_block is return_block
    assert any(isinstance(block.last_op, cf.BranchOp) and block.last_op.successor is step_block for block in blocks)
    assert any(isinstance(block.last_op, cf.BranchOp) and block.last_op.successor is return_block for block in blocks)


def test_semantic_lowering_lowers_switch_to_cf_switch_with_default() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int classify(int x) {
      int y = 0;
      switch (x) {
        case 0:
          y = 10;
          break;
        case 1:
          y = 20;
          break;
        default:
          y = 30;
      }
      return y;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    classify = _function_named(module, "classify")
    blocks = list(classify.body.blocks)
    switch = blocks[0].last_op

    assert isinstance(switch, cf.SwitchOp)
    assert tuple(switch.case_values.get_values()) == (0, 1)
    assert switch.default_block in blocks
    assert any(isinstance(block.last_op, func.ReturnOp) for block in blocks)


def test_semantic_lowering_preserves_switch_fallthrough() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int fallthrough(int x) {
      int y = 0;
      switch (x) {
        case 0:
          y += 1;
        case 1:
          y += 2;
          break;
        default:
          y += 4;
      }
      return y;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    fallthrough = _function_named(module, "fallthrough")
    blocks = list(fallthrough.body.blocks)
    switch = blocks[0].last_op

    assert isinstance(switch, cf.SwitchOp)
    assert isinstance(blocks[1].last_op, cf.BranchOp)
    assert blocks[1].last_op.successor is blocks[2]


def test_semantic_lowering_switch_break_targets_switch_not_loop() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int switch_in_loop(int n) {
      int i = 0;
      while (i < n) {
        switch (i) {
          case 0:
            break;
          default:
            i += 1;
        }
        i += 1;
      }
      return i;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    switch_in_loop = _function_named(module, "switch_in_loop")
    blocks = list(switch_in_loop.body.blocks)
    switch = next(block.last_op for block in blocks if isinstance(block.last_op, cf.SwitchOp))
    switch_after = switch.default_block.next_block

    assert any(isinstance(block.last_op, cf.BranchOp) and block.last_op.successor is switch_after for block in blocks)


def test_semantic_lowering_allows_continue_inside_looped_switch() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int loop_switch_continue(int n) {
      int i = 0;
      int acc = 0;
      while (i < n) {
        i += 1;
        switch (i) {
          case 2:
            continue;
          default:
            acc += i;
        }
      }
      return acc;
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    loop_switch_continue = _function_named(module, "loop_switch_continue")
    blocks = list(loop_switch_continue.body.blocks)
    while_cond = blocks[1]

    assert any(isinstance(block.last_op, cf.BranchOp) and block.last_op.successor is while_cond for block in blocks)


def test_semantic_lowering_lowers_simple_instruction_behavior() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  instructions {
    CONST {
      encoding: 0b1;
      behavior: {
        int x = 1;
        x = x + 2;
        return x;
      }
    }
  }
}
'''
    )

    module = lower_source_to_semantic_module(source)
    const = _function_named(module, "MySet__CONST")

    assert const.function_type.outputs.data == (IntegerType(32),)
    assert isinstance(list(const.body.block.ops)[-1], func.ReturnOp)


def test_semantic_lowering_reports_unresolved_instruction_state() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  instructions {
    BAD {
      encoding: 0b1;
      behavior: { return a; }
    }
  }
}
'''
    )

    with pytest.raises(CoreDSLLoweringError, match="unknown CoreDSL symbol 'a'"):
        lower_source_to_semantic_module(source)


def test_semantic_lowering_reports_loop_control_outside_loop() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    void bad() {
      break;
    }
  }
}
'''
    )

    with pytest.raises(CoreDSLLoweringError, match="break is only valid inside a loop or switch"):
        lower_source_to_semantic_module(source)


def test_semantic_lowering_reports_nonconstant_switch_case() -> None:
    source = parse_text(
        '''
InstructionSet MySet {
  functions {
    int bad_switch(int x, int y) {
      switch (x) {
        case y:
          return 1;
        default:
          return 0;
      }
    }
  }
}
'''
    )

    with pytest.raises(CoreDSLLoweringError, match="switch case labels must be integer constants"):
        lower_source_to_semantic_module(source)
