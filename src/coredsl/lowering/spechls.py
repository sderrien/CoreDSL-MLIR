"""Lower structured CoreDSL ISS MLIR to SpecHLS graph MLIR.

Role:
Translate the typed `rv32i_run` structured simulator function emitted by the
CoreDSL frontend into a single `spechls.kernel` graph.  Architectural vector
state is represented as `!spechls.array`, loop-carried state is represented by
`spechls.mu`, array reads/writes become `spechls.load`/`spechls.alpha`, and
CoreDSL value muxes become `spechls.gamma`.

Goal:
Provide an inspectable SpecHLS artifact for the CoreDSL/RV32I flow without using
regexes or printed MLIR parsing.  The lowering is intentionally strict: if the
source function still contains unsupported structured control or CoreDSL ops, it
fails with a diagnostic instead of dropping behavior or changing the input
problem.
"""

from __future__ import annotations

from dataclasses import dataclass
from typing import Sequence

from spechls.dialect import AlphaOp as SpecHLSAlphaOp
from spechls.dialect import ArrayType as SpecHLSArrayType
from spechls.dialect import ExitOp as SpecHLSExitOp
from spechls.dialect import GammaOp as SpecHLSGammaOp
from spechls.dialect import KernelOp as SpecHLSKernelOp
from spechls.dialect import LoadOp as SpecHLSLoadOp
from spechls.dialect import MuOp as SpecHLSMuOp
from spechls.dialect import CommitOp as SpecHLSCommitOp
from spechls.dialect import StructType as SpecHLSStructType
from spechls.dialect import TaskOp as SpecHLSTaskOp
from spechls.transforms import ExtractTasksPass
from xdsl.context import Context
from xdsl.dialects import arith, comb, func, scf, vector
from xdsl.dialects.builtin import ArrayAttr, DenseIntOrFPElementsAttr, FunctionType, IndexType, IntAttr, IntegerAttr, IntegerType, ModuleOp, StringAttr, VectorType, i1, i32
from xdsl.ir import Attribute, Block, Operation, Region, SSAValue
from xdsl.passes import ModulePass

from coredsl.ir.dialect import EncoderOp, ExtractMatchAnyOp, SelectNOp, StateReadOp, StateUpdateOp


class CoreDSLSpecHLSLoweringError(ValueError):
    """Raised when structured CoreDSL cannot be represented as SpecHLS.

    Role:
    Make lowering failures explicit and specific to the CoreDSL-to-SpecHLS bridge.

    Goal:
    Avoid silent fallbacks that skip unsupported operations or emit a partial graph.
    """


def _state_vector_lanes(op: StateReadOp | StateUpdateOp) -> int:
    """Return the contiguous vector lane count on a CoreDSL state operation.

    Role:
    Mirror the CoreDSL state-op convention where the absence of the `lanes`
    property means a scalar single-lane read or write.

    Goal:
    Keep vector-mode memory lowering centralized so `state.read` and
    `state.update` agree on how many adjacent SpecHLS array lanes to access.
    """

    if op.lanes is None:
        return 1
    return int(op.lanes.data)


def _array_type_from_vector(ty: VectorType) -> SpecHLSArrayType:
    """Convert a rank-1 architectural vector state type to `!spechls.array`.

    Role:
    Map CoreDSL value-semantic architectural arrays such as `vector<32xi32>` and
    `vector<4294967296xi8>` into the array type expected by SpecHLS load/alpha.

    Goal:
    Convert persistent state while leaving transient byte-pack vectors untouched.
    """

    if ty.get_num_dims() != 1:
        raise CoreDSLSpecHLSLoweringError("SpecHLS state arrays require rank-1 vectors")
    return SpecHLSArrayType(ty.element_type, int(ty.get_shape()[0]))


def _signature_type_to_spechls(ty: Attribute) -> Attribute:
    """Convert one function boundary type for the SpecHLS kernel signature.

    Role:
    Treat vectors at the `rv32i_run` interface as architectural state arrays while
    preserving scalar control and integer state types.

    Goal:
    Keep the boundary conversion explicit and narrow; transient vector operations
    inside the kernel keep their original `vector<...>` types.
    """

    if isinstance(ty, VectorType):
        return _array_type_from_vector(ty)
    if isinstance(ty, IndexType):
        return i32
    return ty


