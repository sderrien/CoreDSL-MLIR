builtin.module {
  coredsl.program {
    coredsl.import "RISCVEncoding.core_desc"
    coredsl.import "RISCVBase.core_desc"
    coredsl.isa<"InstructionSet", "RV32I", ["RISCVBase"]> {
      coredsl.section<"architectural_state", []> {
      ^bb0:
      }
      coredsl.section<"instructions", []> {
        coredsl.exec_instruction<"LUI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<31>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 55 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#05x}"> {
        ^bb1(%0: i32, %1: i5, %abv_X: vector<32xi32>, %PC: i32, %abv_MEM: vector<4294967296xi8>, %abv_FENCE: vector<8xi32>, %abv_RES: vector<8xi8>, %PRIV: i3, %DPC: i32):
          %2 = arith.constant false
          %3 = arith.constant 0 : i5
          %4 = arith.cmpi ne, %1, %3 : i5
          %abv_X_1, %PC_1, %abv_MEM_1, %abv_FENCE_1, %abv_RES_1, %PRIV_1, %DPC_1, %pc_written = scf.if %4 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %5 = arith.index_cast %1 : i5 to index
            %abv_X_2 = coredsl.state.update %abv_X[%5], %0 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_2, %PC, %abv_MEM, %abv_FENCE, %abv_RES, %PRIV, %DPC, %2 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_1, %PC_1, %abv_MEM_1, %abv_FENCE_1, %abv_RES_1, %PRIV_1, %DPC_1, %pc_written : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"AUIPC", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<31>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 23 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#08x}"> {
        ^bb2(%6: i32, %7: i5, %abv_X_3: vector<32xi32>, %PC_2: i32, %abv_MEM_2: vector<4294967296xi8>, %abv_FENCE_2: vector<8xi32>, %abv_RES_2: vector<8xi8>, %PRIV_2: i3, %DPC_2: i32):
          %8 = arith.constant false
          %9 = arith.constant 0 : i5
          %10 = arith.cmpi ne, %7, %9 : i5
          %abv_X_4, %PC_3, %abv_MEM_3, %abv_FENCE_3, %abv_RES_3, %PRIV_3, %DPC_3, %pc_written_1 = scf.if %10 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %11 = arith.index_cast %7 : i5 to index
            %PC_read = coredsl.state.read %PC_2 : i32 -> i32
            %12 = arith.addi %PC_read, %6 : i32
            %abv_X_5 = coredsl.state.update %abv_X_3[%11], %12 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_5, %PC_2, %abv_MEM_2, %abv_FENCE_2, %abv_RES_2, %PRIV_2, %DPC_2, %8 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_4, %PC_3, %abv_MEM_3, %abv_FENCE_3, %abv_RES_3, %PRIV_3, %DPC_3, %pc_written_1 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"JAL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<20>, #builtin.int<20>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"field", none, "imm", #builtin.int<19>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -17 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#0x}"> {
        ^bb3(%13: i21, %14: i5, %abv_X_6: vector<32xi32>, %PC_4: i32, %abv_MEM_4: vector<4294967296xi8>, %abv_FENCE_4: vector<8xi32>, %abv_RES_4: vector<8xi8>, %PRIV_4: i3, %DPC_4: i32):
          %15 = arith.constant false
          %16 = arith.extui %13 : i21 to i32
          %17 = comb.extract %16 from 0 :  (i32) -> i2
          %18 = arith.extui %17 : i2 to i32
          %19 = arith.constant 0 : i32
          %20 = arith.cmpi ne, %18, %19 : i32
          %abv_X_7, %PC_5, %abv_MEM_5, %abv_FENCE_5, %abv_RES_5, %PRIV_5, %DPC_5, %pc_written_2 = scf.if %20 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %21 = arith.extui %15 : i1 to i32
            %PC_read_1 = coredsl.state.read %PC_4 : i32 -> i32
            %DPC_6 = coredsl.state.update %DPC_4, %PC_read_1 : i32, i32 -> i32
            %22 = arith.constant -1 : i2
            %23 = arith.extui %22 : i2 to i3
            %PRIV_6 = coredsl.state.update %PRIV_4, %23 : i3, i3 -> i3
            %PC_6 = coredsl.state.update %PC_4, %19 : i32, i32 -> i32
            %24 = arith.constant true
            %25 = arith.index_cast %15 : i1 to index
            %26 = arith.trunci %21 : i32 to i8
            %abv_RES_6 = coredsl.state.update %abv_RES_4[%25], %26 : vector<8xi8>, index, i8 -> vector<8xi8>
            scf.yield %abv_X_6, %PC_6, %abv_MEM_4, %abv_FENCE_4, %abv_RES_6, %PRIV_6, %DPC_6, %24 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          } else {
            %27 = arith.constant 0 : i5
            %28 = arith.cmpi ne, %14, %27 : i5
            %abv_X_8, %PC_7, %abv_MEM_6, %abv_FENCE_6, %abv_RES_7, %PRIV_7, %DPC_7, %pc_written_3 = scf.if %28 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %29 = arith.index_cast %14 : i5 to index
              %PC_read_2 = coredsl.state.read %PC_4 : i32 -> i32
              %30 = arith.constant -4 : i3
              %31 = arith.extui %30 : i3 to i32
              %32 = arith.addi %PC_read_2, %31 : i32
              %abv_X_9 = coredsl.state.update %abv_X_6[%29], %32 : vector<32xi32>, index, i32 -> vector<32xi32>
              scf.yield %abv_X_9, %PC_4, %abv_MEM_4, %abv_FENCE_4, %abv_RES_4, %PRIV_4, %DPC_4, %15 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            %PC_read_3 = coredsl.state.read %PC_7 : i32 -> i32
            %33 = arith.extsi %13 : i21 to i32
            %34 = arith.addi %PC_read_3, %33 : i32
            %PC_8 = coredsl.state.update %PC_7, %34 : i32, i32 -> i32
            %35 = arith.constant true
            scf.yield %abv_X_8, %PC_8, %abv_MEM_6, %abv_FENCE_6, %abv_RES_7, %PRIV_7, %DPC_7, %35 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_7, %PC_5, %abv_MEM_5, %abv_FENCE_5, %abv_RES_5, %PRIV_5, %DPC_5, %pc_written_2 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"JALR", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -25 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm:#0x}"> {
        ^bb4(%36: i12, %37: i5, %38: i5, %abv_X_10: vector<32xi32>, %PC_9: i32, %abv_MEM_7: vector<4294967296xi8>, %abv_FENCE_7: vector<8xi32>, %abv_RES_8: vector<8xi8>, %PRIV_8: i3, %DPC_8: i32):
          %39 = arith.constant false
          %40 = arith.index_cast %37 : i5 to index
          %X_read = coredsl.state.read %abv_X_10[%40] : vector<32xi32>, index -> i32
          %41 = arith.extsi %36 : i12 to i32
          %42 = arith.addi %X_read, %41 : i32
          %43 = arith.constant -2 : i4
          %44 = arith.extui %43 : i4 to i32
          %45 = arith.andi %42, %44 : i32
          %46 = comb.extract %45 from 0 :  (i32) -> i2
          %47 = arith.extui %46 : i2 to i32
          %48 = arith.constant 0 : i32
          %49 = arith.cmpi ne, %47, %48 : i32
          %abv_X_11, %PC_10, %abv_MEM_8, %abv_FENCE_8, %abv_RES_9, %PRIV_9, %DPC_9, %pc_written_4 = scf.if %49 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %50 = arith.extui %39 : i1 to i32
            %PC_read_4 = coredsl.state.read %PC_9 : i32 -> i32
            %DPC_10 = coredsl.state.update %DPC_8, %PC_read_4 : i32, i32 -> i32
            %51 = arith.constant -1 : i2
            %52 = arith.extui %51 : i2 to i3
            %PRIV_10 = coredsl.state.update %PRIV_8, %52 : i3, i3 -> i3
            %PC_11 = coredsl.state.update %PC_9, %48 : i32, i32 -> i32
            %53 = arith.constant true
            %54 = arith.index_cast %39 : i1 to index
            %55 = arith.trunci %50 : i32 to i8
            %abv_RES_10 = coredsl.state.update %abv_RES_8[%54], %55 : vector<8xi8>, index, i8 -> vector<8xi8>
            scf.yield %abv_X_10, %PC_11, %abv_MEM_7, %abv_FENCE_7, %abv_RES_10, %PRIV_10, %DPC_10, %53 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          } else {
            %56 = arith.constant 0 : i5
            %57 = arith.cmpi ne, %38, %56 : i5
            %abv_X_12, %PC_12, %abv_MEM_9, %abv_FENCE_9, %abv_RES_11, %PRIV_11, %DPC_11, %pc_written_5 = scf.if %57 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %58 = arith.index_cast %38 : i5 to index
              %PC_read_5 = coredsl.state.read %PC_9 : i32 -> i32
              %59 = arith.constant -4 : i3
              %60 = arith.extui %59 : i3 to i32
              %61 = arith.addi %PC_read_5, %60 : i32
              %abv_X_13 = coredsl.state.update %abv_X_10[%58], %61 : vector<32xi32>, index, i32 -> vector<32xi32>
              scf.yield %abv_X_13, %PC_9, %abv_MEM_7, %abv_FENCE_7, %abv_RES_8, %PRIV_8, %DPC_8, %39 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            %62 = arith.andi %45, %44 : i32
            %PC_13 = coredsl.state.update %PC_12, %62 : i32, i32 -> i32
            %63 = arith.constant true
            scf.yield %abv_X_12, %PC_13, %abv_MEM_9, %abv_FENCE_9, %abv_RES_11, %PRIV_11, %DPC_11, %63 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_11, %PC_10, %abv_MEM_8, %abv_FENCE_8, %abv_RES_9, %PRIV_9, %DPC_9, %pc_written_4 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BEQ", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb5(%64: i13, %65: i5, %66: i5, %abv_X_14: vector<32xi32>, %PC_14: i32, %abv_MEM_10: vector<4294967296xi8>, %abv_FENCE_10: vector<8xi32>, %abv_RES_12: vector<8xi8>, %PRIV_12: i3, %DPC_12: i32):
          %67 = arith.index_cast %66 : i5 to index
          %X_read_1 = coredsl.state.read %abv_X_14[%67] : vector<32xi32>, index -> i32
          %68 = arith.index_cast %65 : i5 to index
          %X_read_2 = coredsl.state.read %abv_X_14[%68] : vector<32xi32>, index -> i32
          %69 = arith.cmpi eq, %X_read_1, %X_read_2 : i32
          %abv_X_15, %PC_15, %abv_MEM_11, %abv_FENCE_11, %abv_RES_13, %PRIV_13, %DPC_13, %pc_written_6 = scf.if %69 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %70 = arith.extui %64 : i13 to i32
            %71 = comb.extract %70 from 0 :  (i32) -> i2
            %72 = arith.extui %71 : i2 to i32
            %73 = arith.constant 0 : i32
            %74 = arith.cmpi ne, %72, %73 : i32
            %abv_X_16, %PC_16, %abv_MEM_12, %abv_FENCE_12, %abv_RES_14, %PRIV_14, %DPC_14, %pc_written_7 = scf.if %74 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %75 = arith.constant false
              %76 = arith.extui %75 : i1 to i32
              %PC_read_6 = coredsl.state.read %PC_14 : i32 -> i32
              %DPC_15 = coredsl.state.update %DPC_12, %PC_read_6 : i32, i32 -> i32
              %77 = arith.constant -1 : i2
              %78 = arith.extui %77 : i2 to i3
              %PRIV_15 = coredsl.state.update %PRIV_12, %78 : i3, i3 -> i3
              %PC_17 = coredsl.state.update %PC_14, %73 : i32, i32 -> i32
              %79 = arith.constant true
              %80 = arith.index_cast %75 : i1 to index
              %81 = arith.trunci %76 : i32 to i8
              %abv_RES_15 = coredsl.state.update %abv_RES_12[%80], %81 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_14, %PC_17, %abv_MEM_10, %abv_FENCE_10, %abv_RES_15, %PRIV_15, %DPC_15, %79 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_7 = coredsl.state.read %PC_14 : i32 -> i32
              %82 = arith.extsi %64 : i13 to i32
              %83 = arith.addi %PC_read_7, %82 : i32
              %PC_18 = coredsl.state.update %PC_14, %83 : i32, i32 -> i32
              %84 = arith.constant true
              scf.yield %abv_X_14, %PC_18, %abv_MEM_10, %abv_FENCE_10, %abv_RES_12, %PRIV_12, %DPC_12, %84 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_16, %PC_16, %abv_MEM_12, %abv_FENCE_12, %abv_RES_14, %PRIV_14, %DPC_14, %pc_written_7 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_15, %PC_15, %abv_MEM_11, %abv_FENCE_11, %abv_RES_13, %PRIV_13, %DPC_13, %pc_written_6 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BNE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb6(%85: i13, %86: i5, %87: i5, %abv_X_17: vector<32xi32>, %PC_19: i32, %abv_MEM_13: vector<4294967296xi8>, %abv_FENCE_13: vector<8xi32>, %abv_RES_16: vector<8xi8>, %PRIV_16: i3, %DPC_16: i32):
          %88 = arith.index_cast %87 : i5 to index
          %X_read_3 = coredsl.state.read %abv_X_17[%88] : vector<32xi32>, index -> i32
          %89 = arith.index_cast %86 : i5 to index
          %X_read_4 = coredsl.state.read %abv_X_17[%89] : vector<32xi32>, index -> i32
          %90 = arith.cmpi ne, %X_read_3, %X_read_4 : i32
          %abv_X_18, %PC_20, %abv_MEM_14, %abv_FENCE_14, %abv_RES_17, %PRIV_17, %DPC_17, %pc_written_8 = scf.if %90 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %91 = arith.extui %85 : i13 to i32
            %92 = comb.extract %91 from 0 :  (i32) -> i2
            %93 = arith.extui %92 : i2 to i32
            %94 = arith.constant 0 : i32
            %95 = arith.cmpi ne, %93, %94 : i32
            %abv_X_19, %PC_21, %abv_MEM_15, %abv_FENCE_15, %abv_RES_18, %PRIV_18, %DPC_18, %pc_written_9 = scf.if %95 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %96 = arith.constant false
              %97 = arith.extui %96 : i1 to i32
              %PC_read_8 = coredsl.state.read %PC_19 : i32 -> i32
              %DPC_19 = coredsl.state.update %DPC_16, %PC_read_8 : i32, i32 -> i32
              %98 = arith.constant -1 : i2
              %99 = arith.extui %98 : i2 to i3
              %PRIV_19 = coredsl.state.update %PRIV_16, %99 : i3, i3 -> i3
              %PC_22 = coredsl.state.update %PC_19, %94 : i32, i32 -> i32
              %100 = arith.constant true
              %101 = arith.index_cast %96 : i1 to index
              %102 = arith.trunci %97 : i32 to i8
              %abv_RES_19 = coredsl.state.update %abv_RES_16[%101], %102 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_17, %PC_22, %abv_MEM_13, %abv_FENCE_13, %abv_RES_19, %PRIV_19, %DPC_19, %100 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_9 = coredsl.state.read %PC_19 : i32 -> i32
              %103 = arith.extsi %85 : i13 to i32
              %104 = arith.addi %PC_read_9, %103 : i32
              %PC_23 = coredsl.state.update %PC_19, %104 : i32, i32 -> i32
              %105 = arith.constant true
              scf.yield %abv_X_17, %PC_23, %abv_MEM_13, %abv_FENCE_13, %abv_RES_16, %PRIV_16, %DPC_16, %105 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_19, %PC_21, %abv_MEM_15, %abv_FENCE_15, %abv_RES_18, %PRIV_18, %DPC_18, %pc_written_9 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_18, %PC_20, %abv_MEM_14, %abv_FENCE_14, %abv_RES_17, %PRIV_17, %DPC_17, %pc_written_8 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BLT", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb7(%106: i13, %107: i5, %108: i5, %abv_X_20: vector<32xi32>, %PC_24: i32, %abv_MEM_16: vector<4294967296xi8>, %abv_FENCE_16: vector<8xi32>, %abv_RES_20: vector<8xi8>, %PRIV_20: i3, %DPC_20: i32):
          %109 = arith.index_cast %108 : i5 to index
          %X_read_5 = coredsl.state.read %abv_X_20[%109] : vector<32xi32>, index -> i32
          %110 = arith.index_cast %107 : i5 to index
          %X_read_6 = coredsl.state.read %abv_X_20[%110] : vector<32xi32>, index -> i32
          %111 = arith.cmpi slt, %X_read_5, %X_read_6 : i32
          %abv_X_21, %PC_25, %abv_MEM_17, %abv_FENCE_17, %abv_RES_21, %PRIV_21, %DPC_21, %pc_written_10 = scf.if %111 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %112 = arith.extui %106 : i13 to i32
            %113 = comb.extract %112 from 0 :  (i32) -> i2
            %114 = arith.extui %113 : i2 to i32
            %115 = arith.constant 0 : i32
            %116 = arith.cmpi ne, %114, %115 : i32
            %abv_X_22, %PC_26, %abv_MEM_18, %abv_FENCE_18, %abv_RES_22, %PRIV_22, %DPC_22, %pc_written_11 = scf.if %116 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %117 = arith.constant false
              %118 = arith.extui %117 : i1 to i32
              %PC_read_10 = coredsl.state.read %PC_24 : i32 -> i32
              %DPC_23 = coredsl.state.update %DPC_20, %PC_read_10 : i32, i32 -> i32
              %119 = arith.constant -1 : i2
              %120 = arith.extui %119 : i2 to i3
              %PRIV_23 = coredsl.state.update %PRIV_20, %120 : i3, i3 -> i3
              %PC_27 = coredsl.state.update %PC_24, %115 : i32, i32 -> i32
              %121 = arith.constant true
              %122 = arith.index_cast %117 : i1 to index
              %123 = arith.trunci %118 : i32 to i8
              %abv_RES_23 = coredsl.state.update %abv_RES_20[%122], %123 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_20, %PC_27, %abv_MEM_16, %abv_FENCE_16, %abv_RES_23, %PRIV_23, %DPC_23, %121 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_11 = coredsl.state.read %PC_24 : i32 -> i32
              %124 = arith.extsi %106 : i13 to i32
              %125 = arith.addi %PC_read_11, %124 : i32
              %PC_28 = coredsl.state.update %PC_24, %125 : i32, i32 -> i32
              %126 = arith.constant true
              scf.yield %abv_X_20, %PC_28, %abv_MEM_16, %abv_FENCE_16, %abv_RES_20, %PRIV_20, %DPC_20, %126 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_22, %PC_26, %abv_MEM_18, %abv_FENCE_18, %abv_RES_22, %PRIV_22, %DPC_22, %pc_written_11 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_21, %PC_25, %abv_MEM_17, %abv_FENCE_17, %abv_RES_21, %PRIV_21, %DPC_21, %pc_written_10 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BGE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb8(%127: i13, %128: i5, %129: i5, %abv_X_23: vector<32xi32>, %PC_29: i32, %abv_MEM_19: vector<4294967296xi8>, %abv_FENCE_19: vector<8xi32>, %abv_RES_24: vector<8xi8>, %PRIV_24: i3, %DPC_24: i32):
          %130 = arith.index_cast %129 : i5 to index
          %X_read_7 = coredsl.state.read %abv_X_23[%130] : vector<32xi32>, index -> i32
          %131 = arith.index_cast %128 : i5 to index
          %X_read_8 = coredsl.state.read %abv_X_23[%131] : vector<32xi32>, index -> i32
          %132 = arith.cmpi sge, %X_read_7, %X_read_8 : i32
          %abv_X_24, %PC_30, %abv_MEM_20, %abv_FENCE_20, %abv_RES_25, %PRIV_25, %DPC_25, %pc_written_12 = scf.if %132 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %133 = arith.extui %127 : i13 to i32
            %134 = comb.extract %133 from 0 :  (i32) -> i2
            %135 = arith.extui %134 : i2 to i32
            %136 = arith.constant 0 : i32
            %137 = arith.cmpi ne, %135, %136 : i32
            %abv_X_25, %PC_31, %abv_MEM_21, %abv_FENCE_21, %abv_RES_26, %PRIV_26, %DPC_26, %pc_written_13 = scf.if %137 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %138 = arith.constant false
              %139 = arith.extui %138 : i1 to i32
              %PC_read_12 = coredsl.state.read %PC_29 : i32 -> i32
              %DPC_27 = coredsl.state.update %DPC_24, %PC_read_12 : i32, i32 -> i32
              %140 = arith.constant -1 : i2
              %141 = arith.extui %140 : i2 to i3
              %PRIV_27 = coredsl.state.update %PRIV_24, %141 : i3, i3 -> i3
              %PC_32 = coredsl.state.update %PC_29, %136 : i32, i32 -> i32
              %142 = arith.constant true
              %143 = arith.index_cast %138 : i1 to index
              %144 = arith.trunci %139 : i32 to i8
              %abv_RES_27 = coredsl.state.update %abv_RES_24[%143], %144 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_23, %PC_32, %abv_MEM_19, %abv_FENCE_19, %abv_RES_27, %PRIV_27, %DPC_27, %142 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_13 = coredsl.state.read %PC_29 : i32 -> i32
              %145 = arith.extsi %127 : i13 to i32
              %146 = arith.addi %PC_read_13, %145 : i32
              %PC_33 = coredsl.state.update %PC_29, %146 : i32, i32 -> i32
              %147 = arith.constant true
              scf.yield %abv_X_23, %PC_33, %abv_MEM_19, %abv_FENCE_19, %abv_RES_24, %PRIV_24, %DPC_24, %147 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_25, %PC_31, %abv_MEM_21, %abv_FENCE_21, %abv_RES_26, %PRIV_26, %DPC_26, %pc_written_13 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_24, %PC_30, %abv_MEM_20, %abv_FENCE_20, %abv_RES_25, %PRIV_25, %DPC_25, %pc_written_12 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BLTU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb9(%148: i13, %149: i5, %150: i5, %abv_X_26: vector<32xi32>, %PC_34: i32, %abv_MEM_22: vector<4294967296xi8>, %abv_FENCE_22: vector<8xi32>, %abv_RES_28: vector<8xi8>, %PRIV_28: i3, %DPC_28: i32):
          %151 = arith.index_cast %150 : i5 to index
          %X_read_9 = coredsl.state.read %abv_X_26[%151] : vector<32xi32>, index -> i32
          %152 = arith.index_cast %149 : i5 to index
          %X_read_10 = coredsl.state.read %abv_X_26[%152] : vector<32xi32>, index -> i32
          %153 = arith.cmpi ult, %X_read_9, %X_read_10 : i32
          %abv_X_27, %PC_35, %abv_MEM_23, %abv_FENCE_23, %abv_RES_29, %PRIV_29, %DPC_29, %pc_written_14 = scf.if %153 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %154 = arith.extui %148 : i13 to i32
            %155 = comb.extract %154 from 0 :  (i32) -> i2
            %156 = arith.extui %155 : i2 to i32
            %157 = arith.constant 0 : i32
            %158 = arith.cmpi ne, %156, %157 : i32
            %abv_X_28, %PC_36, %abv_MEM_24, %abv_FENCE_24, %abv_RES_30, %PRIV_30, %DPC_30, %pc_written_15 = scf.if %158 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %159 = arith.constant false
              %160 = arith.extui %159 : i1 to i32
              %PC_read_14 = coredsl.state.read %PC_34 : i32 -> i32
              %DPC_31 = coredsl.state.update %DPC_28, %PC_read_14 : i32, i32 -> i32
              %161 = arith.constant -1 : i2
              %162 = arith.extui %161 : i2 to i3
              %PRIV_31 = coredsl.state.update %PRIV_28, %162 : i3, i3 -> i3
              %PC_37 = coredsl.state.update %PC_34, %157 : i32, i32 -> i32
              %163 = arith.constant true
              %164 = arith.index_cast %159 : i1 to index
              %165 = arith.trunci %160 : i32 to i8
              %abv_RES_31 = coredsl.state.update %abv_RES_28[%164], %165 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_26, %PC_37, %abv_MEM_22, %abv_FENCE_22, %abv_RES_31, %PRIV_31, %DPC_31, %163 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_15 = coredsl.state.read %PC_34 : i32 -> i32
              %166 = arith.extsi %148 : i13 to i32
              %167 = arith.addi %PC_read_15, %166 : i32
              %PC_38 = coredsl.state.update %PC_34, %167 : i32, i32 -> i32
              %168 = arith.constant true
              scf.yield %abv_X_26, %PC_38, %abv_MEM_22, %abv_FENCE_22, %abv_RES_28, %PRIV_28, %DPC_28, %168 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_28, %PC_36, %abv_MEM_24, %abv_FENCE_24, %abv_RES_30, %PRIV_30, %DPC_30, %pc_written_15 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_27, %PC_35, %abv_MEM_23, %abv_FENCE_23, %abv_RES_29, %PRIV_29, %DPC_29, %pc_written_14 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BGEU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb10(%169: i13, %170: i5, %171: i5, %abv_X_29: vector<32xi32>, %PC_39: i32, %abv_MEM_25: vector<4294967296xi8>, %abv_FENCE_25: vector<8xi32>, %abv_RES_32: vector<8xi8>, %PRIV_32: i3, %DPC_32: i32):
          %172 = arith.index_cast %171 : i5 to index
          %X_read_11 = coredsl.state.read %abv_X_29[%172] : vector<32xi32>, index -> i32
          %173 = arith.index_cast %170 : i5 to index
          %X_read_12 = coredsl.state.read %abv_X_29[%173] : vector<32xi32>, index -> i32
          %174 = arith.cmpi uge, %X_read_11, %X_read_12 : i32
          %abv_X_30, %PC_40, %abv_MEM_26, %abv_FENCE_26, %abv_RES_33, %PRIV_33, %DPC_33, %pc_written_16 = scf.if %174 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %175 = arith.extui %169 : i13 to i32
            %176 = comb.extract %175 from 0 :  (i32) -> i2
            %177 = arith.extui %176 : i2 to i32
            %178 = arith.constant 0 : i32
            %179 = arith.cmpi ne, %177, %178 : i32
            %abv_X_31, %PC_41, %abv_MEM_27, %abv_FENCE_27, %abv_RES_34, %PRIV_34, %DPC_34, %pc_written_17 = scf.if %179 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %180 = arith.constant false
              %181 = arith.extui %180 : i1 to i32
              %PC_read_16 = coredsl.state.read %PC_39 : i32 -> i32
              %DPC_35 = coredsl.state.update %DPC_32, %PC_read_16 : i32, i32 -> i32
              %182 = arith.constant -1 : i2
              %183 = arith.extui %182 : i2 to i3
              %PRIV_35 = coredsl.state.update %PRIV_32, %183 : i3, i3 -> i3
              %PC_42 = coredsl.state.update %PC_39, %178 : i32, i32 -> i32
              %184 = arith.constant true
              %185 = arith.index_cast %180 : i1 to index
              %186 = arith.trunci %181 : i32 to i8
              %abv_RES_35 = coredsl.state.update %abv_RES_32[%185], %186 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_29, %PC_42, %abv_MEM_25, %abv_FENCE_25, %abv_RES_35, %PRIV_35, %DPC_35, %184 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_17 = coredsl.state.read %PC_39 : i32 -> i32
              %187 = arith.extsi %169 : i13 to i32
              %188 = arith.addi %PC_read_17, %187 : i32
              %PC_43 = coredsl.state.update %PC_39, %188 : i32, i32 -> i32
              %189 = arith.constant true
              scf.yield %abv_X_29, %PC_43, %abv_MEM_25, %abv_FENCE_25, %abv_RES_32, %PRIV_32, %DPC_32, %189 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_31, %PC_41, %abv_MEM_27, %abv_FENCE_27, %abv_RES_34, %PRIV_34, %DPC_34, %pc_written_17 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_30, %PC_40, %abv_MEM_26, %abv_FENCE_26, %abv_RES_33, %PRIV_33, %DPC_33, %pc_written_16 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb11(%190: i12, %191: i5, %192: i5, %abv_X_32: vector<32xi32>, %PC_44: i32, %abv_MEM_28: vector<4294967296xi8>, %abv_FENCE_28: vector<8xi32>, %abv_RES_36: vector<8xi8>, %PRIV_36: i3, %DPC_36: i32):
          %193 = arith.constant false
          %194 = arith.index_cast %191 : i5 to index
          %X_read_13 = coredsl.state.read %abv_X_32[%194] : vector<32xi32>, index -> i32
          %195 = arith.extsi %190 : i12 to i32
          %196 = arith.addi %X_read_13, %195 : i32
          %197 = arith.index_cast %196 : i32 to index
          %MEM_read = coredsl.state.read %abv_MEM_28[%197] : vector<4294967296xi8>, index -> i8
          %198 = arith.constant 0 : i5
          %199 = arith.cmpi ne, %192, %198 : i5
          %abv_X_33, %PC_45, %abv_MEM_29, %abv_FENCE_29, %abv_RES_37, %PRIV_37, %DPC_37, %pc_written_18 = scf.if %199 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %200 = arith.index_cast %192 : i5 to index
            %201 = arith.extsi %MEM_read : i8 to i32
            %abv_X_34 = coredsl.state.update %abv_X_32[%200], %201 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_34, %PC_44, %abv_MEM_28, %abv_FENCE_28, %abv_RES_36, %PRIV_36, %DPC_36, %193 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_33, %PC_45, %abv_MEM_29, %abv_FENCE_29, %abv_RES_37, %PRIV_37, %DPC_37, %pc_written_18 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb12(%202: i12, %203: i5, %204: i5, %abv_X_35: vector<32xi32>, %PC_46: i32, %abv_MEM_30: vector<4294967296xi8>, %abv_FENCE_30: vector<8xi32>, %abv_RES_38: vector<8xi8>, %PRIV_38: i3, %DPC_38: i32):
          %205 = arith.constant false
          %206 = arith.index_cast %203 : i5 to index
          %X_read_14 = coredsl.state.read %abv_X_35[%206] : vector<32xi32>, index -> i32
          %207 = arith.extsi %202 : i12 to i32
          %208 = arith.addi %X_read_14, %207 : i32
          %209 = arith.index_cast %208 : i32 to index
          %MEM_read_vec = coredsl.state.read %abv_MEM_30[%209 x 2] : vector<4294967296xi8>, index -> vector<2xi8>
          %210 = vector.extract %MEM_read_vec[0] : i8 from vector<2xi8>
          %211 = vector.extract %MEM_read_vec[1] : i8 from vector<2xi8>
          %212 = comb.concat %211, %210 : i8, i8
          %213 = arith.constant 0 : i5
          %214 = arith.cmpi ne, %204, %213 : i5
          %abv_X_36, %PC_47, %abv_MEM_31, %abv_FENCE_31, %abv_RES_39, %PRIV_39, %DPC_39, %pc_written_19 = scf.if %214 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %215 = arith.index_cast %204 : i5 to index
            %216 = arith.extsi %212 : i16 to i32
            %abv_X_37 = coredsl.state.update %abv_X_35[%215], %216 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_37, %PC_46, %abv_MEM_30, %abv_FENCE_30, %abv_RES_38, %PRIV_38, %DPC_38, %205 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_36, %PC_47, %abv_MEM_31, %abv_FENCE_31, %abv_RES_39, %PRIV_39, %DPC_39, %pc_written_19 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb13(%217: i12, %218: i5, %219: i5, %abv_X_38: vector<32xi32>, %PC_48: i32, %abv_MEM_32: vector<4294967296xi8>, %abv_FENCE_32: vector<8xi32>, %abv_RES_40: vector<8xi8>, %PRIV_40: i3, %DPC_40: i32):
          %220 = arith.constant false
          %221 = arith.index_cast %218 : i5 to index
          %X_read_15 = coredsl.state.read %abv_X_38[%221] : vector<32xi32>, index -> i32
          %222 = arith.extsi %217 : i12 to i32
          %223 = arith.addi %X_read_15, %222 : i32
          %224 = arith.index_cast %223 : i32 to index
          %MEM_read_vec_1 = coredsl.state.read %abv_MEM_32[%224 x 4] : vector<4294967296xi8>, index -> vector<4xi8>
          %225 = vector.extract %MEM_read_vec_1[0] : i8 from vector<4xi8>
          %226 = vector.extract %MEM_read_vec_1[1] : i8 from vector<4xi8>
          %227 = vector.extract %MEM_read_vec_1[2] : i8 from vector<4xi8>
          %228 = vector.extract %MEM_read_vec_1[3] : i8 from vector<4xi8>
          %229 = comb.concat %228, %227, %226, %225 : i8, i8, i8, i8
          %230 = arith.constant 0 : i5
          %231 = arith.cmpi ne, %219, %230 : i5
          %abv_X_39, %PC_49, %abv_MEM_33, %abv_FENCE_33, %abv_RES_41, %PRIV_41, %DPC_41, %pc_written_20 = scf.if %231 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %232 = arith.index_cast %219 : i5 to index
            %abv_X_40 = coredsl.state.update %abv_X_38[%232], %229 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_40, %PC_48, %abv_MEM_32, %abv_FENCE_32, %abv_RES_40, %PRIV_40, %DPC_40, %220 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_39, %PC_49, %abv_MEM_33, %abv_FENCE_33, %abv_RES_41, %PRIV_41, %DPC_41, %pc_written_20 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LBU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb14(%233: i12, %234: i5, %235: i5, %abv_X_41: vector<32xi32>, %PC_50: i32, %abv_MEM_34: vector<4294967296xi8>, %abv_FENCE_34: vector<8xi32>, %abv_RES_42: vector<8xi8>, %PRIV_42: i3, %DPC_42: i32):
          %236 = arith.constant false
          %237 = arith.index_cast %234 : i5 to index
          %X_read_16 = coredsl.state.read %abv_X_41[%237] : vector<32xi32>, index -> i32
          %238 = arith.extsi %233 : i12 to i32
          %239 = arith.addi %X_read_16, %238 : i32
          %240 = arith.index_cast %239 : i32 to index
          %MEM_read_1 = coredsl.state.read %abv_MEM_34[%240] : vector<4294967296xi8>, index -> i8
          %241 = arith.constant 0 : i5
          %242 = arith.cmpi ne, %235, %241 : i5
          %abv_X_42, %PC_51, %abv_MEM_35, %abv_FENCE_35, %abv_RES_43, %PRIV_43, %DPC_43, %pc_written_21 = scf.if %242 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %243 = arith.index_cast %235 : i5 to index
            %244 = arith.extui %MEM_read_1 : i8 to i32
            %abv_X_43 = coredsl.state.update %abv_X_41[%243], %244 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_43, %PC_50, %abv_MEM_34, %abv_FENCE_34, %abv_RES_42, %PRIV_42, %DPC_42, %236 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_42, %PC_51, %abv_MEM_35, %abv_FENCE_35, %abv_RES_43, %PRIV_43, %DPC_43, %pc_written_21 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LHU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb15(%245: i12, %246: i5, %247: i5, %abv_X_44: vector<32xi32>, %PC_52: i32, %abv_MEM_36: vector<4294967296xi8>, %abv_FENCE_36: vector<8xi32>, %abv_RES_44: vector<8xi8>, %PRIV_44: i3, %DPC_44: i32):
          %248 = arith.constant false
          %249 = arith.index_cast %246 : i5 to index
          %X_read_17 = coredsl.state.read %abv_X_44[%249] : vector<32xi32>, index -> i32
          %250 = arith.extsi %245 : i12 to i32
          %251 = arith.addi %X_read_17, %250 : i32
          %252 = arith.index_cast %251 : i32 to index
          %MEM_read_vec_2 = coredsl.state.read %abv_MEM_36[%252 x 2] : vector<4294967296xi8>, index -> vector<2xi8>
          %253 = vector.extract %MEM_read_vec_2[0] : i8 from vector<2xi8>
          %254 = vector.extract %MEM_read_vec_2[1] : i8 from vector<2xi8>
          %255 = comb.concat %254, %253 : i8, i8
          %256 = arith.constant 0 : i5
          %257 = arith.cmpi ne, %247, %256 : i5
          %abv_X_45, %PC_53, %abv_MEM_37, %abv_FENCE_37, %abv_RES_45, %PRIV_45, %DPC_45, %pc_written_22 = scf.if %257 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %258 = arith.index_cast %247 : i5 to index
            %259 = arith.extui %255 : i16 to i32
            %abv_X_46 = coredsl.state.update %abv_X_44[%258], %259 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_46, %PC_52, %abv_MEM_36, %abv_FENCE_36, %abv_RES_44, %PRIV_44, %DPC_44, %248 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_45, %PC_53, %abv_MEM_37, %abv_FENCE_37, %abv_RES_45, %PRIV_45, %DPC_45, %pc_written_22 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb16(%260: i12, %261: i5, %262: i5, %abv_X_47: vector<32xi32>, %PC_54: i32, %abv_MEM_38: vector<4294967296xi8>, %abv_FENCE_38: vector<8xi32>, %abv_RES_46: vector<8xi8>, %PRIV_46: i3, %DPC_46: i32):
          %263 = arith.constant false
          %264 = arith.index_cast %262 : i5 to index
          %X_read_18 = coredsl.state.read %abv_X_47[%264] : vector<32xi32>, index -> i32
          %265 = arith.extsi %260 : i12 to i32
          %266 = arith.addi %X_read_18, %265 : i32
          %267 = arith.index_cast %266 : i32 to index
          %268 = arith.index_cast %261 : i5 to index
          %X_read_19 = coredsl.state.read %abv_X_47[%268] : vector<32xi32>, index -> i32
          %269 = arith.trunci %X_read_19 : i32 to i8
          %abv_MEM_39 = coredsl.state.update %abv_MEM_38[%267], %269 : vector<4294967296xi8>, index, i8 -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_47, %PC_54, %abv_MEM_39, %abv_FENCE_38, %abv_RES_46, %PRIV_46, %DPC_46, %263 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb17(%270: i12, %271: i5, %272: i5, %abv_X_48: vector<32xi32>, %PC_55: i32, %abv_MEM_40: vector<4294967296xi8>, %abv_FENCE_39: vector<8xi32>, %abv_RES_47: vector<8xi8>, %PRIV_47: i3, %DPC_47: i32):
          %273 = arith.constant false
          %274 = arith.index_cast %272 : i5 to index
          %X_read_20 = coredsl.state.read %abv_X_48[%274] : vector<32xi32>, index -> i32
          %275 = arith.extsi %270 : i12 to i32
          %276 = arith.addi %X_read_20, %275 : i32
          %277 = arith.index_cast %276 : i32 to index
          %278 = arith.index_cast %271 : i5 to index
          %X_read_21 = coredsl.state.read %abv_X_48[%278] : vector<32xi32>, index -> i32
          %279 = arith.trunci %X_read_21 : i32 to i16
          %280 = arith.constant dense<0> : vector<2xi8>
          %281 = comb.extract %279 from 0 :  (i16) -> i8
          %282 = vector.insert %281, %280 [0] : i8 into vector<2xi8>
          %283 = comb.extract %279 from 8 :  (i16) -> i8
          %284 = vector.insert %283, %282 [1] : i8 into vector<2xi8>
          %abv_MEM_41 = coredsl.state.update %abv_MEM_40[%277 x 2], %284 : vector<4294967296xi8>, index, vector<2xi8> -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_48, %PC_55, %abv_MEM_41, %abv_FENCE_39, %abv_RES_47, %PRIV_47, %DPC_47, %273 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb18(%285: i12, %286: i5, %287: i5, %abv_X_49: vector<32xi32>, %PC_56: i32, %abv_MEM_42: vector<4294967296xi8>, %abv_FENCE_40: vector<8xi32>, %abv_RES_48: vector<8xi8>, %PRIV_48: i3, %DPC_48: i32):
          %288 = arith.constant false
          %289 = arith.index_cast %287 : i5 to index
          %X_read_22 = coredsl.state.read %abv_X_49[%289] : vector<32xi32>, index -> i32
          %290 = arith.extsi %285 : i12 to i32
          %291 = arith.addi %X_read_22, %290 : i32
          %292 = arith.index_cast %291 : i32 to index
          %293 = arith.index_cast %286 : i5 to index
          %X_read_23 = coredsl.state.read %abv_X_49[%293] : vector<32xi32>, index -> i32
          %294 = arith.constant dense<0> : vector<4xi8>
          %295 = comb.extract %X_read_23 from 0 :  (i32) -> i8
          %296 = vector.insert %295, %294 [0] : i8 into vector<4xi8>
          %297 = comb.extract %X_read_23 from 8 :  (i32) -> i8
          %298 = vector.insert %297, %296 [1] : i8 into vector<4xi8>
          %299 = comb.extract %X_read_23 from 16 :  (i32) -> i8
          %300 = vector.insert %299, %298 [2] : i8 into vector<4xi8>
          %301 = comb.extract %X_read_23 from 24 :  (i32) -> i8
          %302 = vector.insert %301, %300 [3] : i8 into vector<4xi8>
          %abv_MEM_43 = coredsl.state.update %abv_MEM_42[%292 x 4], %302 : vector<4294967296xi8>, index, vector<4xi8> -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_49, %PC_56, %abv_MEM_43, %abv_FENCE_40, %abv_RES_48, %PRIV_48, %DPC_48, %288 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ADDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb19(%303: i12, %304: i5, %305: i5, %abv_X_50: vector<32xi32>, %PC_57: i32, %abv_MEM_44: vector<4294967296xi8>, %abv_FENCE_41: vector<8xi32>, %abv_RES_49: vector<8xi8>, %PRIV_49: i3, %DPC_49: i32):
          %306 = arith.constant false
          %307 = arith.constant 0 : i5
          %308 = arith.cmpi ne, %305, %307 : i5
          %abv_X_51, %PC_58, %abv_MEM_45, %abv_FENCE_42, %abv_RES_50, %PRIV_50, %DPC_50, %pc_written_23 = scf.if %308 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %309 = arith.index_cast %305 : i5 to index
            %310 = arith.index_cast %304 : i5 to index
            %X_read_24 = coredsl.state.read %abv_X_50[%310] : vector<32xi32>, index -> i32
            %311 = arith.extsi %303 : i12 to i32
            %312 = arith.addi %X_read_24, %311 : i32
            %abv_X_52 = coredsl.state.update %abv_X_50[%309], %312 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_52, %PC_57, %abv_MEM_44, %abv_FENCE_41, %abv_RES_49, %PRIV_49, %DPC_49, %306 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_51, %PC_58, %abv_MEM_45, %abv_FENCE_42, %abv_RES_50, %PRIV_50, %DPC_50, %pc_written_23 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb20(%313: i12, %314: i5, %315: i5, %abv_X_53: vector<32xi32>, %PC_59: i32, %abv_MEM_46: vector<4294967296xi8>, %abv_FENCE_43: vector<8xi32>, %abv_RES_51: vector<8xi8>, %PRIV_51: i3, %DPC_51: i32):
          %316 = arith.constant false
          %317 = arith.constant 0 : i5
          %318 = arith.cmpi ne, %315, %317 : i5
          %abv_X_54, %PC_60, %abv_MEM_47, %abv_FENCE_44, %abv_RES_52, %PRIV_52, %DPC_52, %pc_written_24 = scf.if %318 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %319 = arith.index_cast %315 : i5 to index
            %320 = arith.index_cast %314 : i5 to index
            %X_read_25 = coredsl.state.read %abv_X_53[%320] : vector<32xi32>, index -> i32
            %321 = arith.extsi %313 : i12 to i32
            %322 = arith.cmpi slt, %X_read_25, %321 : i32
            %323 = arith.extui %322 : i1 to i32
            %abv_X_55 = coredsl.state.update %abv_X_53[%319], %323 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_55, %PC_59, %abv_MEM_46, %abv_FENCE_43, %abv_RES_51, %PRIV_51, %DPC_51, %316 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_54, %PC_60, %abv_MEM_47, %abv_FENCE_44, %abv_RES_52, %PRIV_52, %DPC_52, %pc_written_24 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTIU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb21(%324: i12, %325: i5, %326: i5, %abv_X_56: vector<32xi32>, %PC_61: i32, %abv_MEM_48: vector<4294967296xi8>, %abv_FENCE_45: vector<8xi32>, %abv_RES_53: vector<8xi8>, %PRIV_53: i3, %DPC_53: i32):
          %327 = arith.constant false
          %328 = arith.constant 0 : i5
          %329 = arith.cmpi ne, %326, %328 : i5
          %abv_X_57, %PC_62, %abv_MEM_49, %abv_FENCE_46, %abv_RES_54, %PRIV_54, %DPC_54, %pc_written_25 = scf.if %329 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %330 = arith.index_cast %326 : i5 to index
            %331 = arith.index_cast %325 : i5 to index
            %X_read_26 = coredsl.state.read %abv_X_56[%331] : vector<32xi32>, index -> i32
            %332 = arith.extsi %324 : i12 to i32
            %333 = arith.cmpi ult, %X_read_26, %332 : i32
            %334 = arith.extui %333 : i1 to i32
            %abv_X_58 = coredsl.state.update %abv_X_56[%330], %334 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_58, %PC_61, %abv_MEM_48, %abv_FENCE_45, %abv_RES_53, %PRIV_53, %DPC_53, %327 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_57, %PC_62, %abv_MEM_49, %abv_FENCE_46, %abv_RES_54, %PRIV_54, %DPC_54, %pc_written_25 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"XORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb22(%335: i12, %336: i5, %337: i5, %abv_X_59: vector<32xi32>, %PC_63: i32, %abv_MEM_50: vector<4294967296xi8>, %abv_FENCE_47: vector<8xi32>, %abv_RES_55: vector<8xi8>, %PRIV_55: i3, %DPC_55: i32):
          %338 = arith.constant false
          %339 = arith.constant 0 : i5
          %340 = arith.cmpi ne, %337, %339 : i5
          %abv_X_60, %PC_64, %abv_MEM_51, %abv_FENCE_48, %abv_RES_56, %PRIV_56, %DPC_56, %pc_written_26 = scf.if %340 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %341 = arith.index_cast %337 : i5 to index
            %342 = arith.index_cast %336 : i5 to index
            %X_read_27 = coredsl.state.read %abv_X_59[%342] : vector<32xi32>, index -> i32
            %343 = arith.extsi %335 : i12 to i32
            %344 = arith.xori %X_read_27, %343 : i32
            %abv_X_61 = coredsl.state.update %abv_X_59[%341], %344 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_61, %PC_63, %abv_MEM_50, %abv_FENCE_47, %abv_RES_55, %PRIV_55, %DPC_55, %338 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_60, %PC_64, %abv_MEM_51, %abv_FENCE_48, %abv_RES_56, %PRIV_56, %DPC_56, %pc_written_26 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb23(%345: i12, %346: i5, %347: i5, %abv_X_62: vector<32xi32>, %PC_65: i32, %abv_MEM_52: vector<4294967296xi8>, %abv_FENCE_49: vector<8xi32>, %abv_RES_57: vector<8xi8>, %PRIV_57: i3, %DPC_57: i32):
          %348 = arith.constant false
          %349 = arith.constant 0 : i5
          %350 = arith.cmpi ne, %347, %349 : i5
          %abv_X_63, %PC_66, %abv_MEM_53, %abv_FENCE_50, %abv_RES_58, %PRIV_58, %DPC_58, %pc_written_27 = scf.if %350 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %351 = arith.index_cast %347 : i5 to index
            %352 = arith.index_cast %346 : i5 to index
            %X_read_28 = coredsl.state.read %abv_X_62[%352] : vector<32xi32>, index -> i32
            %353 = arith.extsi %345 : i12 to i32
            %354 = arith.ori %X_read_28, %353 : i32
            %abv_X_64 = coredsl.state.update %abv_X_62[%351], %354 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_64, %PC_65, %abv_MEM_52, %abv_FENCE_49, %abv_RES_57, %PRIV_57, %DPC_57, %348 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_63, %PC_66, %abv_MEM_53, %abv_FENCE_50, %abv_RES_58, %PRIV_58, %DPC_58, %pc_written_27 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ANDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb24(%355: i12, %356: i5, %357: i5, %abv_X_65: vector<32xi32>, %PC_67: i32, %abv_MEM_54: vector<4294967296xi8>, %abv_FENCE_51: vector<8xi32>, %abv_RES_59: vector<8xi8>, %PRIV_59: i3, %DPC_59: i32):
          %358 = arith.constant false
          %359 = arith.constant 0 : i5
          %360 = arith.cmpi ne, %357, %359 : i5
          %abv_X_66, %PC_68, %abv_MEM_55, %abv_FENCE_52, %abv_RES_60, %PRIV_60, %DPC_60, %pc_written_28 = scf.if %360 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %361 = arith.index_cast %357 : i5 to index
            %362 = arith.index_cast %356 : i5 to index
            %X_read_29 = coredsl.state.read %abv_X_65[%362] : vector<32xi32>, index -> i32
            %363 = arith.extsi %355 : i12 to i32
            %364 = arith.andi %X_read_29, %363 : i32
            %abv_X_67 = coredsl.state.update %abv_X_65[%361], %364 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_67, %PC_67, %abv_MEM_54, %abv_FENCE_51, %abv_RES_59, %PRIV_59, %DPC_59, %358 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_66, %PC_68, %abv_MEM_55, %abv_FENCE_52, %abv_RES_60, %PRIV_60, %DPC_60, %pc_written_28 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb25(%365: i5, %366: i5, %367: i5, %abv_X_68: vector<32xi32>, %PC_69: i32, %abv_MEM_56: vector<4294967296xi8>, %abv_FENCE_53: vector<8xi32>, %abv_RES_61: vector<8xi8>, %PRIV_61: i3, %DPC_61: i32):
          %368 = arith.constant false
          %369 = arith.constant 0 : i5
          %370 = arith.cmpi ne, %367, %369 : i5
          %abv_X_69, %PC_70, %abv_MEM_57, %abv_FENCE_54, %abv_RES_62, %PRIV_62, %DPC_62, %pc_written_29 = scf.if %370 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %371 = arith.index_cast %367 : i5 to index
            %372 = arith.index_cast %366 : i5 to index
            %X_read_30 = coredsl.state.read %abv_X_68[%372] : vector<32xi32>, index -> i32
            %373 = arith.extui %365 : i5 to i32
            %374 = arith.shli %X_read_30, %373 : i32
            %abv_X_70 = coredsl.state.update %abv_X_68[%371], %374 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_70, %PC_69, %abv_MEM_56, %abv_FENCE_53, %abv_RES_61, %PRIV_61, %DPC_61, %368 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_69, %PC_70, %abv_MEM_57, %abv_FENCE_54, %abv_RES_62, %PRIV_62, %DPC_62, %pc_written_29 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb26(%375: i5, %376: i5, %377: i5, %abv_X_71: vector<32xi32>, %PC_71: i32, %abv_MEM_58: vector<4294967296xi8>, %abv_FENCE_55: vector<8xi32>, %abv_RES_63: vector<8xi8>, %PRIV_63: i3, %DPC_63: i32):
          %378 = arith.constant false
          %379 = arith.constant 0 : i5
          %380 = arith.cmpi ne, %377, %379 : i5
          %abv_X_72, %PC_72, %abv_MEM_59, %abv_FENCE_56, %abv_RES_64, %PRIV_64, %DPC_64, %pc_written_30 = scf.if %380 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %381 = arith.index_cast %377 : i5 to index
            %382 = arith.index_cast %376 : i5 to index
            %X_read_31 = coredsl.state.read %abv_X_71[%382] : vector<32xi32>, index -> i32
            %383 = arith.extui %375 : i5 to i32
            %384 = arith.shrui %X_read_31, %383 : i32
            %abv_X_73 = coredsl.state.update %abv_X_71[%381], %384 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_73, %PC_71, %abv_MEM_58, %abv_FENCE_55, %abv_RES_63, %PRIV_63, %DPC_63, %378 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_72, %PC_72, %abv_MEM_59, %abv_FENCE_56, %abv_RES_64, %PRIV_64, %DPC_64, %pc_written_30 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRAI", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb27(%385: i5, %386: i5, %387: i5, %abv_X_74: vector<32xi32>, %PC_73: i32, %abv_MEM_60: vector<4294967296xi8>, %abv_FENCE_57: vector<8xi32>, %abv_RES_65: vector<8xi8>, %PRIV_65: i3, %DPC_65: i32):
          %388 = arith.constant false
          %389 = arith.constant 0 : i5
          %390 = arith.cmpi ne, %387, %389 : i5
          %abv_X_75, %PC_74, %abv_MEM_61, %abv_FENCE_58, %abv_RES_66, %PRIV_66, %DPC_66, %pc_written_31 = scf.if %390 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %391 = arith.index_cast %387 : i5 to index
            %392 = arith.index_cast %386 : i5 to index
            %X_read_32 = coredsl.state.read %abv_X_74[%392] : vector<32xi32>, index -> i32
            %393 = arith.extui %385 : i5 to i32
            %394 = arith.shrsi %X_read_32, %393 : i32
            %abv_X_76 = coredsl.state.update %abv_X_74[%391], %394 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_76, %PC_73, %abv_MEM_60, %abv_FENCE_57, %abv_RES_65, %PRIV_65, %DPC_65, %388 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_75, %PC_74, %abv_MEM_61, %abv_FENCE_58, %abv_RES_66, %PRIV_66, %DPC_66, %pc_written_31 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ADD", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb28(%395: i5, %396: i5, %397: i5, %abv_X_77: vector<32xi32>, %PC_75: i32, %abv_MEM_62: vector<4294967296xi8>, %abv_FENCE_59: vector<8xi32>, %abv_RES_67: vector<8xi8>, %PRIV_67: i3, %DPC_67: i32):
          %398 = arith.constant false
          %399 = arith.constant 0 : i5
          %400 = arith.cmpi ne, %397, %399 : i5
          %abv_X_78, %PC_76, %abv_MEM_63, %abv_FENCE_60, %abv_RES_68, %PRIV_68, %DPC_68, %pc_written_32 = scf.if %400 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %401 = arith.index_cast %397 : i5 to index
            %402 = arith.index_cast %396 : i5 to index
            %X_read_33 = coredsl.state.read %abv_X_77[%402] : vector<32xi32>, index -> i32
            %403 = arith.index_cast %395 : i5 to index
            %X_read_34 = coredsl.state.read %abv_X_77[%403] : vector<32xi32>, index -> i32
            %404 = arith.addi %X_read_33, %X_read_34 : i32
            %abv_X_79 = coredsl.state.update %abv_X_77[%401], %404 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_79, %PC_75, %abv_MEM_62, %abv_FENCE_59, %abv_RES_67, %PRIV_67, %DPC_67, %398 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_78, %PC_76, %abv_MEM_63, %abv_FENCE_60, %abv_RES_68, %PRIV_68, %DPC_68, %pc_written_32 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SUB", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb29(%405: i5, %406: i5, %407: i5, %abv_X_80: vector<32xi32>, %PC_77: i32, %abv_MEM_64: vector<4294967296xi8>, %abv_FENCE_61: vector<8xi32>, %abv_RES_69: vector<8xi8>, %PRIV_69: i3, %DPC_69: i32):
          %408 = arith.constant false
          %409 = arith.constant 0 : i5
          %410 = arith.cmpi ne, %407, %409 : i5
          %abv_X_81, %PC_78, %abv_MEM_65, %abv_FENCE_62, %abv_RES_70, %PRIV_70, %DPC_70, %pc_written_33 = scf.if %410 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %411 = arith.index_cast %407 : i5 to index
            %412 = arith.index_cast %406 : i5 to index
            %X_read_35 = coredsl.state.read %abv_X_80[%412] : vector<32xi32>, index -> i32
            %413 = arith.index_cast %405 : i5 to index
            %X_read_36 = coredsl.state.read %abv_X_80[%413] : vector<32xi32>, index -> i32
            %414 = arith.subi %X_read_35, %X_read_36 : i32
            %abv_X_82 = coredsl.state.update %abv_X_80[%411], %414 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_82, %PC_77, %abv_MEM_64, %abv_FENCE_61, %abv_RES_69, %PRIV_69, %DPC_69, %408 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_81, %PC_78, %abv_MEM_65, %abv_FENCE_62, %abv_RES_70, %PRIV_70, %DPC_70, %pc_written_33 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb30(%415: i5, %416: i5, %417: i5, %abv_X_83: vector<32xi32>, %PC_79: i32, %abv_MEM_66: vector<4294967296xi8>, %abv_FENCE_63: vector<8xi32>, %abv_RES_71: vector<8xi8>, %PRIV_71: i3, %DPC_71: i32):
          %418 = arith.constant false
          %419 = arith.constant 0 : i5
          %420 = arith.cmpi ne, %417, %419 : i5
          %abv_X_84, %PC_80, %abv_MEM_67, %abv_FENCE_64, %abv_RES_72, %PRIV_72, %DPC_72, %pc_written_34 = scf.if %420 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %421 = arith.index_cast %417 : i5 to index
            %422 = arith.index_cast %416 : i5 to index
            %X_read_37 = coredsl.state.read %abv_X_83[%422] : vector<32xi32>, index -> i32
            %423 = arith.index_cast %415 : i5 to index
            %X_read_38 = coredsl.state.read %abv_X_83[%423] : vector<32xi32>, index -> i32
            %424 = arith.constant 32 : i32
            %425 = arith.constant true
            %426 = arith.extui %425 : i1 to i32
            %427 = arith.subi %424, %426 : i32
            %428 = arith.andi %X_read_38, %427 : i32
            %429 = arith.shli %X_read_37, %428 : i32
            %abv_X_85 = coredsl.state.update %abv_X_83[%421], %429 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_85, %PC_79, %abv_MEM_66, %abv_FENCE_63, %abv_RES_71, %PRIV_71, %DPC_71, %418 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_84, %PC_80, %abv_MEM_67, %abv_FENCE_64, %abv_RES_72, %PRIV_72, %DPC_72, %pc_written_34 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLT", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb31(%430: i5, %431: i5, %432: i5, %abv_X_86: vector<32xi32>, %PC_81: i32, %abv_MEM_68: vector<4294967296xi8>, %abv_FENCE_65: vector<8xi32>, %abv_RES_73: vector<8xi8>, %PRIV_73: i3, %DPC_73: i32):
          %433 = arith.constant false
          %434 = arith.constant 0 : i5
          %435 = arith.cmpi ne, %432, %434 : i5
          %abv_X_87, %PC_82, %abv_MEM_69, %abv_FENCE_66, %abv_RES_74, %PRIV_74, %DPC_74, %pc_written_35 = scf.if %435 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %436 = arith.index_cast %432 : i5 to index
            %437 = arith.index_cast %431 : i5 to index
            %X_read_39 = coredsl.state.read %abv_X_86[%437] : vector<32xi32>, index -> i32
            %438 = arith.index_cast %430 : i5 to index
            %X_read_40 = coredsl.state.read %abv_X_86[%438] : vector<32xi32>, index -> i32
            %439 = arith.cmpi slt, %X_read_39, %X_read_40 : i32
            %440 = arith.extui %439 : i1 to i32
            %abv_X_88 = coredsl.state.update %abv_X_86[%436], %440 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_88, %PC_81, %abv_MEM_68, %abv_FENCE_65, %abv_RES_73, %PRIV_73, %DPC_73, %433 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_87, %PC_82, %abv_MEM_69, %abv_FENCE_66, %abv_RES_74, %PRIV_74, %DPC_74, %pc_written_35 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTU", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb32(%441: i5, %442: i5, %443: i5, %abv_X_89: vector<32xi32>, %PC_83: i32, %abv_MEM_70: vector<4294967296xi8>, %abv_FENCE_67: vector<8xi32>, %abv_RES_75: vector<8xi8>, %PRIV_75: i3, %DPC_75: i32):
          %444 = arith.constant false
          %445 = arith.constant 0 : i5
          %446 = arith.cmpi ne, %443, %445 : i5
          %abv_X_90, %PC_84, %abv_MEM_71, %abv_FENCE_68, %abv_RES_76, %PRIV_76, %DPC_76, %pc_written_36 = scf.if %446 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %447 = arith.index_cast %443 : i5 to index
            %448 = arith.index_cast %442 : i5 to index
            %X_read_41 = coredsl.state.read %abv_X_89[%448] : vector<32xi32>, index -> i32
            %449 = arith.index_cast %441 : i5 to index
            %X_read_42 = coredsl.state.read %abv_X_89[%449] : vector<32xi32>, index -> i32
            %450 = arith.cmpi ult, %X_read_41, %X_read_42 : i32
            %451 = arith.extui %450 : i1 to i32
            %abv_X_91 = coredsl.state.update %abv_X_89[%447], %451 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_91, %PC_83, %abv_MEM_70, %abv_FENCE_67, %abv_RES_75, %PRIV_75, %DPC_75, %444 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_90, %PC_84, %abv_MEM_71, %abv_FENCE_68, %abv_RES_76, %PRIV_76, %DPC_76, %pc_written_36 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"XOR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb33(%452: i5, %453: i5, %454: i5, %abv_X_92: vector<32xi32>, %PC_85: i32, %abv_MEM_72: vector<4294967296xi8>, %abv_FENCE_69: vector<8xi32>, %abv_RES_77: vector<8xi8>, %PRIV_77: i3, %DPC_77: i32):
          %455 = arith.constant false
          %456 = arith.constant 0 : i5
          %457 = arith.cmpi ne, %454, %456 : i5
          %abv_X_93, %PC_86, %abv_MEM_73, %abv_FENCE_70, %abv_RES_78, %PRIV_78, %DPC_78, %pc_written_37 = scf.if %457 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %458 = arith.index_cast %454 : i5 to index
            %459 = arith.index_cast %453 : i5 to index
            %X_read_43 = coredsl.state.read %abv_X_92[%459] : vector<32xi32>, index -> i32
            %460 = arith.index_cast %452 : i5 to index
            %X_read_44 = coredsl.state.read %abv_X_92[%460] : vector<32xi32>, index -> i32
            %461 = arith.xori %X_read_43, %X_read_44 : i32
            %abv_X_94 = coredsl.state.update %abv_X_92[%458], %461 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_94, %PC_85, %abv_MEM_72, %abv_FENCE_69, %abv_RES_77, %PRIV_77, %DPC_77, %455 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_93, %PC_86, %abv_MEM_73, %abv_FENCE_70, %abv_RES_78, %PRIV_78, %DPC_78, %pc_written_37 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb34(%462: i5, %463: i5, %464: i5, %abv_X_95: vector<32xi32>, %PC_87: i32, %abv_MEM_74: vector<4294967296xi8>, %abv_FENCE_71: vector<8xi32>, %abv_RES_79: vector<8xi8>, %PRIV_79: i3, %DPC_79: i32):
          %465 = arith.constant false
          %466 = arith.constant 0 : i5
          %467 = arith.cmpi ne, %464, %466 : i5
          %abv_X_96, %PC_88, %abv_MEM_75, %abv_FENCE_72, %abv_RES_80, %PRIV_80, %DPC_80, %pc_written_38 = scf.if %467 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %468 = arith.index_cast %464 : i5 to index
            %469 = arith.index_cast %463 : i5 to index
            %X_read_45 = coredsl.state.read %abv_X_95[%469] : vector<32xi32>, index -> i32
            %470 = arith.index_cast %462 : i5 to index
            %X_read_46 = coredsl.state.read %abv_X_95[%470] : vector<32xi32>, index -> i32
            %471 = arith.constant 32 : i32
            %472 = arith.constant true
            %473 = arith.extui %472 : i1 to i32
            %474 = arith.subi %471, %473 : i32
            %475 = arith.andi %X_read_46, %474 : i32
            %476 = arith.shrui %X_read_45, %475 : i32
            %abv_X_97 = coredsl.state.update %abv_X_95[%468], %476 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_97, %PC_87, %abv_MEM_74, %abv_FENCE_71, %abv_RES_79, %PRIV_79, %DPC_79, %465 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_96, %PC_88, %abv_MEM_75, %abv_FENCE_72, %abv_RES_80, %PRIV_80, %DPC_80, %pc_written_38 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRA", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb35(%477: i5, %478: i5, %479: i5, %abv_X_98: vector<32xi32>, %PC_89: i32, %abv_MEM_76: vector<4294967296xi8>, %abv_FENCE_73: vector<8xi32>, %abv_RES_81: vector<8xi8>, %PRIV_81: i3, %DPC_81: i32):
          %480 = arith.constant false
          %481 = arith.constant 0 : i5
          %482 = arith.cmpi ne, %479, %481 : i5
          %abv_X_99, %PC_90, %abv_MEM_77, %abv_FENCE_74, %abv_RES_82, %PRIV_82, %DPC_82, %pc_written_39 = scf.if %482 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %483 = arith.index_cast %479 : i5 to index
            %484 = arith.index_cast %478 : i5 to index
            %X_read_47 = coredsl.state.read %abv_X_98[%484] : vector<32xi32>, index -> i32
            %485 = arith.index_cast %477 : i5 to index
            %X_read_48 = coredsl.state.read %abv_X_98[%485] : vector<32xi32>, index -> i32
            %486 = arith.constant 32 : i32
            %487 = arith.constant true
            %488 = arith.extui %487 : i1 to i32
            %489 = arith.subi %486, %488 : i32
            %490 = arith.andi %X_read_48, %489 : i32
            %491 = arith.shrsi %X_read_47, %490 : i32
            %abv_X_100 = coredsl.state.update %abv_X_98[%483], %491 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_100, %PC_89, %abv_MEM_76, %abv_FENCE_73, %abv_RES_81, %PRIV_81, %DPC_81, %480 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_99, %PC_90, %abv_MEM_77, %abv_FENCE_74, %abv_RES_82, %PRIV_82, %DPC_82, %pc_written_39 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"OR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb36(%492: i5, %493: i5, %494: i5, %abv_X_101: vector<32xi32>, %PC_91: i32, %abv_MEM_78: vector<4294967296xi8>, %abv_FENCE_75: vector<8xi32>, %abv_RES_83: vector<8xi8>, %PRIV_83: i3, %DPC_83: i32):
          %495 = arith.constant false
          %496 = arith.constant 0 : i5
          %497 = arith.cmpi ne, %494, %496 : i5
          %abv_X_102, %PC_92, %abv_MEM_79, %abv_FENCE_76, %abv_RES_84, %PRIV_84, %DPC_84, %pc_written_40 = scf.if %497 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %498 = arith.index_cast %494 : i5 to index
            %499 = arith.index_cast %493 : i5 to index
            %X_read_49 = coredsl.state.read %abv_X_101[%499] : vector<32xi32>, index -> i32
            %500 = arith.index_cast %492 : i5 to index
            %X_read_50 = coredsl.state.read %abv_X_101[%500] : vector<32xi32>, index -> i32
            %501 = arith.ori %X_read_49, %X_read_50 : i32
            %abv_X_103 = coredsl.state.update %abv_X_101[%498], %501 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_103, %PC_91, %abv_MEM_78, %abv_FENCE_75, %abv_RES_83, %PRIV_83, %DPC_83, %495 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_102, %PC_92, %abv_MEM_79, %abv_FENCE_76, %abv_RES_84, %PRIV_84, %DPC_84, %pc_written_40 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"AND", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb37(%502: i5, %503: i5, %504: i5, %abv_X_104: vector<32xi32>, %PC_93: i32, %abv_MEM_80: vector<4294967296xi8>, %abv_FENCE_77: vector<8xi32>, %abv_RES_85: vector<8xi8>, %PRIV_85: i3, %DPC_85: i32):
          %505 = arith.constant false
          %506 = arith.constant 0 : i5
          %507 = arith.cmpi ne, %504, %506 : i5
          %abv_X_105, %PC_94, %abv_MEM_81, %abv_FENCE_78, %abv_RES_86, %PRIV_86, %DPC_86, %pc_written_41 = scf.if %507 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %508 = arith.index_cast %504 : i5 to index
            %509 = arith.index_cast %503 : i5 to index
            %X_read_51 = coredsl.state.read %abv_X_104[%509] : vector<32xi32>, index -> i32
            %510 = arith.index_cast %502 : i5 to index
            %X_read_52 = coredsl.state.read %abv_X_104[%510] : vector<32xi32>, index -> i32
            %511 = arith.andi %X_read_51, %X_read_52 : i32
            %abv_X_106 = coredsl.state.update %abv_X_104[%508], %511 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_106, %PC_93, %abv_MEM_80, %abv_FENCE_77, %abv_RES_85, %PRIV_85, %DPC_85, %505 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_105, %PC_94, %abv_MEM_81, %abv_FENCE_78, %abv_RES_86, %PRIV_86, %DPC_86, %pc_written_41 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"FENCE", [], [#coredsl.encoding<"field", none, "fm", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "pred", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "succ", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 15 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{pred}, {succ} ({fm} , {name(rs1)}, {name(rd)})"> {
        ^bb38(%512: i4, %513: i4, %514: i4, %515: i5, %516: i5, %abv_X_107: vector<32xi32>, %PC_95: i32, %abv_MEM_82: vector<4294967296xi8>, %abv_FENCE_79: vector<8xi32>, %abv_RES_87: vector<8xi8>, %PRIV_87: i3, %DPC_87: i32):
          %517 = arith.constant false
          %518 = arith.constant 0 : i32
          %519 = arith.index_cast %518 : i32 to index
          %520 = comb.concat %513, %514 : i4, i4
          %521 = arith.extui %520 : i8 to i32
          %abv_FENCE_80 = coredsl.state.update %abv_FENCE_79[%519], %521 : vector<8xi32>, index, i32 -> vector<8xi32>
          coredsl.exec_yield %abv_X_107, %PC_95, %abv_MEM_82, %abv_FENCE_80, %abv_RES_87, %PRIV_87, %DPC_87, %517 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ECALL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 0 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb39(%abv_X_108: vector<32xi32>, %PC_96: i32, %abv_MEM_83: vector<4294967296xi8>, %abv_FENCE_81: vector<8xi32>, %abv_RES_88: vector<8xi8>, %PRIV_88: i3, %DPC_88: i32):
          %522 = arith.constant false
          %523 = arith.extui %522 : i1 to i32
          %524 = arith.constant -5 : i4
          %525 = arith.extui %524 : i4 to i32
          %PC_read_18 = coredsl.state.read %PC_96 : i32 -> i32
          %DPC_89 = coredsl.state.update %DPC_88, %PC_read_18 : i32, i32 -> i32
          %526 = arith.constant -1 : i2
          %527 = arith.extui %526 : i2 to i3
          %PRIV_89 = coredsl.state.update %PRIV_88, %527 : i3, i3 -> i3
          %PC_97 = coredsl.state.update %PC_96, %525 : i32, i32 -> i32
          %528 = arith.constant true
          %529 = arith.index_cast %522 : i1 to index
          %530 = arith.trunci %523 : i32 to i8
          %abv_RES_89 = coredsl.state.update %abv_RES_88[%529], %530 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_108, %PC_97, %abv_MEM_83, %abv_FENCE_81, %abv_RES_89, %PRIV_89, %DPC_89, %528 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"EBREAK", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 1 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb40(%abv_X_109: vector<32xi32>, %PC_98: i32, %abv_MEM_84: vector<4294967296xi8>, %abv_FENCE_82: vector<8xi32>, %abv_RES_90: vector<8xi8>, %PRIV_90: i3, %DPC_90: i32):
          %531 = arith.constant false
          %532 = arith.extui %531 : i1 to i32
          %533 = arith.constant 3 : i32
          %PC_read_19 = coredsl.state.read %PC_98 : i32 -> i32
          %DPC_91 = coredsl.state.update %DPC_90, %PC_read_19 : i32, i32 -> i32
          %534 = arith.constant -1 : i2
          %535 = arith.extui %534 : i2 to i3
          %PRIV_91 = coredsl.state.update %PRIV_90, %535 : i3, i3 -> i3
          %PC_99 = coredsl.state.update %PC_98, %533 : i32, i32 -> i32
          %536 = arith.constant true
          %537 = arith.index_cast %531 : i1 to index
          %538 = arith.trunci %532 : i32 to i8
          %abv_RES_91 = coredsl.state.update %abv_RES_90[%537], %538 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_109, %PC_99, %abv_MEM_84, %abv_FENCE_82, %abv_RES_91, %PRIV_91, %DPC_91, %536 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"MRET", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 24 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 2 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb41(%abv_X_110: vector<32xi32>, %PC_100: i32, %abv_MEM_85: vector<4294967296xi8>, %abv_FENCE_83: vector<8xi32>, %abv_RES_92: vector<8xi8>, %PRIV_92: i3, %DPC_92: i32):
          %539 = arith.constant -1 : i2
          %540 = arith.extui %539 : i2 to i32
          %DPC_read = coredsl.state.read %DPC_92 : i32 -> i32
          %PC_101 = coredsl.state.update %PC_100, %DPC_read : i32, i32 -> i32
          %541 = arith.constant true
          %542 = arith.trunci %540 : i32 to i3
          %PRIV_93 = coredsl.state.update %PRIV_92, %542 : i3, i3 -> i3
          coredsl.exec_yield %abv_X_110, %PC_101, %abv_MEM_85, %abv_FENCE_83, %abv_RES_92, %PRIV_93, %DPC_92, %541 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"WFI", [], [#coredsl.encoding<"value", 8 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 5 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb42(%abv_X_111: vector<32xi32>, %PC_102: i32, %abv_MEM_86: vector<4294967296xi8>, %abv_FENCE_84: vector<8xi32>, %abv_RES_93: vector<8xi8>, %PRIV_94: i3, %DPC_93: i32):
          %543 = arith.constant false
          %544 = arith.constant true
          %545 = arith.extui %544 : i1 to i32
          %546 = arith.index_cast %543 : i1 to index
          %547 = arith.trunci %545 : i32 to i8
          %abv_RES_94 = coredsl.state.update %abv_RES_93[%546], %547 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_111, %PC_102, %abv_MEM_86, %abv_FENCE_84, %abv_RES_94, %PRIV_94, %DPC_93, %543 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
      }
    }
  }
  func.func @rv32i_run(%548: index, %549: vector<32xi32>, %550: i32, %551: vector<4294967296xi8>, %552: vector<8xi32>, %553: vector<8xi8>, %554: i3, %555: i32) -> (i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32) {
    %556 = arith.constant 0 : index
    %557 = arith.constant 1 : index
    %pc_written_42 = arith.constant false
    %558, %559, %560, %561, %562, %563, %564, %565, %566 = scf.while (%567 = %556, %568 = %pc_written_42, %569 = %549, %570 = %550, %571 = %551, %572 = %552, %573 = %553, %574 = %554, %575 = %555) : (index, i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32) -> (index, i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32) {
      %576 = arith.cmpi ult, %567, %548 : index
      %577 = arith.constant true
      %578 = comb.xor %568, %577 : i1
      %579 = comb.and %576, %578 : i1
      scf.condition(%579) %567, %568, %569, %570, %571, %572, %573, %574, %575 : index, i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32
    } do {
    ^bb43(%580: index, %581: i1, %abv_X_112: vector<32xi32>, %PC_103: i32, %abv_MEM_87: vector<4294967296xi8>, %abv_FENCE_85: vector<8xi32>, %abv_RES_95: vector<8xi8>, %PRIV_95: i3, %DPC_94: i32):
      %fetch_bytes = coredsl.state.read %abv_MEM_87[%PC_103 x 4] : vector<4294967296xi8>, i32 -> vector<4xi8>
      %fetch_b0 = vector.extract %fetch_bytes[0] : i8 from vector<4xi8>
      %fetch_b1 = vector.extract %fetch_bytes[1] : i8 from vector<4xi8>
      %fetch_b2 = vector.extract %fetch_bytes[2] : i8 from vector<4xi8>
      %fetch_b3 = vector.extract %fetch_bytes[3] : i8 from vector<4xi8>
      %582 = comb.concat %fetch_b3, %fetch_b2, %fetch_b1, %fetch_b0 : i8, i8, i8, i8
      %583 = comb.extract %582 from 2 :  (i32) -> i5
      %584 = comb.extract %582 from 12 :  (i32) -> i3
      %585 = comb.extract %582 from 0 :  (i32) -> i7
      %586 = comb.concat %584, %585 : i3, i7
      %587 = coredsl.extract_match_any %586[0, 10) cases {3 => ["LB"]} : i10
      %588 = comb.extract %582 from 20 :  (i32) -> i12
      %589 = comb.extract %582 from 15 :  (i32) -> i5
      %590 = comb.extract %582 from 7 :  (i32) -> i5
      %591 = arith.constant 32 : i32
      %592 = arith.index_cast %589 : i5 to index
      %X_read_53 = coredsl.state.read %abv_X_112[%592] : vector<32xi32>, index -> i32
      %593 = arith.extsi %588 : i12 to i32
      %594 = arith.addi %X_read_53, %593 : i32
      %595 = arith.index_cast %594 : i32 to index
      %MEM_read_2 = coredsl.state.read %abv_MEM_87[%595] : vector<4294967296xi8>, index -> i8
      %596 = arith.constant 0 : i5
      %597 = arith.cmpi ne, %590, %596 : i5
      %598 = arith.index_cast %590 : i5 to index
      %599 = arith.extsi %MEM_read_2 : i8 to i32
      %600 = coredsl.extract_match_any %584[0, 3) cases {0 => ["LB"]} : i3
      %601 = coredsl.extract_match_any %583[0, 5) cases {0 => ["LB", "LBU", "LH", "LHU", "LW"]} : i5
      %pc_written_43 = arith.constant true
      %602 = coredsl.extract_match_any %586[0, 10) cases {131 => ["LH"]} : i10
      %MEM_read_vec_3 = coredsl.state.read %abv_MEM_87[%595 x 2] : vector<4294967296xi8>, index -> vector<2xi8>
      %603 = vector.extract %MEM_read_vec_3[0] : i8 from vector<2xi8>
      %604 = vector.extract %MEM_read_vec_3[1] : i8 from vector<2xi8>
      %605 = comb.concat %604, %603 : i8, i8
      %606 = arith.extsi %605 : i16 to i32
      %607 = coredsl.extract_match_any %584[0, 3) cases {1 => ["LH"]} : i3
      %608 = coredsl.extract_match_any %586[0, 10) cases {259 => ["LW"]} : i10
      %MEM_read_vec_4 = coredsl.state.read %abv_MEM_87[%595 x 4] : vector<4294967296xi8>, index -> vector<4xi8>
      %609 = vector.extract %MEM_read_vec_4[0] : i8 from vector<4xi8>
      %610 = vector.extract %MEM_read_vec_4[1] : i8 from vector<4xi8>
      %611 = vector.extract %MEM_read_vec_4[2] : i8 from vector<4xi8>
      %612 = vector.extract %MEM_read_vec_4[3] : i8 from vector<4xi8>
      %613 = comb.concat %612, %611, %610, %609 : i8, i8, i8, i8
      %614 = coredsl.extract_match_any %584[0, 3) cases {2 => ["LW"]} : i3
      %615 = coredsl.extract_match_any %586[0, 10) cases {515 => ["LBU"]} : i10
      %616 = arith.extui %MEM_read_2 : i8 to i32
      %617 = coredsl.extract_match_any %584[0, 3) cases {4 => ["LBU"]} : i3
      %618 = coredsl.extract_match_any %586[0, 10) cases {643 => ["LHU"]} : i10
      %619 = arith.extui %605 : i16 to i32
      %620 = coredsl.extract_match_any %584[0, 3) cases {5 => ["LHU"]} : i3
      %621 = coredsl.extract_match_any %586[0, 10) cases {15 => ["FENCE"]} : i10
      %622 = comb.extract %582 from 24 :  (i32) -> i4
      %623 = comb.extract %582 from 20 :  (i32) -> i4
      %624 = arith.constant 0 : i32
      %625 = arith.index_cast %624 : i32 to index
      %626 = comb.concat %622, %623 : i4, i4
      %627 = arith.extui %626 : i8 to i32
      %628 = coredsl.extract_match_any %583[0, 5) cases {3 => ["FENCE"]} : i5
      %629 = comb.and %628, %621 : i1
      %PC_104 = arith.constant 4 : i32
      %PC_105 = arith.addi %PC_103, %PC_104 : i32
      %PC_106 = comb.xor %pc_written_42, %pc_written_43 : i1
      %630 = coredsl.extract_match_any %586[0, 10) cases {19 => ["ADDI"]} : i10
      %631 = coredsl.extract_match_any %584[0, 3) cases {0 => ["ADDI"]} : i3
      %632 = coredsl.extract_match_any %583[0, 5) cases {4 => ["ADDI", "ANDI", "ORI", "SLLI", "SLTI", "SLTIU", "SRAI", "SRLI", "XORI"]} : i5
      %633 = comb.extract %582 from 25 :  (i32) -> i7
      %634 = comb.concat %633, %584, %585 : i7, i3, i7
      %635 = coredsl.extract_match_any %634[0, 17) cases {147 => ["SLLI"]} : i17
      %636 = comb.extract %582 from 20 :  (i32) -> i5
      %637 = arith.extui %636 : i5 to i32
      %638 = arith.shli %X_read_53, %637 : i32
      %639 = coredsl.extract_match_any %584[0, 3) cases {1 => ["SLLI"]} : i3
      %640 = coredsl.extract_match_any %586[0, 10) cases {275 => ["SLTI"]} : i10
      %641 = arith.cmpi slt, %X_read_53, %593 : i32
      %642 = arith.extui %641 : i1 to i32
      %643 = coredsl.extract_match_any %584[0, 3) cases {2 => ["SLTI"]} : i3
      %644 = coredsl.extract_match_any %586[0, 10) cases {403 => ["SLTIU"]} : i10
      %645 = arith.cmpi ult, %X_read_53, %593 : i32
      %646 = arith.extui %645 : i1 to i32
      %647 = coredsl.extract_match_any %584[0, 3) cases {3 => ["SLTIU"]} : i3
      %648 = coredsl.extract_match_any %586[0, 10) cases {531 => ["XORI"]} : i10
      %649 = arith.xori %X_read_53, %593 : i32
      %650 = coredsl.extract_match_any %584[0, 3) cases {4 => ["XORI"]} : i3
      %651 = comb.extract %582 from 30 :  (i32) -> i1
      %652 = coredsl.extract_match_any %634[0, 17) cases {659 => ["SRLI"]} : i17
      %653 = arith.shrui %X_read_53, %637 : i32
      %654 = coredsl.extract_match_any %651[0, 1) cases {0 => ["SRLI"]} : i1
      %655 = coredsl.extract_match_any %584[0, 3) cases {5 => ["SRAI", "SRLI"]} : i3
      %656 = coredsl.extract_match_any %634[0, 17) cases {33427 => ["SRAI"]} : i17
      %657 = arith.shrsi %X_read_53, %637 : i32
      %658 = coredsl.extract_match_any %651[0, 1) cases {1 => ["SRAI"]} : i1
      %659 = coredsl.extract_match_any %586[0, 10) cases {787 => ["ORI"]} : i10
      %660 = arith.ori %X_read_53, %593 : i32
      %661 = coredsl.extract_match_any %584[0, 3) cases {6 => ["ORI"]} : i3
      %662 = coredsl.extract_match_any %586[0, 10) cases {915 => ["ANDI"]} : i10
      %663 = arith.andi %X_read_53, %593 : i32
      %664 = coredsl.extract_match_any %584[0, 3) cases {7 => ["ANDI"]} : i3
      %665 = coredsl.extract_match_any %585[0, 7) cases {23 => ["AUIPC"]} : i7
      %666 = comb.extract %582 from 12 :  (i32) -> i20
      %667 = arith.constant 0 : i12
      %668 = comb.concat %666, %667 : i20, i12
      %PC_read_20 = coredsl.state.read %PC_103 : i32 -> i32
      %669 = arith.addi %PC_read_20, %668 : i32
      %670 = coredsl.extract_match_any %583[0, 5) cases {5 => ["AUIPC"]} : i5
      %671 = comb.extract %582 from 12 :  (i32) -> i2
      %672 = coredsl.extract_match_any %586[0, 10) cases {35 => ["SB"]} : i10
      %673 = comb.concat %633, %590 : i7, i5
      %674 = arith.extsi %673 : i12 to i32
      %675 = arith.addi %X_read_53, %674 : i32
      %676 = arith.index_cast %675 : i32 to index
      %677 = arith.index_cast %636 : i5 to index
      %X_read_54 = coredsl.state.read %abv_X_112[%677] : vector<32xi32>, index -> i32
      %678 = arith.trunci %X_read_54 : i32 to i8
      %679 = coredsl.extract_match_any %671[0, 2) cases {0 => ["SB"]} : i2
      %680 = comb.and %679, %672 : i1
      %681 = coredsl.extract_match_any %583[0, 5) cases {8 => ["SB", "SH", "SW"]} : i5
      %682 = coredsl.extract_match_any %586[0, 10) cases {163 => ["SH"]} : i10
      %683 = arith.trunci %X_read_54 : i32 to i16
      %684 = arith.constant dense<0> : vector<2xi8>
      %685 = comb.extract %683 from 0 :  (i16) -> i8
      %686 = vector.insert %685, %684 [0] : i8 into vector<2xi8>
      %687 = comb.extract %683 from 8 :  (i16) -> i8
      %688 = vector.insert %687, %686 [1] : i8 into vector<2xi8>
      %689 = coredsl.extract_match_any %671[0, 2) cases {1 => ["SH"]} : i2
      %690 = comb.and %689, %682 : i1
      %691 = coredsl.extract_match_any %586[0, 10) cases {291 => ["SW"]} : i10
      %692 = arith.constant dense<0> : vector<4xi8>
      %693 = comb.extract %X_read_54 from 0 :  (i32) -> i8
      %694 = vector.insert %693, %692 [0] : i8 into vector<4xi8>
      %695 = comb.extract %X_read_54 from 8 :  (i32) -> i8
      %696 = vector.insert %695, %694 [1] : i8 into vector<4xi8>
      %697 = comb.extract %X_read_54 from 16 :  (i32) -> i8
      %698 = vector.insert %697, %696 [2] : i8 into vector<4xi8>
      %699 = comb.extract %X_read_54 from 24 :  (i32) -> i8
      %700 = vector.insert %699, %698 [3] : i8 into vector<4xi8>
      %701 = coredsl.extract_match_any %671[0, 2) cases {2 => ["SW"]} : i2
      %702 = comb.and %701, %691 : i1
      %703 = comb.concat %651, %584 : i1, i3
      %704 = coredsl.extract_match_any %634[0, 17) cases {51 => ["ADD"]} : i17
      %705 = arith.addi %X_read_53, %X_read_54 : i32
      %706 = coredsl.extract_match_any %703[0, 4) cases {0 => ["ADD"]} : i4
      %707 = coredsl.extract_match_any %583[0, 5) cases {12 => ["ADD", "AND", "OR", "SLL", "SLT", "SLTU", "SRA", "SRL", "SUB", "XOR"]} : i5
      %708 = coredsl.extract_match_any %634[0, 17) cases {179 => ["SLL"]} : i17
      %709 = arith.extui %pc_written_43 : i1 to i32
      %710 = arith.subi %591, %709 : i32
      %711 = arith.andi %X_read_54, %710 : i32
      %712 = arith.shli %X_read_53, %711 : i32
      %713 = coredsl.extract_match_any %703[0, 4) cases {1 => ["SLL"]} : i4
      %714 = coredsl.extract_match_any %634[0, 17) cases {307 => ["SLT"]} : i17
      %715 = arith.cmpi slt, %X_read_53, %X_read_54 : i32
      %716 = arith.extui %715 : i1 to i32
      %717 = coredsl.extract_match_any %703[0, 4) cases {2 => ["SLT"]} : i4
      %718 = coredsl.extract_match_any %634[0, 17) cases {435 => ["SLTU"]} : i17
      %719 = arith.cmpi ult, %X_read_53, %X_read_54 : i32
      %720 = arith.extui %719 : i1 to i32
      %721 = coredsl.extract_match_any %703[0, 4) cases {3 => ["SLTU"]} : i4
      %722 = coredsl.extract_match_any %634[0, 17) cases {563 => ["XOR"]} : i17
      %723 = arith.xori %X_read_53, %X_read_54 : i32
      %724 = coredsl.extract_match_any %703[0, 4) cases {4 => ["XOR"]} : i4
      %725 = coredsl.extract_match_any %634[0, 17) cases {691 => ["SRL"]} : i17
      %726 = arith.shrui %X_read_53, %711 : i32
      %727 = coredsl.extract_match_any %703[0, 4) cases {5 => ["SRL"]} : i4
      %728 = coredsl.extract_match_any %634[0, 17) cases {819 => ["OR"]} : i17
      %729 = arith.ori %X_read_53, %X_read_54 : i32
      %730 = coredsl.extract_match_any %703[0, 4) cases {6 => ["OR"]} : i4
      %731 = coredsl.extract_match_any %634[0, 17) cases {947 => ["AND"]} : i17
      %732 = arith.andi %X_read_53, %X_read_54 : i32
      %733 = coredsl.extract_match_any %703[0, 4) cases {7 => ["AND"]} : i4
      %734 = coredsl.extract_match_any %634[0, 17) cases {32819 => ["SUB"]} : i17
      %735 = arith.subi %X_read_53, %X_read_54 : i32
      %736 = coredsl.extract_match_any %703[0, 4) cases {8 => ["SUB"]} : i4
      %737 = coredsl.extract_match_any %634[0, 17) cases {33459 => ["SRA"]} : i17
      %738 = arith.shrsi %X_read_53, %711 : i32
      %739 = coredsl.extract_match_any %703[0, 4) cases {13 => ["SRA"]} : i4
      %740 = coredsl.extract_match_any %585[0, 7) cases {55 => ["LUI"]} : i7
      %741 = coredsl.extract_match_any %583[0, 5) cases {13 => ["LUI"]} : i5
      %742 = coredsl.extract_match_any %586[0, 10) cases {99 => ["BEQ"]} : i10
      %743 = comb.extract %582 from 31 :  (i32) -> i1
      %744 = comb.extract %582 from 7 :  (i32) -> i1
      %745 = comb.extract %582 from 25 :  (i32) -> i6
      %746 = comb.extract %582 from 8 :  (i32) -> i4
      %747 = comb.concat %743, %744, %745, %746, %pc_written_42 : i1, i1, i6, i4, i1
      %748 = arith.cmpi eq, %X_read_53, %X_read_54 : i32
      %749 = arith.extui %747 : i13 to i32
      %750 = comb.extract %749 from 0 :  (i32) -> i2
      %751 = arith.extui %750 : i2 to i32
      %752 = arith.cmpi ne, %751, %624 : i32
      %753 = arith.extui %pc_written_42 : i1 to i32
      %754 = coredsl.extract_match_any %584[0, 3) cases {0 => ["BEQ"]} : i3
      %755 = coredsl.extract_match_any %583[0, 5) cases {24 => ["BEQ", "BGE", "BGEU", "BLT", "BLTU", "BNE"]} : i5
      %756 = arith.constant -1 : i2
      %757 = arith.extui %756 : i2 to i3
      %758 = arith.index_cast %pc_written_42 : i1 to index
      %759 = arith.trunci %753 : i32 to i8
      %760 = coredsl.extract_match_any %586[0, 10) cases {227 => ["BNE"]} : i10
      %761 = arith.cmpi ne, %X_read_53, %X_read_54 : i32
      %762 = coredsl.extract_match_any %584[0, 3) cases {1 => ["BNE"]} : i3
      %763 = coredsl.extract_match_any %586[0, 10) cases {611 => ["BLT"]} : i10
      %764 = coredsl.extract_match_any %584[0, 3) cases {4 => ["BLT"]} : i3
      %765 = coredsl.extract_match_any %586[0, 10) cases {739 => ["BGE"]} : i10
      %766 = arith.cmpi sge, %X_read_53, %X_read_54 : i32
      %767 = coredsl.extract_match_any %584[0, 3) cases {5 => ["BGE"]} : i3
      %768 = coredsl.extract_match_any %586[0, 10) cases {867 => ["BLTU"]} : i10
      %769 = coredsl.extract_match_any %584[0, 3) cases {6 => ["BLTU"]} : i3
      %770 = coredsl.extract_match_any %586[0, 10) cases {995 => ["BGEU"]} : i10
      %771 = arith.cmpi uge, %X_read_53, %X_read_54 : i32
      %772 = coredsl.extract_match_any %584[0, 3) cases {7 => ["BGEU"]} : i3
      %773 = coredsl.extract_match_any %586[0, 10) cases {103 => ["JALR"]} : i10
      %774 = arith.constant -2 : i4
      %775 = arith.extui %774 : i4 to i32
      %776 = arith.andi %594, %775 : i32
      %777 = comb.extract %776 from 0 :  (i32) -> i2
      %778 = arith.extui %777 : i2 to i32
      %779 = arith.cmpi ne, %778, %624 : i32
      %780 = coredsl.extract_match_any %583[0, 5) cases {25 => ["JALR"]} : i5
      %781 = arith.constant -4 : i3
      %782 = arith.extui %781 : i3 to i32
      %783 = arith.addi %PC_read_20, %782 : i32
      %784 = comb.xor %779, %pc_written_43 : i1
      %785 = comb.and %780, %773, %784, %597 : i1
      %786 = coredsl.extract_match_any %585[0, 7) cases {111 => ["JAL"]} : i7
      %787 = comb.extract %582 from 12 :  (i32) -> i8
      %788 = comb.extract %582 from 20 :  (i32) -> i1
      %789 = comb.extract %582 from 21 :  (i32) -> i10
      %790 = comb.concat %743, %787, %788, %789, %pc_written_42 : i1, i8, i1, i10, i1
      %791 = arith.extui %790 : i21 to i32
      %792 = comb.extract %791 from 0 :  (i32) -> i2
      %793 = arith.extui %792 : i2 to i32
      %794 = arith.cmpi ne, %793, %624 : i32
      %795 = coredsl.extract_match_any %583[0, 5) cases {27 => ["JAL"]} : i5
      %796 = comb.xor %794, %pc_written_43 : i1
      %797 = comb.and %795, %786, %796, %597 : i1
      %798 = comb.extract %582 from 28 :  (i32) -> i2
      %799 = comb.extract %582 from 20 :  (i32) -> i3
      %800 = comb.concat %798, %799 : i2, i3
      %801 = comb.extract %582 from 0 :  (i32) -> i32
      %802 = coredsl.extract_match_any %801[0, 32) cases {115 => ["ECALL"]} : i32
      %803 = arith.constant -5 : i4
      %804 = arith.extui %803 : i4 to i32
      %805 = coredsl.extract_match_any %800[0, 5) cases {0 => ["ECALL"]} : i5
      %806 = comb.and %805, %802 : i1
      %807 = coredsl.extract_match_any %583[0, 5) cases {28 => ["EBREAK", "ECALL", "MRET", "WFI"]} : i5
      %808 = comb.and %807, %805, %802 : i1
      %PC_107 = comb.xor %pc_written_43, %pc_written_43 : i1
      %809 = coredsl.extract_match_any %801[0, 32) cases {1048691 => ["EBREAK"]} : i32
      %810 = arith.constant 3 : i32
      %811 = coredsl.extract_match_any %800[0, 5) cases {1 => ["EBREAK"]} : i5
      %812 = comb.and %811, %809 : i1
      %813 = comb.and %807, %811, %809 : i1
      %814 = coredsl.extract_match_any %801[0, 32) cases {273678451 => ["WFI"]} : i32
      %815 = arith.trunci %709 : i32 to i8
      %816 = coredsl.extract_match_any %800[0, 5) cases {13 => ["WFI"]} : i5
      %817 = comb.and %816, %814 : i1
      %818 = coredsl.extract_match_any %801[0, 32) cases {807403635 => ["MRET"]} : i32
      %819 = arith.extui %756 : i2 to i32
      %DPC_read_1 = coredsl.state.read %DPC_94 : i32 -> i32
      %820 = coredsl.extract_match_any %800[0, 5) cases {26 => ["MRET"]} : i5
      %821 = comb.and %820, %818 : i1
      %822 = comb.and %807, %820, %818 : i1
      %823 = arith.trunci %819 : i32 to i3
      %824 = comb.or %680, %690, %702 : i1
      %825, %826, %827, %828, %829, %830, %831, %832 = hw.instance "coredsl_decode_0_inst" @coredsl_decode_0(in0: %582: i32) -> (we0: i1, we1: i1, we2: i1, sel3: i5, sel5: i2, sel6: i1, sel8: i1, we13: i1)
      %abv_MEM_88 = coredsl.state.update %abv_MEM_87[%676], %678, %825 : vector<4294967296xi8>, index, i8, i1 -> vector<4294967296xi8>
      %abv_MEM_89 = coredsl.state.update %abv_MEM_87[%676 x 2], %688, %826 : vector<4294967296xi8>, index, vector<2xi8>, i1 -> vector<4294967296xi8>
      %abv_MEM_90 = coredsl.state.update %abv_MEM_87[%676 x 4], %700, %827 : vector<4294967296xi8>, index, vector<4xi8>, i1 -> vector<4294967296xi8>
      %PC_108 = comb.and %752, %755, %754, %742, %748 : i1
      %PC_109 = comb.and %752, %755, %762, %760, %761 : i1
      %PC_110 = comb.and %752, %755, %764, %763, %715 : i1
      %PC_111 = comb.and %752, %755, %767, %765, %766 : i1
      %PC_112 = comb.and %752, %755, %769, %768, %719 : i1
      %PC_113 = comb.and %752, %755, %772, %770, %771 : i1
      %PC_114 = comb.and %779, %780, %773 : i1
      %PC_115 = comb.and %794, %795, %786 : i1
      %833 = comb.or %806, %812, %817, %821 : i1
      %834 = comb.or %805, %811, %816, %820 : i1
      %835 = comb.or %811, %816, %820 : i1
      %836 = comb.xor %835, %pc_written_43 : i1
      %837 = comb.and %807, %816, %814 : i1
      %838 = comb.and %600, %587 : i1
      %839 = comb.and %607, %602 : i1
      %840 = comb.and %614, %608 : i1
      %841 = comb.and %617, %615 : i1
      %842 = comb.and %620, %618 : i1
      %843 = comb.or %838, %839, %840, %841, %842 : i1
      %844 = comb.and %601, %600, %587, %597 : i1
      %845 = comb.and %601, %607, %602, %597 : i1
      %846 = comb.and %601, %614, %608, %597 : i1
      %847 = comb.and %601, %617, %615, %597 : i1
      %848 = comb.and %601, %620, %618, %597 : i1
      %849 = comb.and %654, %652 : i1
      %850 = comb.and %658, %656 : i1
      %851 = comb.or %849, %850 : i1
      %852 = comb.and %632, %655, %654, %652, %597 : i1
      %853 = comb.and %632, %655, %658, %656, %597 : i1
      %854 = comb.and %631, %630 : i1
      %855 = comb.and %639, %635 : i1
      %856 = comb.and %643, %640 : i1
      %857 = comb.and %647, %644 : i1
      %858 = comb.and %650, %648 : i1
      %859 = comb.and %661, %659 : i1
      %860 = comb.and %664, %662 : i1
      %861 = comb.and %632, %631, %630, %597 : i1
      %862 = comb.and %632, %639, %635, %597 : i1
      %863 = comb.and %632, %643, %640, %597 : i1
      %864 = comb.and %632, %647, %644, %597 : i1
      %865 = comb.and %632, %650, %648, %597 : i1
      %866 = comb.and %632, %661, %659, %597 : i1
      %867 = comb.and %632, %664, %662, %597 : i1
      %868 = comb.and %706, %704 : i1
      %869 = comb.and %713, %708 : i1
      %870 = comb.and %717, %714 : i1
      %871 = comb.and %721, %718 : i1
      %872 = comb.and %724, %722 : i1
      %873 = comb.and %727, %725 : i1
      %874 = comb.and %730, %728 : i1
      %875 = comb.and %733, %731 : i1
      %876 = comb.and %736, %734 : i1
      %877 = comb.and %739, %737 : i1
      %878 = comb.or %868, %869, %870, %871, %872, %873, %874, %875, %876, %877 : i1
      %879 = comb.and %707, %706, %704, %597 : i1
      %880 = comb.and %707, %713, %708, %597 : i1
      %881 = comb.and %707, %717, %714, %597 : i1
      %882 = comb.and %707, %721, %718, %597 : i1
      %883 = comb.and %707, %724, %722, %597 : i1
      %884 = comb.and %707, %727, %725, %597 : i1
      %885 = comb.and %707, %730, %728, %597 : i1
      %886 = comb.and %707, %733, %731, %597 : i1
      %887 = comb.and %707, %736, %734, %597 : i1
      %888 = comb.and %707, %739, %737, %597 : i1
      %889 = comb.and %655, %851 : i1
      %890 = comb.or %889, %854, %855, %856, %857, %858, %859, %860 : i1
      %891 = comb.and %754, %742 : i1
      %892 = comb.and %762, %760 : i1
      %893 = comb.and %764, %763 : i1
      %894 = comb.and %767, %765 : i1
      %895 = comb.and %769, %768 : i1
      %896 = comb.and %772, %770 : i1
      %897 = comb.or %891, %892, %893, %894, %895, %896 : i1
      %898 = comb.or %754, %762, %764, %767, %769, %772 : i1
      %899 = comb.or %762, %764, %767, %769, %772 : i1
      %900 = comb.xor %899, %pc_written_43 : i1
      %901 = comb.and %900, %752, %755, %754, %742, %748 : i1
      %902 = comb.and %762, %752, %755, %760, %761 : i1
      %903 = comb.and %764, %752, %755, %763, %715 : i1
      %904 = comb.and %767, %752, %755, %765, %766 : i1
      %905 = comb.and %769, %752, %755, %768, %719 : i1
      %906 = comb.and %772, %752, %755, %770, %771 : i1
      %907 = comb.or %901, %902, %903, %904, %905, %906 : i1
      %908 = comb.and %755, %754, %742, %748, %752 : i1
      %909 = comb.and %755, %762, %760, %761, %752 : i1
      %910 = comb.and %755, %764, %763, %715, %752 : i1
      %911 = comb.and %755, %767, %765, %766, %752 : i1
      %912 = comb.and %755, %769, %768, %719, %752 : i1
      %913 = comb.and %755, %772, %770, %771, %752 : i1
      %914 = comb.and %632, %890 : i1
      %915 = comb.and %755, %897 : i1
      %916 = comb.and %601, %843 : i1
      %917 = comb.and %707, %878 : i1
      %918 = comb.and %780, %773 : i1
      %919 = comb.and %795, %786 : i1
      %920 = comb.or %601, %707, %780, %795 : i1
      %921 = comb.xor %920, %pc_written_43 : i1
      %922 = comb.and %780, %773, %779 : i1
      %923 = comb.and %795, %786, %794 : i1
      %924 = comb.and %670, %665 : i1
      %925 = comb.and %681, %824 : i1
      %926 = comb.and %741, %740 : i1
      %927 = comb.and %807, %833 : i1
      %928 = comb.and %670, %665, %597 : i1
      %929 = comb.and %741, %740, %597 : i1
      %930 = coredsl.selectn %828 [%653, %657, %594, %638, %642, %646, %649, %660, %663, %606, %613, %616, %619, %599, %712, %716, %720, %723, %726, %729, %732, %735, %738, %705, %783, %669, %668] : i5, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32 -> i32
      %931 = comb.or %852, %853, %861, %862, %863, %864, %865, %866, %867, %844, %845, %846, %847, %848, %879, %880, %881, %882, %883, %884, %885, %886, %887, %888, %785, %797, %928, %929 : i1
      %932 = coredsl.state.update %abv_X_112[%598], %930, %931 : vector<32xi32>, index, i32, i1 -> vector<32xi32>
      %933 = comb.or %670, %681, %741, %807 : i1
      %934 = comb.xor %933, %pc_written_43 : i1
      %935 = coredsl.selectn %829 [%abv_MEM_87, %abv_MEM_88, %abv_MEM_89, %abv_MEM_90] : i2, vector<4294967296xi8>, vector<4294967296xi8>, vector<4294967296xi8>, vector<4294967296xi8> -> vector<4294967296xi8>
      %936 = coredsl.selectn %830 [%759, %815] : i1, i8, i8 -> i8
      %937 = comb.or %908, %909, %910, %911, %912, %913, %922, %923, %808, %813, %837 : i1
      %938 = coredsl.state.update %abv_RES_95[%758], %936, %937 : vector<8xi8>, index, i8, i1 -> vector<8xi8>
      %939 = coredsl.selectn %831 [%757, %823] : i1, i3, i3 -> i3
      %940 = comb.or %908, %909, %910, %911, %912, %913, %922, %923, %808, %813, %822 : i1
      %941 = coredsl.state.update %PRIV_95, %939, %940 : i3, i3, i1 -> i3
      %942 = comb.or %908, %909, %910, %911, %912, %913, %922, %923, %808, %813 : i1
      %943 = coredsl.state.update %DPC_94, %PC_read_20, %942 : i32, i32, i1 -> i32
      %944 = comb.or %914, %915, %916, %917, %918, %919, %924, %925, %926, %927, %629 : i1
      %945 = comb.xor %628, %pc_written_43 : i1
      %946 = comb.and %945, %934, %921, %755, %898 : i1
      %947 = comb.and %945, %934, %780 : i1
      %948 = comb.and %945, %934, %795 : i1
      %949 = comb.and %945, %807, %834 : i1
      %950 = comb.and %945, %934, %921, %755, %898, %907 : i1
      %951 = comb.and %945, %934, %921, %755, %898, %900, %PC_107 : i1
      %952 = comb.and %945, %934, %921, %755, %898, %762, %PC_107 : i1
      %953 = comb.and %945, %934, %921, %755, %898, %764, %PC_107 : i1
      %954 = comb.and %945, %934, %921, %755, %898, %767, %PC_107 : i1
      %955 = comb.and %945, %934, %921, %755, %898, %769, %PC_107 : i1
      %956 = comb.and %945, %934, %921, %755, %898, %772, %PC_107 : i1
      %957 = comb.and %945, %934, %780, %779, %773 : i1
      %958 = comb.and %945, %934, %780, %PC_107 : i1
      %959 = comb.and %945, %934, %795, %794, %786 : i1
      %960 = comb.and %945, %934, %795, %PC_107 : i1
      %961 = comb.and %945, %807, %834, %836, %805, %802 : i1
      %962 = comb.and %945, %807, %834, %836, %PC_107 : i1
      %963 = comb.and %945, %807, %834, %811, %809 : i1
      %964 = comb.and %945, %807, %834, %811, %PC_107 : i1
      %965 = comb.and %945, %807, %834, %820, %818 : i1
      %966 = comb.and %945, %807, %834, %820, %PC_107 : i1
      %967 = comb.or %950, %957, %959 : i1
      %968 = comb.or %946, %947, %948, %949 : i1
      %969 = coredsl.encoder %967, %951, %952, %953, %954, %955, %956, %968, %958, %960, %961, %962, %963, %964, %965, %966 : i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1 -> i5
      %PC_116 = coredsl.selectn %969 [%PC_105, %624, %PC_105, %PC_105, %PC_105, %PC_105, %PC_105, %PC_105, %PC_103, %PC_105, %PC_105, %804, %PC_105, %810, %PC_105, %DPC_read_1, %PC_105] : i5, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32, i32 -> i32
      %970 = comb.or %PC_106, %PC_108, %PC_107, %PC_109, %PC_110, %PC_111, %PC_112, %PC_113, %PC_114, %PC_115, %808, %813, %822 : i1
      %971 = coredsl.state.update %PC_103, %PC_116, %970 : i32, i32, i1 -> i32
      %972 = coredsl.state.update %abv_FENCE_85[%625], %627, %832 : vector<8xi32>, index, i32, i1 -> vector<8xi32>
      %973 = comb.xor %944, %pc_written_43 : i1
      %974 = comb.or %581, %973 : i1
      %975 = arith.addi %580, %557 : index
      scf.yield %975, %974, %932, %971, %935, %972, %938, %941, %943 : index, i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32
    }
    func.return %559, %560, %561, %562, %563, %564, %565, %566 : i1, vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32
  }
  hw.module private @coredsl_decode_0(in %548 in0: i32, out we0: i1, out we1: i1, out we2: i1, out sel3: i5, out sel5: i2, out sel6: i1, out sel8: i1, out we13: i1) {
    %549 = comb.extract %548 from 2 :  (i32) -> i5
    %550 = coredsl.extract_match_any %549[0, 5) cases {8 => ["SB", "SH", "SW"]} : i5
    %551 = comb.extract %548 from 12 :  (i32) -> i2
    %552 = coredsl.extract_match_any %551[0, 2) cases {0 => ["SB"]} : i2
    %553 = comb.extract %548 from 12 :  (i32) -> i3
    %554 = comb.extract %548 from 0 :  (i32) -> i7
    %555 = comb.concat %553, %554 : i3, i7
    %556 = coredsl.extract_match_any %555[0, 10) cases {35 => ["SB"]} : i10
    %557 = comb.and %550, %552, %556 : i1
    %558 = coredsl.extract_match_any %551[0, 2) cases {1 => ["SH"]} : i2
    %559 = coredsl.extract_match_any %555[0, 10) cases {163 => ["SH"]} : i10
    %560 = comb.and %550, %558, %559 : i1
    %561 = coredsl.extract_match_any %551[0, 2) cases {2 => ["SW"]} : i2
    %562 = coredsl.extract_match_any %555[0, 10) cases {291 => ["SW"]} : i10
    %563 = comb.and %550, %561, %562 : i1
    %564 = coredsl.extract_match_any %549[0, 5) cases {5 => ["AUIPC"]} : i5
    %565 = coredsl.extract_match_any %549[0, 5) cases {13 => ["LUI"]} : i5
    %566 = comb.or %564, %565 : i1
    %567 = arith.constant true
    %568 = comb.xor %566, %567 : i1
    %569 = coredsl.extract_match_any %549[0, 5) cases {0 => ["LB", "LBU", "LH", "LHU", "LW"]} : i5
    %570 = coredsl.extract_match_any %549[0, 5) cases {12 => ["ADD", "AND", "OR", "SLL", "SLT", "SLTU", "SRA", "SRL", "SUB", "XOR"]} : i5
    %571 = coredsl.extract_match_any %549[0, 5) cases {25 => ["JALR"]} : i5
    %572 = coredsl.extract_match_any %549[0, 5) cases {27 => ["JAL"]} : i5
    %573 = comb.or %569, %570, %571, %572 : i1
    %574 = comb.xor %573, %567 : i1
    %575 = coredsl.extract_match_any %549[0, 5) cases {4 => ["ADDI", "ANDI", "ORI", "SLLI", "SLTI", "SLTIU", "SRAI", "SRLI", "XORI"]} : i5
    %576 = coredsl.extract_match_any %553[0, 3) cases {0 => ["ADDI"]} : i3
    %577 = comb.and %568, %574, %575, %576 : i1
    %578 = coredsl.extract_match_any %553[0, 3) cases {1 => ["SLLI"]} : i3
    %579 = comb.and %568, %574, %575, %578 : i1
    %580 = coredsl.extract_match_any %553[0, 3) cases {2 => ["SLTI"]} : i3
    %581 = comb.and %568, %574, %575, %580 : i1
    %582 = coredsl.extract_match_any %553[0, 3) cases {3 => ["SLTIU"]} : i3
    %583 = comb.and %568, %574, %575, %582 : i1
    %584 = coredsl.extract_match_any %553[0, 3) cases {4 => ["XORI"]} : i3
    %585 = comb.and %568, %574, %575, %584 : i1
    %586 = coredsl.extract_match_any %553[0, 3) cases {6 => ["ORI"]} : i3
    %587 = comb.and %568, %574, %575, %586 : i1
    %588 = coredsl.extract_match_any %553[0, 3) cases {7 => ["ANDI"]} : i3
    %589 = comb.and %568, %574, %575, %588 : i1
    %590 = coredsl.extract_match_any %553[0, 3) cases {0 => ["LB"]} : i3
    %591 = coredsl.extract_match_any %553[0, 3) cases {1 => ["LH"]} : i3
    %592 = coredsl.extract_match_any %553[0, 3) cases {2 => ["LW"]} : i3
    %593 = coredsl.extract_match_any %553[0, 3) cases {4 => ["LBU"]} : i3
    %594 = coredsl.extract_match_any %553[0, 3) cases {5 => ["LHU"]} : i3
    %595 = comb.or %590, %591, %592, %593, %594 : i1
    %596 = comb.and %568, %569, %595 : i1
    %597 = comb.extract %548 from 30 :  (i32) -> i1
    %598 = comb.concat %597, %553 : i1, i3
    %599 = coredsl.extract_match_any %598[0, 4) cases {0 => ["ADD"]} : i4
    %600 = coredsl.extract_match_any %598[0, 4) cases {1 => ["SLL"]} : i4
    %601 = coredsl.extract_match_any %598[0, 4) cases {2 => ["SLT"]} : i4
    %602 = coredsl.extract_match_any %598[0, 4) cases {3 => ["SLTU"]} : i4
    %603 = coredsl.extract_match_any %598[0, 4) cases {4 => ["XOR"]} : i4
    %604 = coredsl.extract_match_any %598[0, 4) cases {5 => ["SRL"]} : i4
    %605 = coredsl.extract_match_any %598[0, 4) cases {6 => ["OR"]} : i4
    %606 = coredsl.extract_match_any %598[0, 4) cases {7 => ["AND"]} : i4
    %607 = coredsl.extract_match_any %598[0, 4) cases {8 => ["SUB"]} : i4
    %608 = coredsl.extract_match_any %598[0, 4) cases {13 => ["SRA"]} : i4
    %609 = comb.or %599, %600, %601, %602, %603, %604, %605, %606, %607, %608 : i1
    %610 = comb.and %568, %570, %609 : i1
    %611 = comb.and %568, %571 : i1
    %612 = comb.and %568, %572 : i1
    %613 = comb.or %611, %612 : i1
    %614 = comb.or %577, %579, %581, %583, %585, %587, %589, %596, %610, %611, %612, %564, %565 : i1
    %615 = comb.xor %614, %567 : i1
    %616 = coredsl.extract_match_any %597[0, 1) cases {1 => ["SRAI"]} : i1
    %617 = comb.and %615, %616 : i1
    %618 = comb.and %568, %569, %595, %591 : i1
    %619 = comb.and %568, %569, %595, %592 : i1
    %620 = comb.and %568, %569, %595, %593 : i1
    %621 = comb.and %568, %569, %595, %594 : i1
    %622 = comb.and %568, %570, %609, %600 : i1
    %623 = comb.and %568, %570, %609, %601 : i1
    %624 = comb.and %568, %570, %609, %602 : i1
    %625 = comb.and %568, %570, %609, %603 : i1
    %626 = comb.and %568, %570, %609, %604 : i1
    %627 = comb.and %568, %570, %609, %605 : i1
    %628 = comb.and %568, %570, %609, %606 : i1
    %629 = comb.and %568, %570, %609, %607 : i1
    %630 = comb.and %568, %570, %609, %608 : i1
    %631 = coredsl.encoder %617, %577, %579, %581, %583, %585, %587, %589, %618, %619, %620, %621, %596, %622, %623, %624, %625, %626, %627, %628, %629, %630, %610, %613, %564, %565 : i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1, i1 -> i5
    %632 = comb.and %550, %552 : i1
    %633 = comb.and %550, %558 : i1
    %634 = comb.and %550, %561 : i1
    %635 = coredsl.encoder %632, %633, %634 : i1, i1, i1 -> i2
    %636 = coredsl.extract_match_any %549[0, 5) cases {28 => ["EBREAK", "ECALL", "MRET", "WFI"]} : i5
    %637 = comb.extract %548 from 28 :  (i32) -> i2
    %638 = comb.extract %548 from 20 :  (i32) -> i3
    %639 = comb.concat %637, %638 : i2, i3
    %640 = coredsl.extract_match_any %639[0, 5) cases {0 => ["ECALL"]} : i5
    %641 = coredsl.extract_match_any %639[0, 5) cases {1 => ["EBREAK"]} : i5
    %642 = coredsl.extract_match_any %639[0, 5) cases {13 => ["WFI"]} : i5
    %643 = comb.or %640, %641, %642 : i1
    %644 = comb.and %636, %643, %642 : i1
    %645 = coredsl.encoder %644 : i1 -> i1
    %646 = coredsl.extract_match_any %639[0, 5) cases {26 => ["MRET"]} : i5
    %647 = comb.or %640, %641, %646 : i1
    %648 = comb.and %636, %647, %646 : i1
    %649 = coredsl.encoder %648 : i1 -> i1
    %650 = coredsl.extract_match_any %549[0, 5) cases {3 => ["FENCE"]} : i5
    %651 = coredsl.extract_match_any %555[0, 10) cases {15 => ["FENCE"]} : i10
    %652 = comb.and %650, %651 : i1
    hw.output %557, %560, %563, %631, %635, %645, %649, %652 : i1, i1, i1, i5, i2, i1, i1, i1
  }
}
