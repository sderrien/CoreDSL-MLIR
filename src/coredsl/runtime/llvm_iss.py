"""Generate LLVM IR for the typed RV32I CoreDSL ISS model.

Role:
Turn the `IssModel` extracted from the CoreDSL RV32I description into a
C-callable LLVM IR simulator with the same small ABI as the generated C ISS.

Goal:
Provide a pragmatic executable LLVM backend without depending on the
inspection-oriented structured CoreDSL MLIR state ABI, which represents large
architectural memories as SSA vectors.
"""

from __future__ import annotations

import re
from collections.abc import Sequence

from .c_iss import _validate_rv32i_model
from coredsl.model.iss_model import FieldSpec, InstructionSpec, IssModel
from coredsl.lowering.semantic import CoreDSLLoweringError


_SYMBOL_RE = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")


def generate_rv32i_llvm_iss(model: IssModel, *, prefix: str = "rv32i") -> str:
    """Generate standalone LLVM IR for one RV32I ISS model.

    The exported ABI intentionally matches `generate_rv32i_c_iss`: callers pass a
    pointer to `<prefix>_state`, initialize it with `<prefix>_init`, then execute
    bounded instruction counts with `<prefix>_run` or `<prefix>_step`.
    """

    _validate_rv32i_model(model)
    _validate_prefix(prefix)
    emitter = _ModuleEmitter(prefix)
    emitter.emit_prelude()
    emitter.emit_init()
    emitter.emit_helpers()
    emitter.emit_run(model)
    emitter.emit_step()
    return emitter.finish()


def _validate_prefix(prefix: str) -> None:
    """Reject prefixes that cannot name LLVM symbols and types directly."""

    if not _SYMBOL_RE.match(prefix):
        raise CoreDSLLoweringError(f"LLVM ISS prefix must be a valid identifier, got {prefix!r}")


class _FunctionEmitter:
    """Small textual LLVM IR builder for the generated RV32I backend."""

    def __init__(self, name: str, return_type: str, args: Sequence[tuple[str, str]], *, internal: bool = False):
        self.name = name
        self.return_type = return_type
        self.args = tuple(args)
        self.internal = internal
        self.lines: list[str] = []
        self._tmp_index = 0
        self._label_index = 0

    def header(self) -> str:
        linkage = "internal " if self.internal else ""
        args = ", ".join(f"{ty} %{name}" for ty, name in self.args)
        return f"define {linkage}{self.return_type} @{self.name}({args}) {{"

    def tmp(self, hint: str = "t") -> str:
        hint = _name_part(hint)
        value = f"%{hint}.{self._tmp_index}"
        self._tmp_index += 1
        return value

    def label(self, hint: str) -> str:
        hint = _name_part(hint)
        value = f"{hint}.{self._label_index}"
        self._label_index += 1
        return value

    def block(self, label: str) -> None:
        self.lines.append(f"{label}:")

    def emit(self, text: str) -> None:
        self.lines.append(f"  {text}")

    def gep(self, pointee_type: str, ptr: str, indices: Sequence[str], hint: str = "gep") -> str:
        result = self.tmp(hint)
        self.emit(f"{result} = getelementptr inbounds {pointee_type}, ptr {ptr}, {', '.join(indices)}")
        return result

    def load(self, ty: str, ptr: str, hint: str = "load") -> str:
        result = self.tmp(hint)
        self.emit(f"{result} = load {ty}, ptr {ptr}")
        return result

    def store(self, ty: str, value: str, ptr: str) -> None:
        self.emit(f"store {ty} {value}, ptr {ptr}")

    def binop(self, op: str, ty: str, lhs: str, rhs: str, hint: str = "op") -> str:
        result = self.tmp(hint)
        self.emit(f"{result} = {op} {ty} {lhs}, {rhs}")
        return result

    def icmp(self, predicate: str, ty: str, lhs: str, rhs: str, hint: str = "cmp") -> str:
        result = self.tmp(hint)
        self.emit(f"{result} = icmp {predicate} {ty} {lhs}, {rhs}")
        return result

    def call(self, return_type: str, callee: str, args: Sequence[tuple[str, str]], hint: str = "call") -> str | None:
        rendered = ", ".join(f"{ty} {value}" for ty, value in args)
        if return_type == "void":
            self.emit(f"call void @{callee}({rendered})")
            return None
        result = self.tmp(hint)
        self.emit(f"{result} = call {return_type} @{callee}({rendered})")
        return result

    def ret(self, ty: str, value: str) -> None:
        if ty == "void":
            self.emit("ret void")
            return
        self.emit(f"ret {ty} {value}")

    def br(self, label: str) -> None:
        self.emit(f"br label %{label}")

    def cond_br(self, cond: str, true_label: str, false_label: str) -> None:
        self.emit(f"br i1 {cond}, label %{true_label}, label %{false_label}")

    def finish(self) -> list[str]:
        return [self.header(), *self.lines, "}", ""]