def _owner_op(value: SSAValue) -> Operation | None:
    """Return the operation defining an SSA value if it has one.

    Role:
    Support precise diagnostics for return values and while results during graph
    lowering.

    Goal:
    Avoid relying on printed SSA names when deciding whether a value comes from the
    target `scf.while` operation.
    """

    owner = getattr(value, "owner", None)
    return owner if isinstance(owner, Operation) else None


class _KernelLowerer:
    """Stateful builder for one `func.func @rv32i_run` to `spechls.kernel`.

    Role:
    Maintain the SSA value map from source CoreDSL/SCF values to newly-created
    SpecHLS/generic values while cloning and legalizing operations in dominance
    order.

    Goal:
    Keep all transformation decisions typed and local to the function being
    lowered, including cyclic `spechls.mu` operand patching.
    """

    def __init__(self, run_func: func.FuncOp):
        self.run_func = run_func
        self.block = Block(arg_types=[_signature_type_to_spechls(ty) for ty in run_func.function_type.inputs.data])
        self.value_map: dict[SSAValue, SSAValue] = {}
        self.vector_lanes: dict[SSAValue, tuple[SSAValue, ...]] = {}
        self.gamma_index = 0
        self.gamma_selectors: list[SSAValue] = []

    def lower(self) -> SpecHLSKernelOp:
        """Build the SpecHLS kernel for the configured run function.

        Role:
        Convert function arguments, pre-loop constants, the single `scf.while`, and
        the final `func.return` into one graph block terminated by `spechls.exit`.

        Goal:
        Preserve `scf.while` semantics: `spechls.mu` carries current loop state,
        the after-region computes next state, and `spechls.exit` returns the
        current state when the while condition becomes false.
        """

        entry = self.run_func.body.block
        for old_arg, new_arg in zip(entry.args, self.block.args, strict=True):
            self.value_map[old_arg] = new_arg

        while_op = self._find_single_while()
        return_op = self._find_single_return()

        for op in entry.ops:
            if op is while_op:
                break
            self._lower_non_control_op(op)

        active, exit_values, next_values, mu_ops = self._lower_while(while_op, return_op)
        for mu, next_value in zip(mu_ops, next_values, strict=True):
            mu.operands[1] = next_value

        self._append_gamma_profile_task()
        exit_guard = self._invert_i1(active)
        self._append(SpecHLSExitOp(exit_guard, exit_values))

        kernel_type = FunctionType.from_lists(
            [arg.type for arg in self.block.args],
            [_signature_type_to_spechls(ty) for ty in self.run_func.function_type.outputs.data],
        )
        return SpecHLSKernelOp(self.run_func.sym_name.data, kernel_type, Region(self.block))

    def _append_gamma_profile_task(self) -> None:
        """Wrap the kernel's real gamma selectors in one task/commit observation boundary.

        Role:
        Materialize a SpecHLS task executed once per ISS kernel iteration so the
        task-based gamma instrumentation pass can assign profiling IDs and insert
        its trace call before a valid `spechls.commit` terminator.

        Goal:
        Preserve the direct CoreDSL loop data path while exposing the same selector
        values through the task/commit model expected by SpecHLS profiling passes.
        """

        if not self.gamma_selectors:
            return
        task_block = Block(arg_types=[selector.type for selector in self.gamma_selectors])
        mirrored: list[SSAValue] = []
        for index, selector in enumerate(task_block.args):
            if not isinstance(selector.type, IntegerType):
                raise CoreDSLSpecHLSLoweringError("gamma profiling task selectors must be integer typed")
            zero = arith.ConstantOp.from_int_and_width(0, selector.type)
            task_block.add_op(zero)
            mirror = SpecHLSGammaOp(f"profile_gamma_{index}", selector, [selector, zero.result])
            task_block.add_op(mirror)
            mirrored.append(mirror.result)
        enabled = arith.ConstantOp.from_int_and_width(1, i1)
        task_block.add_op(enabled)
        task_block.add_op(SpecHLSCommitOp([enabled.result, *mirrored]))
        field_names = [StringAttr("enable"), *(StringAttr(f"gamma_{index}") for index in range(len(mirrored)))]
        field_types = [i1, *(value.type for value in mirrored)]
        task_type = SpecHLSStructType(f"{self.run_func.sym_name.data}_profile_commit", field_names, field_types)
        task = SpecHLSTaskOp(task_type, f"{self.run_func.sym_name.data}_gamma_profile", self.gamma_selectors, Region(task_block))
        self._append(task)

    def _find_single_while(self) -> scf.WhileOp:
        """Return the single top-level `scf.while` in the run function.

        Role:
        Identify the loop that represents repeated ISS steps.

        Goal:
        Fail explicitly if the structured ISS shape changes before a matching
        SpecHLS lowering is implemented.
        """

        whiles = [op for op in self.run_func.body.block.ops if isinstance(op, scf.WhileOp)]
        if len(whiles) != 1:
            raise CoreDSLSpecHLSLoweringError(f"expected exactly one scf.while in {self.run_func.sym_name.data}, got {len(whiles)}")
        return whiles[0]

    def _find_single_return(self) -> func.ReturnOp:
        """Return the single function return after the ISS loop.

        Role:
        Locate the values that define the public kernel result contract.

        Goal:
        Preserve the existing `rv32i_run` return order instead of reconstructing it
        from state names or printed IR.
        """

        returns = [op for op in self.run_func.body.block.ops if isinstance(op, func.ReturnOp)]
        if len(returns) != 1:
            raise CoreDSLSpecHLSLoweringError(f"expected exactly one func.return in {self.run_func.sym_name.data}, got {len(returns)}")
        return returns[0]

    def _lower_while(
        self,
        while_op: scf.WhileOp,
        return_op: func.ReturnOp,
    ) -> tuple[SSAValue, tuple[SSAValue, ...], tuple[SSAValue, ...], tuple[SpecHLSMuOp, ...]]:
        """Lower the SCF while loop to mu nodes plus one next-state graph.

        Role:
        Convert loop initial operands to `spechls.mu`, clone the before-region
        condition graph from mu results, clone the after-region step graph from the
        condition payload values, and collect next-state values from `scf.yield`.

        Goal:
        Represent the cyclic graph using typed SSA mutation: mu loop operands are
        created with same-typed placeholders and patched to the after-region yield
        values after those values exist.
        """

        mu_ops: list[SpecHLSMuOp] = []
        for index, init in enumerate(while_op.arguments):
            init_value = self._lookup(init)
            mu = SpecHLSMuOp(f"mu_{index}", init_value, init_value)
            self._append(mu)
            mu.result.name_hint = getattr(init, "name_hint", None)
            mu_ops.append(mu)
            self.value_map[while_op.before_region.block.args[index]] = mu.result
            self.value_map[while_op.results[index]] = mu.result

        condition = self._lower_before_region(while_op)
        for block_arg, condition_arg in zip(while_op.after_region.block.args, condition.args, strict=True):
            self.value_map[block_arg] = self._lookup(condition_arg)

        next_values = self._lower_after_region(while_op)
        exit_values = self._exit_values_for_return(while_op, condition, return_op)
        return self._lookup(condition.condition), exit_values, next_values, tuple(mu_ops)

    def _lower_before_region(self, while_op: scf.WhileOp) -> scf.ConditionOp:
        """Clone the while before-region computations into the kernel block.

        Role:
        Materialize the active/continue predicate from the current mu values and
        return the typed `scf.condition` terminator as the semantic boundary.

        Goal:
        Use the condition operand and payload operands structurally rather than
        assuming a particular boolean expression or state order.
        """

        terminator = while_op.before_region.block.last_op
        if not isinstance(terminator, scf.ConditionOp):
            raise CoreDSLSpecHLSLoweringError("scf.while before-region must terminate with scf.condition")
        for op in while_op.before_region.block.ops:
            if op is terminator:
                break
            self._lower_non_control_op(op)
        return terminator

    def _lower_after_region(self, while_op: scf.WhileOp) -> tuple[SSAValue, ...]:
        """Clone the while after-region computations and return yielded values.

        Role:
        Materialize one ISS step graph from after-region block arguments to the
        `scf.yield` next-state operands.

        Goal:
        Keep loop-carried state order exactly as defined by the source `scf.while`.
        """

        terminator = while_op.after_region.block.last_op
        if not isinstance(terminator, scf.YieldOp):
            raise CoreDSLSpecHLSLoweringError("scf.while after-region must terminate with scf.yield")
        for op in while_op.after_region.block.ops:
            if op is terminator:
                break
            self._lower_non_control_op(op)
        return tuple(self._lookup(value) for value in terminator.arguments)

    def _exit_values_for_return(
        self,
        while_op: scf.WhileOp,
        condition: scf.ConditionOp,
        return_op: func.ReturnOp,
    ) -> tuple[SSAValue, ...]:
        """Return the SpecHLS exit payload matching `func.return` semantics.

        Role:
        Translate returned `scf.while` results into the corresponding current-state
        values carried by `scf.condition` when the loop exits.

        Goal:
        Preserve SCF termination semantics where a false while condition returns
        condition payload values, not the already-computed next-state graph.
        """

        exit_values: list[SSAValue] = []
        while_results = list(while_op.results)
        condition_args = list(condition.args)
        for value in return_op.arguments:
            owner = _owner_op(value)
            if owner is while_op:
                index = while_results.index(value)
                exit_values.append(self._lookup(condition_args[index]))
            else:
                exit_values.append(self._lookup(value))
        return tuple(exit_values)

    def _lower_non_control_op(self, op: Operation) -> None:
        """Lower or clone one side-effect-free operation into the kernel block.

        Role:
        Dispatch CoreDSL state/decode/mux operations to SpecHLS equivalents while
        cloning ordinary arithmetic, comb, and transient vector operations.

        Goal:
        Keep the lowering strict and typed; unsupported CoreDSL or structured
        control operations produce an explicit error.
        """

        if isinstance(op, StateReadOp):
            self._lower_state_read(op)
            return
        if isinstance(op, StateUpdateOp):
            self._lower_state_update(op)
            return
        if isinstance(op, SelectNOp):
            self._lower_selectn(op)
            return
        if isinstance(op, EncoderOp):
            self._lower_encoder(op)
            return
        if isinstance(op, ExtractMatchAnyOp):
            self._lower_extract_match_any(op)
            return
        if isinstance(op, arith.ConstantOp) and isinstance(op.result.type, IndexType):
            self._lower_index_constant(op)
            return
        if isinstance(op, arith.IndexCastOp):
            self._lower_index_cast(op)
            return
        if isinstance(op, (arith.AddiOp, arith.SubiOp, arith.MuliOp)) and isinstance(op.result.type, IndexType):
            self._lower_index_arithmetic(op)
            return
        if isinstance(op, arith.ConstantOp) and isinstance(op.result.type, VectorType):
            self._lower_vector_constant(op)
            return
        if isinstance(op, vector.InsertOp):
            self._lower_vector_insert(op)
            return
        if isinstance(op, vector.ExtractOp):
            self._lower_vector_extract(op)
            return
        if isinstance(op, (scf.WhileOp, scf.ConditionOp, scf.YieldOp, func.ReturnOp)):
            raise CoreDSLSpecHLSLoweringError(f"unsupported structured control op in SpecHLS lowering: {op.name}")
        if op.regions:
            raise CoreDSLSpecHLSLoweringError(f"unsupported nested-region op in SpecHLS lowering: {op.name}")
        if str(op.name).startswith("coredsl."):
            raise CoreDSLSpecHLSLoweringError(f"unsupported CoreDSL op in SpecHLS lowering: {op.name}")

        cloned = op.clone(value_mapper=self.value_map)
        if any(isinstance(operand.type, (SpecHLSArrayType, VectorType)) for operand in cloned.operands):
            raise CoreDSLSpecHLSLoweringError(f"generic op {op.name} cannot consume SpecHLS array values")
        if any(isinstance(result.type, VectorType) for result in cloned.results):
            raise CoreDSLSpecHLSLoweringError(f"generic op {op.name} cannot produce transient vector values")
        self._append(cloned)
        for old, new in zip(op.results, cloned.results, strict=True):
            self.value_map[old] = new

    def _lower_state_read(self, op: StateReadOp) -> None:
        """Lower `coredsl.state.read` to scalar passthrough or SpecHLS loads.

        Role:
        Preserve value-semantic CoreDSL state reads for scalar state and array
        state, including contiguous vector-mode memory fetch/load operations.

        Goal:
        Emit explicit `spechls.load` nodes for architectural arrays and represent
        transient multi-lane reads as typed scalar lane tuples, not `vector` IR.
        """

        state = self._lookup(op.state)
        guard = self._lookup(op.guard) if op.guard is not None else None
        passthru = self._lookup(op.passthru) if op.passthru is not None else None

        if not isinstance(state.type, SpecHLSArrayType):
            if op.index is not None:
                raise CoreDSLSpecHLSLoweringError("scalar state.read must not have an index after type conversion")
            value = state
            if guard is not None:
                if passthru is None:
                    raise CoreDSLSpecHLSLoweringError("guarded scalar state.read requires passthru")
                value = self._gamma(guard, [passthru, state])
            self.value_map[op.value] = value
            return

        if op.index is None:
            raise CoreDSLSpecHLSLoweringError("array state.read requires an index")
        index = self._array_index(self._lookup(op.index))
        lanes = _state_vector_lanes(op)
        if lanes == 1:
            load = SpecHLSLoadOp(state, index)
            self._append(load)
            value = load.result
        else:
            lane_values = self._load_vector_lanes(state, index, lanes, op.value.type)
            if guard is not None:
                if passthru is None:
                    raise CoreDSLSpecHLSLoweringError("guarded array state.read requires passthru")
                lane_values = tuple(
                    self._gamma(guard, [self._vector_lane(passthru, offset), lane])
                    for offset, lane in enumerate(lane_values)
                )
            self.vector_lanes[op.value] = lane_values
            return
        if guard is not None:
            if passthru is None:
                raise CoreDSLSpecHLSLoweringError("guarded array state.read requires passthru")
            value = self._gamma(guard, [passthru, value])
        self.value_map[op.value] = value

    def _lower_state_update(self, op: StateUpdateOp) -> None:
        """Lower `coredsl.state.update` to alpha chains or scalar gamma muxes.

        Role:
        Convert CoreDSL value-semantic state writes into SpecHLS graph updates while
        preserving explicit guards and contiguous vector-mode memory writes.

        Goal:
        Avoid side effects: every update produces a new SSA state value, just as the
        CoreDSL state operation did.
        """

        state = self._lookup(op.state)
        guard = self._lookup(op.guard) if op.guard is not None else None

        if not isinstance(state.type, SpecHLSArrayType):
            if op.index is not None:
                raise CoreDSLSpecHLSLoweringError("scalar state.update must not have an index after type conversion")
            value = self._lookup(op.value)
            self.value_map[op.out] = value if guard is None else self._gamma(guard, [state, value])
            return

        if op.index is None:
            raise CoreDSLSpecHLSLoweringError("array state.update requires an index")
        index = self._array_index(self._lookup(op.index))
        write_guard = guard if guard is not None else self._constant(1, i1)
        lanes = _state_vector_lanes(op)
        if lanes == 1:
            value = self._lookup(op.value)
            alpha = SpecHLSAlphaOp(state, index, value, write_guard)
            self._append(alpha)
            self.value_map[op.out] = alpha.result
            return

        current = state
        for offset in range(lanes):
            lane = self._vector_lane(op.value, offset)
            lane_index = self._index_with_offset(index, offset)
            alpha = SpecHLSAlphaOp(current, lane_index, lane, write_guard)
            self._append(alpha)
            current = alpha.result
        self.value_map[op.out] = current

    def _lower_selectn(self, op: SelectNOp) -> None:
        """Lower an indexed CoreDSL n-way select to `spechls.gamma`.

        Role:
        Preserve the `selectn` contract where selector value `i` chooses data input
        `i`, including array-valued muxes such as selected memory update chains.

        Goal:
        Use SpecHLS's graph-level mux primitive instead of carrying CoreDSL mux ops
        into the final artifact.
        """

        selector = self._lookup(op.selector)
        values = [self._lookup(value) for value in op.values]
        self.value_map[op.result] = self._gamma(selector, values)

    def _lower_encoder(self, op: EncoderOp) -> None:
        """Lower CoreDSL priority encoding to ordinary `arith.select` logic.

        Role:
        Implement `encoder(g0, g1, ...)` as selector `0` when no guard is true and
        selector `i + 1` for the first true guard.

        Goal:
        Remove the CoreDSL-specific helper while preserving priority semantics in a
        typed, generic SSA form that can feed `spechls.gamma`.
        """

        current = self._constant(0, op.result.type)
        guards = [self._lookup(guard) for guard in op.guards]
        for index in reversed(range(len(guards))):
            encoded = self._constant(index + 1, op.result.type)
            selected = arith.SelectOp(guards[index], encoded, current)
            self._append(selected)
            current = selected.result
        self.value_map[op.result] = current

    def _lower_extract_match_any(self, op: ExtractMatchAnyOp) -> None:
        """Lower fused CoreDSL decode membership to comb/arith operations.

        Role:
        Expand `extract_match_any(input[low, high) in cases)` into a typed bit
        extract followed by equality comparisons and OR reduction.

        Goal:
        Remove CoreDSL decode ops from the SpecHLS artifact without inspecting or
        rewriting printed MLIR.
        """

        low = int(op.low.value.data)
        high = int(op.high.value.data)
        width = high - low
        extracted_type = IntegerType(width)
        extract = comb.ExtractOp(self._lookup(op.input), IntegerAttr(low, i32), extracted_type)
        self._append(extract)
        result: SSAValue | None = None
        for case in op.cases.data:
            const = arith.ConstantOp(IntegerAttr(int(case.value.value.data), extracted_type, truncate_bits=True), extracted_type)
            self._append(const)
            eq = arith.CmpiOp(extract.result, const.result, "eq")
            self._append(eq)
            if result is None:
                result = eq.result
            else:
                any_match = arith.OrIOp(result, eq.result, i1)
                self._append(any_match)
                result = any_match.result
        if result is None:
            raise CoreDSLSpecHLSLoweringError("extract_match_any requires at least one case")
        self.value_map[op.result] = result

    def _load_vector_lanes(self, array: SSAValue, index: SSAValue, lanes: int, result_type: Attribute) -> tuple[SSAValue, ...]:
        """Build typed scalar lanes from adjacent SpecHLS array loads.

        Role:
        Implement CoreDSL vector-mode reads such as `%MEM[%pc x 4]` as individual
        `spechls.load` nodes packed into the existing transient vector type.

        Goal:
        Remove upstream `vector` operations before serialization because the
        SpecHLS optimizer does not register the vector dialect.
        """

        if not isinstance(result_type, VectorType):
            raise CoreDSLSpecHLSLoweringError("vector-mode state.read result must be a vector")
        lane_values: list[SSAValue] = []
        for offset in range(lanes):
            lane_index = self._index_with_offset(index, offset)
            load = SpecHLSLoadOp(array, lane_index)
            self._append(load)
            lane_values.append(load.result)
        return tuple(lane_values)

    def _lower_vector_insert(self, op: vector.InsertOp) -> None:
        """Lower one static vector insert by replacing one scalar lane mapping."""

        offset = self._static_vector_offset(op)
        source = self._lookup(op.source)
        lanes = list(self._vector_lanes(op.dest))
        if offset >= len(lanes):
            raise CoreDSLSpecHLSLoweringError(f"vector.insert lane {offset} exceeds {len(lanes)} lanes")
        lanes[offset] = source
        self.vector_lanes[op.result] = tuple(lanes)

    def _lower_vector_constant(self, op: arith.ConstantOp) -> None:
        """Expand a rank-1 integer vector constant into scalar lane constants."""

        vector_type = op.result.type
        assert isinstance(vector_type, VectorType)
        if not isinstance(op.value, DenseIntOrFPElementsAttr) or not isinstance(vector_type.element_type, (IntegerType, IndexType)):
            raise CoreDSLSpecHLSLoweringError("SpecHLS lowering supports only integer dense vector constants")
        values = op.value.get_values()
        if vector_type.get_num_dims() != 1 or len(values) != vector_type.get_shape()[0]:
            raise CoreDSLSpecHLSLoweringError("vector constant element count does not match its type")
        self.vector_lanes[op.result] = tuple(self._constant(int(value), vector_type.element_type) for value in values)

    def _lower_index_constant(self, op: arith.ConstantOp) -> None:
        """Represent an MLIR index constant as an RV32 unsigned integer constant."""

        value = op.value
        if not isinstance(value, IntegerAttr):
            raise CoreDSLSpecHLSLoweringError("SpecHLS lowering supports only integer index constants")
        self.value_map[op.result] = self._constant(int(value.value.data), i32)

    def _lower_index_cast(self, op: arith.IndexCastOp) -> None:
        """Eliminate index casts while preserving integer widths at the C++ boundary."""

        value = self._lookup(op.input)
        if isinstance(op.result.type, IndexType):
            if isinstance(value.type, IntegerType) and int(value.type.width.data) < 32:
                extend = arith.ExtUIOp(value, i32)
                self._append(extend)
                value = extend.result
            self.value_map[op.result] = value
            return
        if isinstance(op.input.type, IndexType) and isinstance(op.result.type, IntegerType):
            target = op.result.type
            if int(target.width.data) < 32:
                truncate = arith.TruncIOp(value, target)
                self._append(truncate)
                value = truncate.result
        self.value_map[op.result] = value

    def _lower_index_arithmetic(self, op: arith.AddiOp | arith.SubiOp | arith.MuliOp) -> None:
        """Lower index arithmetic to the corresponding RV32 integer operation."""

        lhs = self._lookup(op.lhs)
        rhs = self._lookup(op.rhs)
        if isinstance(op, arith.AddiOp):
            lowered = arith.AddiOp(lhs, rhs)
        elif isinstance(op, arith.SubiOp):
            lowered = arith.SubiOp(lhs, rhs)
        else:
            lowered = arith.MuliOp(lhs, rhs)
        self._append(lowered)
        self.value_map[op.result] = lowered.result

    def _lower_vector_extract(self, op: vector.ExtractOp) -> None:
        """Lower one static scalar vector extract to its mapped lane value."""

        if isinstance(op.result.type, VectorType):
            raise CoreDSLSpecHLSLoweringError("SpecHLS lowering does not support vector.extract subvector results")
        self.value_map[op.result] = self._vector_lane(op.vector, self._static_vector_offset(op))

    def _vector_lane(self, value: SSAValue, offset: int) -> SSAValue:
        """Return one scalar lane from a transient source vector mapping.

        Role:
        Support lowering of CoreDSL vector-mode state updates into one alpha write
        per adjacent array lane.

        Goal:
        Keep stores byte-lane-accurate without emitting a vector dialect operation.
        """

        lanes = self._vector_lanes(value)
        if offset < 0 or offset >= len(lanes):
            raise CoreDSLSpecHLSLoweringError(f"vector lane {offset} exceeds {len(lanes)} lanes")
        return lanes[offset]

    def _vector_lanes(self, value: SSAValue) -> tuple[SSAValue, ...]:
        """Return an existing lane mapping for one rank-1 transient vector."""

        lanes = self.vector_lanes.get(value)
        if lanes is None:
            raise CoreDSLSpecHLSLoweringError(f"no scalar-lane mapping for vector value of type {value.type}")
        return lanes

    def _static_vector_offset(self, op: vector.InsertOp | vector.ExtractOp) -> int:
        """Return the supported rank-1 static lane position for one vector op."""

        position = op.get_mixed_position()
        if len(position) != 1 or not isinstance(position[0], int):
            raise CoreDSLSpecHLSLoweringError(f"SpecHLS lowering requires a static rank-1 vector position, got {position}")
        return position[0]

    def _gamma(self, selector: SSAValue, values: Sequence[SSAValue]) -> SSAValue:
        """Append a named SpecHLS gamma mux and return its result.

        Role:
        Centralize symbolic naming for generated mux nodes.

        Goal:
        Produce valid, deterministic SpecHLS operations for scalar and array-valued
        choices.
        """

        gamma = SpecHLSGammaOp(f"gamma_{self.gamma_index}", selector, list(values))
        self.gamma_index += 1
        self._append(gamma)
        self.gamma_selectors.append(selector)
        return gamma.result

    def _invert_i1(self, value: SSAValue) -> SSAValue:
        """Return `not value` as a typed one-bit xor.

        Role:
        Convert SCF's continue predicate into SpecHLS's exit predicate.

        Goal:
        Keep boolean inversion explicit in generic comb IR.
        """

        true_value = self._constant(1, i1)
        inverted = comb.XorOp([value, true_value], i1)
        self._append(inverted)
        return inverted.result

    def _index_with_offset(self, index: SSAValue, offset: int) -> SSAValue:
        """Return `index + offset` with the same integer/index type as `index`.

        Role:
        Materialize addresses for contiguous vector-mode reads and writes.

        Goal:
        Preserve the original index domain, whether CoreDSL produced `index` or an
        integer-typed address value.
        """

        if offset == 0:
            return index
        if not isinstance(index.type, (IntegerType, IndexType)):
            raise CoreDSLSpecHLSLoweringError("state array index must be integer or index")
        offset_const = self._constant(offset, index.type)
        add = arith.AddiOp(index, offset_const, index.type)
        self._append(add)
        return add.result

    def _array_index(self, value: SSAValue) -> SSAValue:
        """Convert an MLIR index value to the integer index type SpecHLS requires."""

        if not isinstance(value.type, IndexType):
            return value
        cast = arith.IndexCastOp(value, i32)
        self._append(cast)
        return cast.result

    def _constant(self, value: int, ty: Attribute) -> SSAValue:
        """Append an integer/index constant and return its SSA result.

        Role:
        Build guards, encoder values, boolean inversion constants, and vector-mode
        lane offsets in the current kernel block.

        Goal:
        Avoid reusing constants from outside the isolated `spechls.kernel` region.
        """

        if not isinstance(ty, (IntegerType, IndexType)):
            raise CoreDSLSpecHLSLoweringError(f"cannot build integer constant for non-integer type {ty}")
        const = arith.ConstantOp.from_int_and_width(value, ty, truncate_bits=isinstance(ty, IntegerType))
        self._append(const)
        return const.result

    def _lookup(self, value: SSAValue | None) -> SSAValue:
        """Return the lowered SSA value corresponding to a source value.

        Role:
        Enforce that every operand used in the SpecHLS graph has already been
        produced inside the kernel or is a kernel block argument.

        Goal:
        Catch isolation/dominance mistakes early instead of emitting a graph with
        dangling references to the source function.
        """

        if value is None:
            raise CoreDSLSpecHLSLoweringError("attempted to lower a missing SSA value")
        mapped = self.value_map.get(value)
        if mapped is None:
            raise CoreDSLSpecHLSLoweringError(f"no SpecHLS mapping for SSA value of type {value.type}")
        return mapped

    def _append(self, op: Operation) -> Operation:
        """Append one operation to the kernel body block.

        Role:
        Keep mutation of the generated block localized.

        Goal:
        Make the lowering order easy to audit and adjust.
        """

        self.block.add_op(op)
        return op