class _ModuleEmitter:
    """Emit one complete textual LLVM IR ISS module."""

    def __init__(self, prefix: str):
        self.prefix = prefix
        self.state_type = f"%{prefix}_state"
        self.lines: list[str] = []

    def fn(self, suffix: str) -> str:
        return f"{self.prefix}_{suffix}"

    def emit_prelude(self) -> None:
        self.lines.extend(
            [
                f'; ModuleID = "{self.prefix}_iss"',
                f"{self.state_type} = type {{ [32 x i32], i32, ptr, i32, [8 x i32], i32, i8, i8, i32, i32 }}",
                "",
            ]
        )

    def emit_init(self) -> None:
        f = _FunctionEmitter(self.fn("init"), "void", [("ptr", "state"), ("ptr", "memory"), ("i32", "memory_size")])
        f.block("entry")
        for index in range(32):
            f.store("i32", "0", self._x_ptr(f, "%state", str(index), hint=f"x{index}"))
        f.store("i32", "0", self._pc_ptr(f, "%state"))
        f.store("ptr", "%memory", self._field_ptr(f, "%state", 2, "mem.ptr"))
        f.store("i32", "%memory_size", self._field_ptr(f, "%state", 3, "mem.size"))
        for index in range(8):
            f.store("i32", "0", self._fence_ptr(f, "%state", str(index), hint=f"fence{index}"))
        f.store("i32", "0", self._field_ptr(f, "%state", 5, "dpc"))
        f.store("i8", "3", self._field_ptr(f, "%state", 6, "priv"))
        f.store("i8", "0", self._trap_ptr(f, "%state"))
        f.store("i32", "0", self._field_ptr(f, "%state", 8, "trap.cause"))
        f.store("i32", "0", self._field_ptr(f, "%state", 9, "illegal"))
        f.ret("void", "")
        self.lines.extend(f.finish())

    def emit_helpers(self) -> None:
        self._emit_sign_extend()
        self._emit_raise()
        self._emit_write_reg()
        self._emit_load_u8()
        self._emit_load_u16()
        self._emit_load_u32()
        self._emit_store_u8()
        self._emit_store_u16()
        self._emit_store_u32()

    def emit_run(self, model: IssModel) -> None:
        f = _FunctionEmitter(self.fn("run"), "i32", [("ptr", "state"), ("i32", "max_steps")])
        f.block("entry")
        matched_slot = f.tmp("matched.addr")
        f.emit(f"{matched_slot} = alloca i1")
        pc_written_slot = f.tmp("pc.written.addr")
        f.emit(f"{pc_written_slot} = alloca i1")
        f.br("loop.cond")

        f.block("loop.cond")
        f.emit("%step = phi i32 [ 0, %entry ], [ %step.next, %loop.continue ]")
        in_bounds = f.icmp("ult", "i32", "%step", "%max_steps", "step.in.bounds")
        f.cond_br(in_bounds, "loop.body", "done")

        f.block("loop.body")
        trap = f.load("i8", self._trap_ptr(f, "%state"), "trap")
        trapped = f.icmp("ne", "i8", trap, "0", "trapped")
        f.cond_br(trapped, "return.one", "fetch")

        f.block("fetch")
        pc = f.load("i32", self._pc_ptr(f, "%state"), "pc")
        instr = f.call("i32", self.fn("load_u32"), [("ptr", "%state"), ("i32", pc)], "instr")
        assert instr is not None
        trap_after_fetch = f.load("i8", self._trap_ptr(f, "%state"), "trap.after.fetch")
        fetch_trapped = f.icmp("ne", "i8", trap_after_fetch, "0", "fetch.trapped")
        f.cond_br(fetch_trapped, "return.one", "decode.entry")

        f.block("decode.entry")
        next_pc = f.binop("add", "i32", pc, "4", "next.pc")
        f.store("i1", "false", matched_slot)
        f.store("i1", "false", pc_written_slot)

        current_label = "decode.entry"
        for index, instruction in enumerate(model.instructions):
            test_label = current_label if index == 0 else f"decode.test.{index}"
            leaf_label = f"decode.leaf.{index}.{_name_part(instruction.instruction.name)}"
            next_label = f"decode.test.{index + 1}" if index + 1 < len(model.instructions) else "decode.after"
            if index != 0:
                f.block(test_label)
            masked = f.binop("and", "i32", instr, str(instruction.encoding.mask), "decode.masked")
            match = f.icmp("eq", "i32", masked, str(instruction.encoding.match), "decode.match")
            f.cond_br(match, leaf_label, next_label)
            f.block(leaf_label)
            f.store("i1", "true", matched_slot)
            fields = {field.name: self._emit_field_extract(f, instr, field) for field in instruction.encoding.fields}
            self._emit_instruction_semantics(f, instruction, fields, pc, next_pc, pc_written_slot, "decode.after")
            current_label = next_label

        f.block("decode.after")
        matched = f.load("i1", matched_slot, "matched")
        missed = f.binop("xor", "i1", matched, "true", "decode.missed")
        f.cond_br(missed, "decode.miss", "post.decode")

        f.block("decode.miss")
        f.store("i32", instr, self._field_ptr(f, "%state", 9, "illegal"))
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "2")])
        f.br("post.decode")

        f.block("post.decode")
        f.store("i32", "0", self._x_ptr(f, "%state", "0", hint="x0"))
        trap_post = f.load("i8", self._trap_ptr(f, "%state"), "trap.post")
        no_trap = f.icmp("eq", "i8", trap_post, "0", "no.trap")
        pc_written = f.load("i1", pc_written_slot, "pc.written")
        pc_not_written = f.binop("xor", "i1", pc_written, "true", "pc.not.written")
        do_fallthrough = f.binop("and", "i1", no_trap, pc_not_written, "do.fallthrough")
        f.cond_br(do_fallthrough, "store.next.pc", "loop.latch")

        f.block("store.next.pc")
        f.store("i32", next_pc, self._pc_ptr(f, "%state"))
        f.br("loop.latch")

        f.block("loop.latch")
        trap_latch = f.load("i8", self._trap_ptr(f, "%state"), "trap.latch")
        trapped_latch = f.icmp("ne", "i8", trap_latch, "0", "trapped.latch")
        f.cond_br(trapped_latch, "return.one", "loop.continue")

        f.block("loop.continue")
        f.emit("%step.next = add i32 %step, 1")
        f.br("loop.cond")

        f.block("done")
        trap_done = f.load("i8", self._trap_ptr(f, "%state"), "trap.done")
        trapped_done = f.icmp("ne", "i8", trap_done, "0", "trapped.done")
        rc = f.tmp("rc")
        f.emit(f"{rc} = zext i1 {trapped_done} to i32")
        f.ret("i32", rc)

        f.block("return.one")
        f.ret("i32", "1")
        self.lines.extend(f.finish())

    def emit_step(self) -> None:
        f = _FunctionEmitter(self.fn("step"), "i32", [("ptr", "state")])
        f.block("entry")
        rc = f.call("i32", self.fn("run"), [("ptr", "%state"), ("i32", "1")], "rc")
        assert rc is not None
        f.ret("i32", rc)
        self.lines.extend(f.finish())

    def finish(self) -> str:
        return "\n".join(self.lines).rstrip() + "\n"

    def _emit_sign_extend(self) -> None:
        f = _FunctionEmitter(self.fn("sign_extend"), "i32", [("i32", "value"), ("i32", "bits")], internal=True)
        f.block("entry")
        shift = f.binop("sub", "i32", "%bits", "1", "shift")
        mask = f.binop("shl", "i32", "1", shift, "mask")
        xored = f.binop("xor", "i32", "%value", mask, "xored")
        extended = f.binop("sub", "i32", xored, mask, "extended")
        f.ret("i32", extended)
        self.lines.extend(f.finish())

    def _emit_raise(self) -> None:
        f = _FunctionEmitter(self.fn("raise"), "void", [("ptr", "state"), ("i32", "cause")], internal=True)
        f.block("entry")
        f.store("i8", "1", self._trap_ptr(f, "%state"))
        f.store("i32", "%cause", self._field_ptr(f, "%state", 8, "trap.cause"))
        f.emit("ret void")
        self.lines.extend(f.finish())

    def _emit_write_reg(self) -> None:
        f = _FunctionEmitter(self.fn("write_reg"), "void", [("ptr", "state"), ("i32", "rd"), ("i32", "value")], internal=True)
        f.block("entry")
        idx = f.binop("and", "i32", "%rd", "31", "rd.idx")
        nonzero = f.icmp("ne", "i32", idx, "0", "rd.nonzero")
        f.cond_br(nonzero, "write", "done")
        f.block("write")
        f.store("i32", "%value", self._x_ptr(f, "%state", idx, hint="x"))
        f.br("done")
        f.block("done")
        f.emit("ret void")
        self.lines.extend(f.finish())

    def _emit_load_u8(self) -> None:
        f = _FunctionEmitter(self.fn("load_u8"), "i32", [("ptr", "state"), ("i32", "addr")], internal=True)
        f.block("entry")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", "%addr", size, "bad")
        f.cond_br(bad, "trap", "load")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "5")])
        f.ret("i32", "0")
        f.block("load")
        mem = f.load("ptr", self._field_ptr(f, "%state", 2, "mem.ptr"), "mem")
        ptr = f.gep("i8", mem, ["i32 %addr"], "byte.ptr")
        byte = f.load("i8", ptr, "byte")
        value = f.tmp("value")
        f.emit(f"{value} = zext i8 {byte} to i32")
        f.ret("i32", value)
        self.lines.extend(f.finish())

    def _emit_load_u16(self) -> None:
        f = _FunctionEmitter(self.fn("load_u16"), "i32", [("ptr", "state"), ("i32", "addr")], internal=True)
        f.block("entry")
        end = f.binop("add", "i32", "%addr", "1", "end")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", end, size, "bad")
        f.cond_br(bad, "trap", "load")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "5")])
        f.ret("i32", "0")
        f.block("load")
        b0 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", "%addr")], "b0")
        b1_addr = f.binop("add", "i32", "%addr", "1", "b1.addr")
        b1 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", b1_addr)], "b1")
        assert b0 is not None and b1 is not None
        b1_shift = f.binop("shl", "i32", b1, "8", "b1.shift")
        value = f.binop("or", "i32", b0, b1_shift, "value")
        f.ret("i32", value)
        self.lines.extend(f.finish())

    def _emit_load_u32(self) -> None:
        f = _FunctionEmitter(self.fn("load_u32"), "i32", [("ptr", "state"), ("i32", "addr")], internal=True)
        f.block("entry")
        end = f.binop("add", "i32", "%addr", "3", "end")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", end, size, "bad")
        f.cond_br(bad, "trap", "load")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "5")])
        f.ret("i32", "0")
        f.block("load")
        b0 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", "%addr")], "b0")
        b1_addr = f.binop("add", "i32", "%addr", "1", "b1.addr")
        b1 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", b1_addr)], "b1")
        b2_addr = f.binop("add", "i32", "%addr", "2", "b2.addr")
        b2 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", b2_addr)], "b2")
        b3_addr = f.binop("add", "i32", "%addr", "3", "b3.addr")
        b3 = f.call("i32", self.fn("load_u8"), [("ptr", "%state"), ("i32", b3_addr)], "b3")
        assert b0 is not None and b1 is not None and b2 is not None and b3 is not None
        b1_shift = f.binop("shl", "i32", b1, "8", "b1.shift")
        b2_shift = f.binop("shl", "i32", b2, "16", "b2.shift")
        b3_shift = f.binop("shl", "i32", b3, "24", "b3.shift")
        lo = f.binop("or", "i32", b0, b1_shift, "lo")
        hi = f.binop("or", "i32", b2_shift, b3_shift, "hi")
        value = f.binop("or", "i32", lo, hi, "value")
        f.ret("i32", value)
        self.lines.extend(f.finish())

    def _emit_store_u8(self) -> None:
        f = _FunctionEmitter(self.fn("store_u8"), "void", [("ptr", "state"), ("i32", "addr"), ("i32", "value")], internal=True)
        f.block("entry")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", "%addr", size, "bad")
        f.cond_br(bad, "trap", "store")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "7")])
        f.emit("ret void")
        f.block("store")
        mem = f.load("ptr", self._field_ptr(f, "%state", 2, "mem.ptr"), "mem")
        ptr = f.gep("i8", mem, ["i32 %addr"], "byte.ptr")
        byte = f.tmp("byte")
        f.emit(f"{byte} = trunc i32 %value to i8")
        f.store("i8", byte, ptr)
        f.emit("ret void")
        self.lines.extend(f.finish())

    def _emit_store_u16(self) -> None:
        f = _FunctionEmitter(self.fn("store_u16"), "void", [("ptr", "state"), ("i32", "addr"), ("i32", "value")], internal=True)
        f.block("entry")
        end = f.binop("add", "i32", "%addr", "1", "end")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", end, size, "bad")
        f.cond_br(bad, "trap", "store")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "7")])
        f.emit("ret void")
        f.block("store")
        f.call("void", self.fn("store_u8"), [("ptr", "%state"), ("i32", "%addr"), ("i32", "%value")])
        high = f.binop("lshr", "i32", "%value", "8", "high")
        addr1 = f.binop("add", "i32", "%addr", "1", "addr1")
        f.call("void", self.fn("store_u8"), [("ptr", "%state"), ("i32", addr1), ("i32", high)])
        f.emit("ret void")
        self.lines.extend(f.finish())

    def _emit_store_u32(self) -> None:
        f = _FunctionEmitter(self.fn("store_u32"), "void", [("ptr", "state"), ("i32", "addr"), ("i32", "value")], internal=True)
        f.block("entry")
        end = f.binop("add", "i32", "%addr", "3", "end")
        size = f.load("i32", self._field_ptr(f, "%state", 3, "mem.size"), "mem.size")
        bad = f.icmp("uge", "i32", end, size, "bad")
        f.cond_br(bad, "trap", "store")
        f.block("trap")
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "7")])
        f.emit("ret void")
        f.block("store")
        f.call("void", self.fn("store_u8"), [("ptr", "%state"), ("i32", "%addr"), ("i32", "%value")])
        for offset, shift in ((1, 8), (2, 16), (3, 24)):
            shifted = f.binop("lshr", "i32", "%value", str(shift), f"b{offset}")
            addr = f.binop("add", "i32", "%addr", str(offset), f"addr{offset}")
            f.call("void", self.fn("store_u8"), [("ptr", "%state"), ("i32", addr), ("i32", shifted)])
        f.emit("ret void")
        self.lines.extend(f.finish())

    def _emit_instruction_semantics(
        self,
        f: _FunctionEmitter,
        instruction: InstructionSpec,
        fields: dict[str, str],
        pc: str,
        next_pc: str,
        pc_written_slot: str,
        exit_label: str,
    ) -> None:
        name = instruction.instruction.name
        if name == "LUI":
            self._write_reg(f, fields["rd"], fields["imm"])
            f.br(exit_label)
            return
        if name == "AUIPC":
            value = f.binop("add", "i32", pc, fields["imm"], "auipc")
            self._write_reg(f, fields["rd"], value)
            f.br(exit_label)
            return
        if name == "JAL":
            self._emit_jump(f, fields["rd"], fields["imm"], 21, pc, next_pc, pc_written_slot, exit_label)
            return
        if name == "JALR":
            self._emit_jalr(f, fields, pc, next_pc, pc_written_slot, exit_label)
            return
        if name in {"BEQ", "BNE", "BLT", "BGE", "BLTU", "BGEU"}:
            self._emit_branch(f, name, fields, pc, pc_written_slot, exit_label)
            return
        if name in {"LB", "LH", "LW", "LBU", "LHU"}:
            self._emit_load_instruction(f, name, fields, exit_label)
            return
        if name in {"SB", "SH", "SW"}:
            self._emit_store_instruction(f, name, fields, exit_label)
            return
        if name in {"ADDI", "SLTI", "SLTIU", "XORI", "ORI", "ANDI"}:
            self._emit_alu_imm(f, name, fields)
            f.br(exit_label)
            return
        if name in {"SLLI", "SRLI", "SRAI"}:
            self._emit_shift_imm(f, name, fields)
            f.br(exit_label)
            return
        if name in {"ADD", "SUB", "SLL", "SLT", "SLTU", "XOR", "SRL", "SRA", "OR", "AND"}:
            self._emit_alu_reg(f, name, fields)
            f.br(exit_label)
            return
        if name == "FENCE":
            pred = f.binop("shl", "i32", fields["pred"], "4", "pred")
            value = f.binop("or", "i32", pred, fields["succ"], "fence")
            f.store("i32", value, self._fence_ptr(f, "%state", "0", hint="fence0"))
            f.br(exit_label)
            return
        if name == "ECALL":
            f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "11")])
            f.br(exit_label)
            return
        if name == "EBREAK":
            f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "3")])
            f.br(exit_label)
            return
        if name == "MRET":
            f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "2")])
            f.br(exit_label)
            return
        if name == "WFI":
            f.br(exit_label)
            return
        raise CoreDSLLoweringError(f"RV32I LLVM ISS does not implement instruction '{name}'")

    def _emit_jump(self, f: _FunctionEmitter, rd: str, imm: str, bits: int, pc: str, link_value: str, pc_written_slot: str, exit_label: str) -> None:
        offset = self._sign_extend(f, imm, bits)
        misalign_bits = f.binop("and", "i32", offset, "3", "misalign.bits")
        misaligned = f.icmp("ne", "i32", misalign_bits, "0", "misaligned")
        bad_label = f.label("jump.bad")
        ok_label = f.label("jump.ok")
        f.cond_br(misaligned, bad_label, ok_label)
        f.block(bad_label)
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "0")])
        f.br(exit_label)
        f.block(ok_label)
        self._write_reg(f, rd, link_value)
        target = f.binop("add", "i32", pc, offset, "jump.target")
        f.store("i32", target, self._pc_ptr(f, "%state"))
        f.store("i1", "true", pc_written_slot)
        f.br(exit_label)

    def _emit_jalr(self, f: _FunctionEmitter, fields: dict[str, str], pc: str, next_pc: str, pc_written_slot: str, exit_label: str) -> None:
        base = self._load_reg(f, fields["rs1"])
        offset = self._sign_extend(f, fields["imm"], 12)
        raw_target = f.binop("add", "i32", base, offset, "jalr.raw")
        target = f.binop("and", "i32", raw_target, "-2", "jalr.target")
        misalign_bits = f.binop("and", "i32", target, "3", "misalign.bits")
        misaligned = f.icmp("ne", "i32", misalign_bits, "0", "misaligned")
        bad_label = f.label("jalr.bad")
        ok_label = f.label("jalr.ok")
        f.cond_br(misaligned, bad_label, ok_label)
        f.block(bad_label)
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "0")])
        f.br(exit_label)
        f.block(ok_label)
        self._write_reg(f, fields["rd"], next_pc)
        f.store("i32", target, self._pc_ptr(f, "%state"))
        f.store("i1", "true", pc_written_slot)
        f.br(exit_label)

    def _emit_branch(self, f: _FunctionEmitter, name: str, fields: dict[str, str], pc: str, pc_written_slot: str, exit_label: str) -> None:
        lhs = self._load_reg(f, fields["rs1"])
        rhs = self._load_reg(f, fields["rs2"])
        predicate = {
            "BEQ": "eq",
            "BNE": "ne",
            "BLT": "slt",
            "BGE": "sge",
            "BLTU": "ult",
            "BGEU": "uge",
        }[name]
        taken = f.icmp(predicate, "i32", lhs, rhs, "branch.taken")
        taken_label = f.label("branch.taken")
        f.cond_br(taken, taken_label, exit_label)
        f.block(taken_label)
        offset = self._sign_extend(f, fields["imm"], 13)
        misalign_bits = f.binop("and", "i32", offset, "3", "misalign.bits")
        misaligned = f.icmp("ne", "i32", misalign_bits, "0", "misaligned")
        bad_label = f.label("branch.bad")
        ok_label = f.label("branch.ok")
        f.cond_br(misaligned, bad_label, ok_label)
        f.block(bad_label)
        f.call("void", self.fn("raise"), [("ptr", "%state"), ("i32", "0")])
        f.br(exit_label)
        f.block(ok_label)
        target = f.binop("add", "i32", pc, offset, "branch.target")
        f.store("i32", target, self._pc_ptr(f, "%state"))
        f.store("i1", "true", pc_written_slot)
        f.br(exit_label)

    def _emit_load_instruction(self, f: _FunctionEmitter, name: str, fields: dict[str, str], exit_label: str) -> None:
        base = self._load_reg(f, fields["rs1"])
        offset = self._sign_extend(f, fields["imm"], 12)
        addr = f.binop("add", "i32", base, offset, "load.addr")
        helper = {"LB": "load_u8", "LH": "load_u16", "LW": "load_u32", "LBU": "load_u8", "LHU": "load_u16"}[name]
        value = f.call("i32", self.fn(helper), [("ptr", "%state"), ("i32", addr)], "load.value")
        assert value is not None
        if name == "LB":
            value = self._sign_extend(f, value, 8)
        elif name == "LH":
            value = self._sign_extend(f, value, 16)
        ok_label = f.label("load.ok")
        trap = f.load("i8", self._trap_ptr(f, "%state"), "trap")
        ok = f.icmp("eq", "i8", trap, "0", "load.ok")
        f.cond_br(ok, ok_label, exit_label)
        f.block(ok_label)
        self._write_reg(f, fields["rd"], value)
        f.br(exit_label)

    def _emit_store_instruction(self, f: _FunctionEmitter, name: str, fields: dict[str, str], exit_label: str) -> None:
        base = self._load_reg(f, fields["rs1"])
        offset = self._sign_extend(f, fields["imm"], 12)
        addr = f.binop("add", "i32", base, offset, "store.addr")
        value = self._load_reg(f, fields["rs2"])
        helper = {"SB": "store_u8", "SH": "store_u16", "SW": "store_u32"}[name]
        f.call("void", self.fn(helper), [("ptr", "%state"), ("i32", addr), ("i32", value)])
        f.br(exit_label)

    def _emit_alu_imm(self, f: _FunctionEmitter, name: str, fields: dict[str, str]) -> None:
        lhs = self._load_reg(f, fields["rs1"])
        rhs = self._sign_extend(f, fields["imm"], 12)
        if name == "ADDI":
            value = f.binop("add", "i32", lhs, rhs, "addi")
        elif name == "SLTI":
            value = self._bool_to_i32(f, f.icmp("slt", "i32", lhs, rhs, "slti"))
        elif name == "SLTIU":
            value = self._bool_to_i32(f, f.icmp("ult", "i32", lhs, rhs, "sltiu"))
        elif name == "XORI":
            value = f.binop("xor", "i32", lhs, rhs, "xori")
        elif name == "ORI":
            value = f.binop("or", "i32", lhs, rhs, "ori")
        elif name == "ANDI":
            value = f.binop("and", "i32", lhs, rhs, "andi")
        else:
            raise CoreDSLLoweringError(f"unsupported RV32I LLVM immediate op '{name}'")
        self._write_reg(f, fields["rd"], value)

    def _emit_shift_imm(self, f: _FunctionEmitter, name: str, fields: dict[str, str]) -> None:
        lhs = self._load_reg(f, fields["rs1"])
        shamt = f.binop("and", "i32", fields["shamt"], "31", "shamt")
        op = {"SLLI": "shl", "SRLI": "lshr", "SRAI": "ashr"}[name]
        value = f.binop(op, "i32", lhs, shamt, name.lower())
        self._write_reg(f, fields["rd"], value)

    def _emit_alu_reg(self, f: _FunctionEmitter, name: str, fields: dict[str, str]) -> None:
        lhs = self._load_reg(f, fields["rs1"])
        rhs = self._load_reg(f, fields["rs2"])
        if name == "ADD":
            value = f.binop("add", "i32", lhs, rhs, "add")
        elif name == "SUB":
            value = f.binop("sub", "i32", lhs, rhs, "sub")
        elif name == "SLL":
            value = f.binop("shl", "i32", lhs, f.binop("and", "i32", rhs, "31", "shamt"), "sll")
        elif name == "SLT":
            value = self._bool_to_i32(f, f.icmp("slt", "i32", lhs, rhs, "slt"))
        elif name == "SLTU":
            value = self._bool_to_i32(f, f.icmp("ult", "i32", lhs, rhs, "sltu"))
        elif name == "XOR":
            value = f.binop("xor", "i32", lhs, rhs, "xor")
        elif name == "SRL":
            value = f.binop("lshr", "i32", lhs, f.binop("and", "i32", rhs, "31", "shamt"), "srl")
        elif name == "SRA":
            value = f.binop("ashr", "i32", lhs, f.binop("and", "i32", rhs, "31", "shamt"), "sra")
        elif name == "OR":
            value = f.binop("or", "i32", lhs, rhs, "or")
        elif name == "AND":
            value = f.binop("and", "i32", lhs, rhs, "and")
        else:
            raise CoreDSLLoweringError(f"unsupported RV32I LLVM register op '{name}'")
        self._write_reg(f, fields["rd"], value)

    def _emit_field_extract(self, f: _FunctionEmitter, instr: str, field: FieldSpec) -> str:
        result: str | None = None
        for segment in field.segments:
            piece = f.binop("lshr", "i32", instr, str(segment.instr_low), f"{field.name}.shift")
            mask = (1 << segment.width) - 1
            piece = f.binop("and", "i32", piece, str(mask), f"{field.name}.mask")
            if segment.logical_low:
                piece = f.binop("shl", "i32", piece, str(segment.logical_low), f"{field.name}.place")
            result = piece if result is None else f.binop("or", "i32", result, piece, f"{field.name}.merge")
        return result or "0"

    def _sign_extend(self, f: _FunctionEmitter, value: str, bits: int) -> str:
        result = f.call("i32", self.fn("sign_extend"), [("i32", value), ("i32", str(bits))], "sx")
        assert result is not None
        return result

    def _load_reg(self, f: _FunctionEmitter, index: str) -> str:
        idx = f.binop("and", "i32", index, "31", "reg.idx")
        return f.load("i32", self._x_ptr(f, "%state", idx, hint="x"), "reg")

    def _write_reg(self, f: _FunctionEmitter, rd: str, value: str) -> None:
        f.call("void", self.fn("write_reg"), [("ptr", "%state"), ("i32", rd), ("i32", value)])

    def _bool_to_i32(self, f: _FunctionEmitter, value: str) -> str:
        result = f.tmp("bool.i32")
        f.emit(f"{result} = zext i1 {value} to i32")
        return result

    def _field_ptr(self, f: _FunctionEmitter, state: str, field_index: int, hint: str) -> str:
        return f.gep(self.state_type, state, ["i32 0", f"i32 {field_index}"], hint)

    def _pc_ptr(self, f: _FunctionEmitter, state: str) -> str:
        return self._field_ptr(f, state, 1, "pc.ptr")

    def _trap_ptr(self, f: _FunctionEmitter, state: str) -> str:
        return self._field_ptr(f, state, 7, "trap.ptr")

    def _x_ptr(self, f: _FunctionEmitter, state: str, index: str, *, hint: str) -> str:
        return f.gep(self.state_type, state, ["i32 0", "i32 0", f"i32 {index}"], hint)

    def _fence_ptr(self, f: _FunctionEmitter, state: str, index: str, *, hint: str) -> str:
        return f.gep(self.state_type, state, ["i32 0", "i32 4", f"i32 {index}"], hint)


def _name_part(value: str) -> str:
    """Return a conservative component for LLVM temporary and label names."""

    chars = [char if char.isalnum() or char == "_" else "_" for char in value]
    return "_".join("".join(chars).split()) or "value"


__all__ = ["generate_rv32i_llvm_iss"]