def _find_run_function(module: ModuleOp, target_name: str) -> func.FuncOp:
    """Find the structured ISS function that should become a SpecHLS kernel.

    Role:
    Select the target `func.func` by symbol name from a module that may also
    contain CoreDSL program metadata and executable instruction bodies.

    Goal:
    Avoid transforming unrelated module-level symbols.
    """

    matches = [op for op in module.walk() if isinstance(op, func.FuncOp) and op.sym_name.data == target_name]
    if len(matches) != 1:
        raise CoreDSLSpecHLSLoweringError(f"expected exactly one func.func @{target_name}, got {len(matches)}")
    return matches[0]


def lower_coredsl_module_to_spechls(module: ModuleOp, *, target_name: str = "rv32i_run") -> ModuleOp:
    """Return a new module containing one SpecHLS kernel for `target_name`.

    Role:
    Public helper for artifact generation: find the structured CoreDSL run
    function, lower it through typed xDSL objects, and place the resulting kernel
    in a fresh `builtin.module`.

    Goal:
    Give callers a clean SpecHLS artifact without mutating the source structured
    ISS module or preserving non-target CoreDSL instruction definitions.
    """

    kernel = _KernelLowerer(_find_run_function(module, target_name)).lower()
    lowered = ModuleOp([kernel])
    # Extract typed recurrence SCCs before native gamma simplification and
    # speculation exploration consume the serialized SpecHLS artifact.
    ExtractTasksPass().apply(Context(), lowered)
    lowered.verify()
    return lowered


@dataclass(frozen=True)
class CoreDSLToSpecHLSPass(ModulePass):
    """Module pass that replaces a structured CoreDSL module with SpecHLS.

    Role:
    Provide a pass-style entrypoint for tests and future pipeline integration.

    Goal:
    Keep behavior identical to `lower_coredsl_module_to_spechls` while fitting the
    xDSL `ModulePass` API.
    """

    name = "coredsl-to-spechls"
    target_name: str = "rv32i_run"

    def apply(self, ctx: Context, op: ModuleOp) -> None:
        """Replace module contents with the generated SpecHLS kernel.

        Role:
        Mutate the supplied module in-place for pass pipelines.

        Goal:
        Avoid reparsing or serializing while still producing the same typed result
        as the helper function.
        """

        kernel = _KernelLowerer(_find_run_function(op, self.target_name)).lower()
        for existing in list(op.body.block.ops):
            op.body.block.erase_op(existing, safe_erase=False)
        op.body.block.add_op(kernel)
        ExtractTasksPass().apply(ctx, op)
        op.verify()


__all__ = [
    "CoreDSLSpecHLSLoweringError",
    "CoreDSLToSpecHLSPass",
    "lower_coredsl_module_to_spechls",
]
