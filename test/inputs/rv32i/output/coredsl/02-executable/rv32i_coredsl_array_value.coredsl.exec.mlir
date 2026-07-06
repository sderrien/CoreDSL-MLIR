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
          %3 = arith.constant 32 : i32
          %4 = arith.constant false
          %5 = arith.constant 0 : i5
          %6 = arith.cmpi ne, %1, %5 : i5
          %abv_X_1, %PC_1, %abv_MEM_1, %abv_FENCE_1, %abv_RES_1, %PRIV_1, %DPC_1, %pc_written = scf.if %6 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %7 = arith.constant 32 : i32
            %8 = arith.index_cast %1 : i5 to index
            %abv_X_2 = coredsl.state.update %abv_X[%8], %0 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_2, %PC, %abv_MEM, %abv_FENCE, %abv_RES, %PRIV, %DPC, %2 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_1, %PC_1, %abv_MEM_1, %abv_FENCE_1, %abv_RES_1, %PRIV_1, %DPC_1, %pc_written : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"AUIPC", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<31>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 23 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#08x}"> {
        ^bb2(%9: i32, %10: i5, %abv_X_3: vector<32xi32>, %PC_2: i32, %abv_MEM_2: vector<4294967296xi8>, %abv_FENCE_2: vector<8xi32>, %abv_RES_2: vector<8xi8>, %PRIV_2: i3, %DPC_2: i32):
          %11 = arith.constant false
          %12 = arith.constant 32 : i32
          %13 = arith.constant false
          %14 = arith.constant 0 : i5
          %15 = arith.cmpi ne, %10, %14 : i5
          %abv_X_4, %PC_3, %abv_MEM_3, %abv_FENCE_3, %abv_RES_3, %PRIV_3, %DPC_3, %pc_written_1 = scf.if %15 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %16 = arith.constant 32 : i32
            %17 = arith.index_cast %10 : i5 to index
            %PC_read = coredsl.state.read %PC_2 : i32 -> i32
            %18 = arith.addi %PC_read, %9 : i32
            %abv_X_5 = coredsl.state.update %abv_X_3[%17], %18 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_5, %PC_2, %abv_MEM_2, %abv_FENCE_2, %abv_RES_2, %PRIV_2, %DPC_2, %11 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_4, %PC_3, %abv_MEM_3, %abv_FENCE_3, %abv_RES_3, %PRIV_3, %DPC_3, %pc_written_1 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"JAL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<20>, #builtin.int<20>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"field", none, "imm", #builtin.int<19>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -17 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#0x}"> {
        ^bb3(%19: i21, %20: i5, %abv_X_6: vector<32xi32>, %PC_4: i32, %abv_MEM_4: vector<4294967296xi8>, %abv_FENCE_4: vector<8xi32>, %abv_RES_4: vector<8xi8>, %PRIV_4: i3, %DPC_4: i32):
          %21 = arith.constant false
          %22 = arith.constant 4 : i32
          %23 = arith.extui %19 : i21 to i32
          %24 = comb.extract %23 from 0 :  (i32) -> i2
          %25 = arith.extui %24 : i2 to i32
          %26 = arith.constant 0 : i32
          %27 = arith.cmpi ne, %25, %26 : i32
          %abv_X_7, %PC_5, %abv_MEM_5, %abv_FENCE_5, %abv_RES_5, %PRIV_5, %DPC_5, %pc_written_2 = scf.if %27 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %28 = arith.constant false
            %29 = arith.extui %28 : i1 to i32
            %30 = arith.constant 0 : i32
            %PC_read_1 = coredsl.state.read %PC_4 : i32 -> i32
            %DPC_6 = coredsl.state.update %DPC_4, %PC_read_1 : i32, i32 -> i32
            %31 = arith.constant -1 : i2
            %32 = arith.extui %31 : i2 to i3
            %PRIV_6 = coredsl.state.update %PRIV_4, %32 : i3, i3 -> i3
            %PC_6 = coredsl.state.update %PC_4, %30 : i32, i32 -> i32
            %33 = arith.constant true
            %34 = arith.constant false
            %35 = arith.index_cast %34 : i1 to index
            %36 = arith.trunci %29 : i32 to i8
            %abv_RES_6 = coredsl.state.update %abv_RES_4[%35], %36 : vector<8xi8>, index, i8 -> vector<8xi8>
            scf.yield %abv_X_6, %PC_6, %abv_MEM_4, %abv_FENCE_4, %abv_RES_6, %PRIV_6, %DPC_6, %33 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          } else {
            %37 = arith.constant 32 : i32
            %38 = arith.constant false
            %39 = arith.constant 0 : i5
            %40 = arith.cmpi ne, %20, %39 : i5
            %abv_X_8, %PC_7, %abv_MEM_6, %abv_FENCE_6, %abv_RES_7, %PRIV_7, %DPC_7, %pc_written_3 = scf.if %40 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %41 = arith.constant 32 : i32
              %42 = arith.index_cast %20 : i5 to index
              %PC_read_2 = coredsl.state.read %PC_4 : i32 -> i32
              %43 = arith.constant -4 : i3
              %44 = arith.extui %43 : i3 to i32
              %45 = arith.addi %PC_read_2, %44 : i32
              %abv_X_9 = coredsl.state.update %abv_X_6[%42], %45 : vector<32xi32>, index, i32 -> vector<32xi32>
              scf.yield %abv_X_9, %PC_4, %abv_MEM_4, %abv_FENCE_4, %abv_RES_4, %PRIV_4, %DPC_4, %21 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            %PC_read_3 = coredsl.state.read %PC_7 : i32 -> i32
            %46 = arith.extsi %19 : i21 to i32
            %47 = arith.addi %PC_read_3, %46 : i32
            %PC_8 = coredsl.state.update %PC_7, %47 : i32, i32 -> i32
            %48 = arith.constant true
            scf.yield %abv_X_8, %PC_8, %abv_MEM_6, %abv_FENCE_6, %abv_RES_7, %PRIV_7, %DPC_7, %48 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_7, %PC_5, %abv_MEM_5, %abv_FENCE_5, %abv_RES_5, %PRIV_5, %DPC_5, %pc_written_2 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"JALR", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -25 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm:#0x}"> {
        ^bb4(%49: i12, %50: i5, %51: i5, %abv_X_10: vector<32xi32>, %PC_9: i32, %abv_MEM_7: vector<4294967296xi8>, %abv_FENCE_7: vector<8xi32>, %abv_RES_8: vector<8xi8>, %PRIV_8: i3, %DPC_8: i32):
          %52 = arith.constant false
          %53 = arith.constant 32 : i32
          %54 = arith.index_cast %50 : i5 to index
          %X_read = coredsl.state.read %abv_X_10[%54] : vector<32xi32>, index -> i32
          %55 = arith.extsi %49 : i12 to i32
          %56 = arith.addi %X_read, %55 : i32
          %57 = arith.constant 1 : i4
          %58 = arith.constant -1 : i4
          %59 = arith.xori %57, %58 : i4
          %60 = arith.extui %59 : i4 to i32
          %61 = arith.andi %56, %60 : i32
          %62 = arith.constant 4 : i32
          %63 = comb.extract %61 from 0 :  (i32) -> i2
          %64 = arith.extui %63 : i2 to i32
          %65 = arith.constant 0 : i32
          %66 = arith.cmpi ne, %64, %65 : i32
          %abv_X_11, %PC_10, %abv_MEM_8, %abv_FENCE_8, %abv_RES_9, %PRIV_9, %DPC_9, %pc_written_4 = scf.if %66 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %67 = arith.constant false
            %68 = arith.extui %67 : i1 to i32
            %69 = arith.constant 0 : i32
            %PC_read_4 = coredsl.state.read %PC_9 : i32 -> i32
            %DPC_10 = coredsl.state.update %DPC_8, %PC_read_4 : i32, i32 -> i32
            %70 = arith.constant -1 : i2
            %71 = arith.extui %70 : i2 to i3
            %PRIV_10 = coredsl.state.update %PRIV_8, %71 : i3, i3 -> i3
            %PC_11 = coredsl.state.update %PC_9, %69 : i32, i32 -> i32
            %72 = arith.constant true
            %73 = arith.constant false
            %74 = arith.index_cast %73 : i1 to index
            %75 = arith.trunci %68 : i32 to i8
            %abv_RES_10 = coredsl.state.update %abv_RES_8[%74], %75 : vector<8xi8>, index, i8 -> vector<8xi8>
            scf.yield %abv_X_10, %PC_11, %abv_MEM_7, %abv_FENCE_7, %abv_RES_10, %PRIV_10, %DPC_10, %72 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          } else {
            %76 = arith.constant 32 : i32
            %77 = arith.constant false
            %78 = arith.constant 0 : i5
            %79 = arith.cmpi ne, %51, %78 : i5
            %abv_X_12, %PC_12, %abv_MEM_9, %abv_FENCE_9, %abv_RES_11, %PRIV_11, %DPC_11, %pc_written_5 = scf.if %79 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %80 = arith.constant 32 : i32
              %81 = arith.index_cast %51 : i5 to index
              %PC_read_5 = coredsl.state.read %PC_9 : i32 -> i32
              %82 = arith.constant -4 : i3
              %83 = arith.extui %82 : i3 to i32
              %84 = arith.addi %PC_read_5, %83 : i32
              %abv_X_13 = coredsl.state.update %abv_X_10[%81], %84 : vector<32xi32>, index, i32 -> vector<32xi32>
              scf.yield %abv_X_13, %PC_9, %abv_MEM_7, %abv_FENCE_7, %abv_RES_8, %PRIV_8, %DPC_8, %52 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            %85 = arith.constant 1 : i4
            %86 = arith.constant -1 : i4
            %87 = arith.xori %85, %86 : i4
            %88 = arith.extui %87 : i4 to i32
            %89 = arith.andi %61, %88 : i32
            %PC_13 = coredsl.state.update %PC_12, %89 : i32, i32 -> i32
            %90 = arith.constant true
            scf.yield %abv_X_12, %PC_13, %abv_MEM_9, %abv_FENCE_9, %abv_RES_11, %PRIV_11, %DPC_11, %90 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_11, %PC_10, %abv_MEM_8, %abv_FENCE_8, %abv_RES_9, %PRIV_9, %DPC_9, %pc_written_4 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BEQ", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb5(%91: i13, %92: i5, %93: i5, %abv_X_14: vector<32xi32>, %PC_14: i32, %abv_MEM_10: vector<4294967296xi8>, %abv_FENCE_10: vector<8xi32>, %abv_RES_12: vector<8xi8>, %PRIV_12: i3, %DPC_12: i32):
          %94 = arith.constant false
          %95 = arith.constant 32 : i32
          %96 = arith.index_cast %93 : i5 to index
          %X_read_1 = coredsl.state.read %abv_X_14[%96] : vector<32xi32>, index -> i32
          %97 = arith.constant 32 : i32
          %98 = arith.index_cast %92 : i5 to index
          %X_read_2 = coredsl.state.read %abv_X_14[%98] : vector<32xi32>, index -> i32
          %99 = arith.cmpi eq, %X_read_1, %X_read_2 : i32
          %abv_X_15, %PC_15, %abv_MEM_11, %abv_FENCE_11, %abv_RES_13, %PRIV_13, %DPC_13, %pc_written_6 = scf.if %99 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %100 = arith.constant 4 : i32
            %101 = arith.extui %91 : i13 to i32
            %102 = comb.extract %101 from 0 :  (i32) -> i2
            %103 = arith.extui %102 : i2 to i32
            %104 = arith.constant 0 : i32
            %105 = arith.cmpi ne, %103, %104 : i32
            %abv_X_16, %PC_16, %abv_MEM_12, %abv_FENCE_12, %abv_RES_14, %PRIV_14, %DPC_14, %pc_written_7 = scf.if %105 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %106 = arith.constant false
              %107 = arith.extui %106 : i1 to i32
              %108 = arith.constant 0 : i32
              %PC_read_6 = coredsl.state.read %PC_14 : i32 -> i32
              %DPC_15 = coredsl.state.update %DPC_12, %PC_read_6 : i32, i32 -> i32
              %109 = arith.constant -1 : i2
              %110 = arith.extui %109 : i2 to i3
              %PRIV_15 = coredsl.state.update %PRIV_12, %110 : i3, i3 -> i3
              %PC_17 = coredsl.state.update %PC_14, %108 : i32, i32 -> i32
              %111 = arith.constant true
              %112 = arith.constant false
              %113 = arith.index_cast %112 : i1 to index
              %114 = arith.trunci %107 : i32 to i8
              %abv_RES_15 = coredsl.state.update %abv_RES_12[%113], %114 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_14, %PC_17, %abv_MEM_10, %abv_FENCE_10, %abv_RES_15, %PRIV_15, %DPC_15, %111 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_7 = coredsl.state.read %PC_14 : i32 -> i32
              %115 = arith.extsi %91 : i13 to i32
              %116 = arith.addi %PC_read_7, %115 : i32
              %PC_18 = coredsl.state.update %PC_14, %116 : i32, i32 -> i32
              %117 = arith.constant true
              scf.yield %abv_X_14, %PC_18, %abv_MEM_10, %abv_FENCE_10, %abv_RES_12, %PRIV_12, %DPC_12, %117 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_16, %PC_16, %abv_MEM_12, %abv_FENCE_12, %abv_RES_14, %PRIV_14, %DPC_14, %pc_written_7 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_15, %PC_15, %abv_MEM_11, %abv_FENCE_11, %abv_RES_13, %PRIV_13, %DPC_13, %pc_written_6 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BNE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb6(%118: i13, %119: i5, %120: i5, %abv_X_17: vector<32xi32>, %PC_19: i32, %abv_MEM_13: vector<4294967296xi8>, %abv_FENCE_13: vector<8xi32>, %abv_RES_16: vector<8xi8>, %PRIV_16: i3, %DPC_16: i32):
          %121 = arith.constant false
          %122 = arith.constant 32 : i32
          %123 = arith.index_cast %120 : i5 to index
          %X_read_3 = coredsl.state.read %abv_X_17[%123] : vector<32xi32>, index -> i32
          %124 = arith.constant 32 : i32
          %125 = arith.index_cast %119 : i5 to index
          %X_read_4 = coredsl.state.read %abv_X_17[%125] : vector<32xi32>, index -> i32
          %126 = arith.cmpi ne, %X_read_3, %X_read_4 : i32
          %abv_X_18, %PC_20, %abv_MEM_14, %abv_FENCE_14, %abv_RES_17, %PRIV_17, %DPC_17, %pc_written_8 = scf.if %126 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %127 = arith.constant 4 : i32
            %128 = arith.extui %118 : i13 to i32
            %129 = comb.extract %128 from 0 :  (i32) -> i2
            %130 = arith.extui %129 : i2 to i32
            %131 = arith.constant 0 : i32
            %132 = arith.cmpi ne, %130, %131 : i32
            %abv_X_19, %PC_21, %abv_MEM_15, %abv_FENCE_15, %abv_RES_18, %PRIV_18, %DPC_18, %pc_written_9 = scf.if %132 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %133 = arith.constant false
              %134 = arith.extui %133 : i1 to i32
              %135 = arith.constant 0 : i32
              %PC_read_8 = coredsl.state.read %PC_19 : i32 -> i32
              %DPC_19 = coredsl.state.update %DPC_16, %PC_read_8 : i32, i32 -> i32
              %136 = arith.constant -1 : i2
              %137 = arith.extui %136 : i2 to i3
              %PRIV_19 = coredsl.state.update %PRIV_16, %137 : i3, i3 -> i3
              %PC_22 = coredsl.state.update %PC_19, %135 : i32, i32 -> i32
              %138 = arith.constant true
              %139 = arith.constant false
              %140 = arith.index_cast %139 : i1 to index
              %141 = arith.trunci %134 : i32 to i8
              %abv_RES_19 = coredsl.state.update %abv_RES_16[%140], %141 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_17, %PC_22, %abv_MEM_13, %abv_FENCE_13, %abv_RES_19, %PRIV_19, %DPC_19, %138 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_9 = coredsl.state.read %PC_19 : i32 -> i32
              %142 = arith.extsi %118 : i13 to i32
              %143 = arith.addi %PC_read_9, %142 : i32
              %PC_23 = coredsl.state.update %PC_19, %143 : i32, i32 -> i32
              %144 = arith.constant true
              scf.yield %abv_X_17, %PC_23, %abv_MEM_13, %abv_FENCE_13, %abv_RES_16, %PRIV_16, %DPC_16, %144 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_19, %PC_21, %abv_MEM_15, %abv_FENCE_15, %abv_RES_18, %PRIV_18, %DPC_18, %pc_written_9 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_18, %PC_20, %abv_MEM_14, %abv_FENCE_14, %abv_RES_17, %PRIV_17, %DPC_17, %pc_written_8 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BLT", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb7(%145: i13, %146: i5, %147: i5, %abv_X_20: vector<32xi32>, %PC_24: i32, %abv_MEM_16: vector<4294967296xi8>, %abv_FENCE_16: vector<8xi32>, %abv_RES_20: vector<8xi8>, %PRIV_20: i3, %DPC_20: i32):
          %148 = arith.constant false
          %149 = arith.constant 32 : i32
          %150 = arith.index_cast %147 : i5 to index
          %151 = arith.constant 32 : i32
          %152 = arith.index_cast %147 : i5 to index
          %X_read_5 = coredsl.state.read %abv_X_20[%152] : vector<32xi32>, index -> i32
          %153 = arith.constant 32 : i32
          %154 = arith.index_cast %146 : i5 to index
          %155 = arith.constant 32 : i32
          %156 = arith.index_cast %146 : i5 to index
          %X_read_6 = coredsl.state.read %abv_X_20[%156] : vector<32xi32>, index -> i32
          %157 = arith.cmpi slt, %X_read_5, %X_read_6 : i32
          %abv_X_21, %PC_25, %abv_MEM_17, %abv_FENCE_17, %abv_RES_21, %PRIV_21, %DPC_21, %pc_written_10 = scf.if %157 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %158 = arith.constant 4 : i32
            %159 = arith.extui %145 : i13 to i32
            %160 = comb.extract %159 from 0 :  (i32) -> i2
            %161 = arith.extui %160 : i2 to i32
            %162 = arith.constant 0 : i32
            %163 = arith.cmpi ne, %161, %162 : i32
            %abv_X_22, %PC_26, %abv_MEM_18, %abv_FENCE_18, %abv_RES_22, %PRIV_22, %DPC_22, %pc_written_11 = scf.if %163 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %164 = arith.constant false
              %165 = arith.extui %164 : i1 to i32
              %166 = arith.constant 0 : i32
              %PC_read_10 = coredsl.state.read %PC_24 : i32 -> i32
              %DPC_23 = coredsl.state.update %DPC_20, %PC_read_10 : i32, i32 -> i32
              %167 = arith.constant -1 : i2
              %168 = arith.extui %167 : i2 to i3
              %PRIV_23 = coredsl.state.update %PRIV_20, %168 : i3, i3 -> i3
              %PC_27 = coredsl.state.update %PC_24, %166 : i32, i32 -> i32
              %169 = arith.constant true
              %170 = arith.constant false
              %171 = arith.index_cast %170 : i1 to index
              %172 = arith.trunci %165 : i32 to i8
              %abv_RES_23 = coredsl.state.update %abv_RES_20[%171], %172 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_20, %PC_27, %abv_MEM_16, %abv_FENCE_16, %abv_RES_23, %PRIV_23, %DPC_23, %169 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_11 = coredsl.state.read %PC_24 : i32 -> i32
              %173 = arith.extsi %145 : i13 to i32
              %174 = arith.addi %PC_read_11, %173 : i32
              %PC_28 = coredsl.state.update %PC_24, %174 : i32, i32 -> i32
              %175 = arith.constant true
              scf.yield %abv_X_20, %PC_28, %abv_MEM_16, %abv_FENCE_16, %abv_RES_20, %PRIV_20, %DPC_20, %175 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_22, %PC_26, %abv_MEM_18, %abv_FENCE_18, %abv_RES_22, %PRIV_22, %DPC_22, %pc_written_11 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_21, %PC_25, %abv_MEM_17, %abv_FENCE_17, %abv_RES_21, %PRIV_21, %DPC_21, %pc_written_10 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BGE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb8(%176: i13, %177: i5, %178: i5, %abv_X_23: vector<32xi32>, %PC_29: i32, %abv_MEM_19: vector<4294967296xi8>, %abv_FENCE_19: vector<8xi32>, %abv_RES_24: vector<8xi8>, %PRIV_24: i3, %DPC_24: i32):
          %179 = arith.constant false
          %180 = arith.constant 32 : i32
          %181 = arith.index_cast %178 : i5 to index
          %182 = arith.constant 32 : i32
          %183 = arith.index_cast %178 : i5 to index
          %X_read_7 = coredsl.state.read %abv_X_23[%183] : vector<32xi32>, index -> i32
          %184 = arith.constant 32 : i32
          %185 = arith.index_cast %177 : i5 to index
          %186 = arith.constant 32 : i32
          %187 = arith.index_cast %177 : i5 to index
          %X_read_8 = coredsl.state.read %abv_X_23[%187] : vector<32xi32>, index -> i32
          %188 = arith.cmpi sge, %X_read_7, %X_read_8 : i32
          %abv_X_24, %PC_30, %abv_MEM_20, %abv_FENCE_20, %abv_RES_25, %PRIV_25, %DPC_25, %pc_written_12 = scf.if %188 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %189 = arith.constant 4 : i32
            %190 = arith.extui %176 : i13 to i32
            %191 = comb.extract %190 from 0 :  (i32) -> i2
            %192 = arith.extui %191 : i2 to i32
            %193 = arith.constant 0 : i32
            %194 = arith.cmpi ne, %192, %193 : i32
            %abv_X_25, %PC_31, %abv_MEM_21, %abv_FENCE_21, %abv_RES_26, %PRIV_26, %DPC_26, %pc_written_13 = scf.if %194 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %195 = arith.constant false
              %196 = arith.extui %195 : i1 to i32
              %197 = arith.constant 0 : i32
              %PC_read_12 = coredsl.state.read %PC_29 : i32 -> i32
              %DPC_27 = coredsl.state.update %DPC_24, %PC_read_12 : i32, i32 -> i32
              %198 = arith.constant -1 : i2
              %199 = arith.extui %198 : i2 to i3
              %PRIV_27 = coredsl.state.update %PRIV_24, %199 : i3, i3 -> i3
              %PC_32 = coredsl.state.update %PC_29, %197 : i32, i32 -> i32
              %200 = arith.constant true
              %201 = arith.constant false
              %202 = arith.index_cast %201 : i1 to index
              %203 = arith.trunci %196 : i32 to i8
              %abv_RES_27 = coredsl.state.update %abv_RES_24[%202], %203 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_23, %PC_32, %abv_MEM_19, %abv_FENCE_19, %abv_RES_27, %PRIV_27, %DPC_27, %200 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_13 = coredsl.state.read %PC_29 : i32 -> i32
              %204 = arith.extsi %176 : i13 to i32
              %205 = arith.addi %PC_read_13, %204 : i32
              %PC_33 = coredsl.state.update %PC_29, %205 : i32, i32 -> i32
              %206 = arith.constant true
              scf.yield %abv_X_23, %PC_33, %abv_MEM_19, %abv_FENCE_19, %abv_RES_24, %PRIV_24, %DPC_24, %206 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_25, %PC_31, %abv_MEM_21, %abv_FENCE_21, %abv_RES_26, %PRIV_26, %DPC_26, %pc_written_13 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_24, %PC_30, %abv_MEM_20, %abv_FENCE_20, %abv_RES_25, %PRIV_25, %DPC_25, %pc_written_12 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BLTU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb9(%207: i13, %208: i5, %209: i5, %abv_X_26: vector<32xi32>, %PC_34: i32, %abv_MEM_22: vector<4294967296xi8>, %abv_FENCE_22: vector<8xi32>, %abv_RES_28: vector<8xi8>, %PRIV_28: i3, %DPC_28: i32):
          %210 = arith.constant false
          %211 = arith.constant 32 : i32
          %212 = arith.index_cast %209 : i5 to index
          %X_read_9 = coredsl.state.read %abv_X_26[%212] : vector<32xi32>, index -> i32
          %213 = arith.constant 32 : i32
          %214 = arith.index_cast %208 : i5 to index
          %X_read_10 = coredsl.state.read %abv_X_26[%214] : vector<32xi32>, index -> i32
          %215 = arith.cmpi ult, %X_read_9, %X_read_10 : i32
          %abv_X_27, %PC_35, %abv_MEM_23, %abv_FENCE_23, %abv_RES_29, %PRIV_29, %DPC_29, %pc_written_14 = scf.if %215 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %216 = arith.constant 4 : i32
            %217 = arith.extui %207 : i13 to i32
            %218 = comb.extract %217 from 0 :  (i32) -> i2
            %219 = arith.extui %218 : i2 to i32
            %220 = arith.constant 0 : i32
            %221 = arith.cmpi ne, %219, %220 : i32
            %abv_X_28, %PC_36, %abv_MEM_24, %abv_FENCE_24, %abv_RES_30, %PRIV_30, %DPC_30, %pc_written_15 = scf.if %221 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %222 = arith.constant false
              %223 = arith.extui %222 : i1 to i32
              %224 = arith.constant 0 : i32
              %PC_read_14 = coredsl.state.read %PC_34 : i32 -> i32
              %DPC_31 = coredsl.state.update %DPC_28, %PC_read_14 : i32, i32 -> i32
              %225 = arith.constant -1 : i2
              %226 = arith.extui %225 : i2 to i3
              %PRIV_31 = coredsl.state.update %PRIV_28, %226 : i3, i3 -> i3
              %PC_37 = coredsl.state.update %PC_34, %224 : i32, i32 -> i32
              %227 = arith.constant true
              %228 = arith.constant false
              %229 = arith.index_cast %228 : i1 to index
              %230 = arith.trunci %223 : i32 to i8
              %abv_RES_31 = coredsl.state.update %abv_RES_28[%229], %230 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_26, %PC_37, %abv_MEM_22, %abv_FENCE_22, %abv_RES_31, %PRIV_31, %DPC_31, %227 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_15 = coredsl.state.read %PC_34 : i32 -> i32
              %231 = arith.extsi %207 : i13 to i32
              %232 = arith.addi %PC_read_15, %231 : i32
              %PC_38 = coredsl.state.update %PC_34, %232 : i32, i32 -> i32
              %233 = arith.constant true
              scf.yield %abv_X_26, %PC_38, %abv_MEM_22, %abv_FENCE_22, %abv_RES_28, %PRIV_28, %DPC_28, %233 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_28, %PC_36, %abv_MEM_24, %abv_FENCE_24, %abv_RES_30, %PRIV_30, %DPC_30, %pc_written_15 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_27, %PC_35, %abv_MEM_23, %abv_FENCE_23, %abv_RES_29, %PRIV_29, %DPC_29, %pc_written_14 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"BGEU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
        ^bb10(%234: i13, %235: i5, %236: i5, %abv_X_29: vector<32xi32>, %PC_39: i32, %abv_MEM_25: vector<4294967296xi8>, %abv_FENCE_25: vector<8xi32>, %abv_RES_32: vector<8xi8>, %PRIV_32: i3, %DPC_32: i32):
          %237 = arith.constant false
          %238 = arith.constant 32 : i32
          %239 = arith.index_cast %236 : i5 to index
          %X_read_11 = coredsl.state.read %abv_X_29[%239] : vector<32xi32>, index -> i32
          %240 = arith.constant 32 : i32
          %241 = arith.index_cast %235 : i5 to index
          %X_read_12 = coredsl.state.read %abv_X_29[%241] : vector<32xi32>, index -> i32
          %242 = arith.cmpi uge, %X_read_11, %X_read_12 : i32
          %abv_X_30, %PC_40, %abv_MEM_26, %abv_FENCE_26, %abv_RES_33, %PRIV_33, %DPC_33, %pc_written_16 = scf.if %242 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %243 = arith.constant 4 : i32
            %244 = arith.extui %234 : i13 to i32
            %245 = comb.extract %244 from 0 :  (i32) -> i2
            %246 = arith.extui %245 : i2 to i32
            %247 = arith.constant 0 : i32
            %248 = arith.cmpi ne, %246, %247 : i32
            %abv_X_31, %PC_41, %abv_MEM_27, %abv_FENCE_27, %abv_RES_34, %PRIV_34, %DPC_34, %pc_written_17 = scf.if %248 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
              %249 = arith.constant false
              %250 = arith.extui %249 : i1 to i32
              %251 = arith.constant 0 : i32
              %PC_read_16 = coredsl.state.read %PC_39 : i32 -> i32
              %DPC_35 = coredsl.state.update %DPC_32, %PC_read_16 : i32, i32 -> i32
              %252 = arith.constant -1 : i2
              %253 = arith.extui %252 : i2 to i3
              %PRIV_35 = coredsl.state.update %PRIV_32, %253 : i3, i3 -> i3
              %PC_42 = coredsl.state.update %PC_39, %251 : i32, i32 -> i32
              %254 = arith.constant true
              %255 = arith.constant false
              %256 = arith.index_cast %255 : i1 to index
              %257 = arith.trunci %250 : i32 to i8
              %abv_RES_35 = coredsl.state.update %abv_RES_32[%256], %257 : vector<8xi8>, index, i8 -> vector<8xi8>
              scf.yield %abv_X_29, %PC_42, %abv_MEM_25, %abv_FENCE_25, %abv_RES_35, %PRIV_35, %DPC_35, %254 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            } else {
              %PC_read_17 = coredsl.state.read %PC_39 : i32 -> i32
              %258 = arith.extsi %234 : i13 to i32
              %259 = arith.addi %PC_read_17, %258 : i32
              %PC_43 = coredsl.state.update %PC_39, %259 : i32, i32 -> i32
              %260 = arith.constant true
              scf.yield %abv_X_29, %PC_43, %abv_MEM_25, %abv_FENCE_25, %abv_RES_32, %PRIV_32, %DPC_32, %260 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
            }
            scf.yield %abv_X_31, %PC_41, %abv_MEM_27, %abv_FENCE_27, %abv_RES_34, %PRIV_34, %DPC_34, %pc_written_17 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_30, %PC_40, %abv_MEM_26, %abv_FENCE_26, %abv_RES_33, %PRIV_33, %DPC_33, %pc_written_16 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb11(%261: i12, %262: i5, %263: i5, %abv_X_32: vector<32xi32>, %PC_44: i32, %abv_MEM_28: vector<4294967296xi8>, %abv_FENCE_28: vector<8xi32>, %abv_RES_36: vector<8xi8>, %PRIV_36: i3, %DPC_36: i32):
          %264 = arith.constant false
          %265 = arith.constant 32 : i32
          %266 = arith.index_cast %262 : i5 to index
          %X_read_13 = coredsl.state.read %abv_X_32[%266] : vector<32xi32>, index -> i32
          %267 = arith.extsi %261 : i12 to i32
          %268 = arith.addi %X_read_13, %267 : i32
          %269 = arith.index_cast %268 : i32 to index
          %270 = arith.index_cast %268 : i32 to index
          %MEM_read = coredsl.state.read %abv_MEM_28[%270] : vector<4294967296xi8>, index -> i8
          %271 = arith.constant 32 : i32
          %272 = arith.constant false
          %273 = arith.constant 0 : i5
          %274 = arith.cmpi ne, %263, %273 : i5
          %abv_X_33, %PC_45, %abv_MEM_29, %abv_FENCE_29, %abv_RES_37, %PRIV_37, %DPC_37, %pc_written_18 = scf.if %274 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %275 = arith.constant 32 : i32
            %276 = arith.index_cast %263 : i5 to index
            %277 = arith.extsi %MEM_read : i8 to i32
            %abv_X_34 = coredsl.state.update %abv_X_32[%276], %277 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_34, %PC_44, %abv_MEM_28, %abv_FENCE_28, %abv_RES_36, %PRIV_36, %DPC_36, %264 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_33, %PC_45, %abv_MEM_29, %abv_FENCE_29, %abv_RES_37, %PRIV_37, %DPC_37, %pc_written_18 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb12(%278: i12, %279: i5, %280: i5, %abv_X_35: vector<32xi32>, %PC_46: i32, %abv_MEM_30: vector<4294967296xi8>, %abv_FENCE_30: vector<8xi32>, %abv_RES_38: vector<8xi8>, %PRIV_38: i3, %DPC_38: i32):
          %281 = arith.constant false
          %282 = arith.constant 32 : i32
          %283 = arith.index_cast %279 : i5 to index
          %X_read_14 = coredsl.state.read %abv_X_35[%283] : vector<32xi32>, index -> i32
          %284 = arith.extsi %278 : i12 to i32
          %285 = arith.addi %X_read_14, %284 : i32
          %286 = arith.index_cast %285 : i32 to index
          %MEM_read_vec = coredsl.state.read %abv_MEM_30[%286 x 2] : vector<4294967296xi8>, index -> vector<2xi8>
          %287 = vector.extract %MEM_read_vec[0] : i8 from vector<2xi8>
          %288 = vector.extract %MEM_read_vec[1] : i8 from vector<2xi8>
          %289 = comb.concat %288, %287 : i8, i8
          %290 = arith.constant 32 : i32
          %291 = arith.constant false
          %292 = arith.constant 0 : i5
          %293 = arith.cmpi ne, %280, %292 : i5
          %abv_X_36, %PC_47, %abv_MEM_31, %abv_FENCE_31, %abv_RES_39, %PRIV_39, %DPC_39, %pc_written_19 = scf.if %293 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %294 = arith.constant 32 : i32
            %295 = arith.index_cast %280 : i5 to index
            %296 = arith.extsi %289 : i16 to i32
            %abv_X_37 = coredsl.state.update %abv_X_35[%295], %296 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_37, %PC_46, %abv_MEM_30, %abv_FENCE_30, %abv_RES_38, %PRIV_38, %DPC_38, %281 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_36, %PC_47, %abv_MEM_31, %abv_FENCE_31, %abv_RES_39, %PRIV_39, %DPC_39, %pc_written_19 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb13(%297: i12, %298: i5, %299: i5, %abv_X_38: vector<32xi32>, %PC_48: i32, %abv_MEM_32: vector<4294967296xi8>, %abv_FENCE_32: vector<8xi32>, %abv_RES_40: vector<8xi8>, %PRIV_40: i3, %DPC_40: i32):
          %300 = arith.constant false
          %301 = arith.constant 32 : i32
          %302 = arith.index_cast %298 : i5 to index
          %X_read_15 = coredsl.state.read %abv_X_38[%302] : vector<32xi32>, index -> i32
          %303 = arith.extsi %297 : i12 to i32
          %304 = arith.addi %X_read_15, %303 : i32
          %305 = arith.index_cast %304 : i32 to index
          %MEM_read_vec_1 = coredsl.state.read %abv_MEM_32[%305 x 4] : vector<4294967296xi8>, index -> vector<4xi8>
          %306 = vector.extract %MEM_read_vec_1[0] : i8 from vector<4xi8>
          %307 = vector.extract %MEM_read_vec_1[1] : i8 from vector<4xi8>
          %308 = vector.extract %MEM_read_vec_1[2] : i8 from vector<4xi8>
          %309 = vector.extract %MEM_read_vec_1[3] : i8 from vector<4xi8>
          %310 = comb.concat %309, %308, %307, %306 : i8, i8, i8, i8
          %311 = arith.constant 32 : i32
          %312 = arith.constant false
          %313 = arith.constant 0 : i5
          %314 = arith.cmpi ne, %299, %313 : i5
          %abv_X_39, %PC_49, %abv_MEM_33, %abv_FENCE_33, %abv_RES_41, %PRIV_41, %DPC_41, %pc_written_20 = scf.if %314 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %315 = arith.constant 32 : i32
            %316 = arith.index_cast %299 : i5 to index
            %abv_X_40 = coredsl.state.update %abv_X_38[%316], %310 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_40, %PC_48, %abv_MEM_32, %abv_FENCE_32, %abv_RES_40, %PRIV_40, %DPC_40, %300 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_39, %PC_49, %abv_MEM_33, %abv_FENCE_33, %abv_RES_41, %PRIV_41, %DPC_41, %pc_written_20 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LBU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb14(%317: i12, %318: i5, %319: i5, %abv_X_41: vector<32xi32>, %PC_50: i32, %abv_MEM_34: vector<4294967296xi8>, %abv_FENCE_34: vector<8xi32>, %abv_RES_42: vector<8xi8>, %PRIV_42: i3, %DPC_42: i32):
          %320 = arith.constant false
          %321 = arith.constant 32 : i32
          %322 = arith.index_cast %318 : i5 to index
          %X_read_16 = coredsl.state.read %abv_X_41[%322] : vector<32xi32>, index -> i32
          %323 = arith.extsi %317 : i12 to i32
          %324 = arith.addi %X_read_16, %323 : i32
          %325 = arith.index_cast %324 : i32 to index
          %326 = arith.index_cast %324 : i32 to index
          %MEM_read_1 = coredsl.state.read %abv_MEM_34[%326] : vector<4294967296xi8>, index -> i8
          %327 = arith.constant 32 : i32
          %328 = arith.constant false
          %329 = arith.constant 0 : i5
          %330 = arith.cmpi ne, %319, %329 : i5
          %abv_X_42, %PC_51, %abv_MEM_35, %abv_FENCE_35, %abv_RES_43, %PRIV_43, %DPC_43, %pc_written_21 = scf.if %330 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %331 = arith.constant 32 : i32
            %332 = arith.index_cast %319 : i5 to index
            %333 = arith.extui %MEM_read_1 : i8 to i32
            %abv_X_43 = coredsl.state.update %abv_X_41[%332], %333 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_43, %PC_50, %abv_MEM_34, %abv_FENCE_34, %abv_RES_42, %PRIV_42, %DPC_42, %320 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_42, %PC_51, %abv_MEM_35, %abv_FENCE_35, %abv_RES_43, %PRIV_43, %DPC_43, %pc_written_21 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"LHU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
        ^bb15(%334: i12, %335: i5, %336: i5, %abv_X_44: vector<32xi32>, %PC_52: i32, %abv_MEM_36: vector<4294967296xi8>, %abv_FENCE_36: vector<8xi32>, %abv_RES_44: vector<8xi8>, %PRIV_44: i3, %DPC_44: i32):
          %337 = arith.constant false
          %338 = arith.constant 32 : i32
          %339 = arith.index_cast %335 : i5 to index
          %X_read_17 = coredsl.state.read %abv_X_44[%339] : vector<32xi32>, index -> i32
          %340 = arith.extsi %334 : i12 to i32
          %341 = arith.addi %X_read_17, %340 : i32
          %342 = arith.index_cast %341 : i32 to index
          %MEM_read_vec_2 = coredsl.state.read %abv_MEM_36[%342 x 2] : vector<4294967296xi8>, index -> vector<2xi8>
          %343 = vector.extract %MEM_read_vec_2[0] : i8 from vector<2xi8>
          %344 = vector.extract %MEM_read_vec_2[1] : i8 from vector<2xi8>
          %345 = comb.concat %344, %343 : i8, i8
          %346 = arith.constant 32 : i32
          %347 = arith.constant false
          %348 = arith.constant 0 : i5
          %349 = arith.cmpi ne, %336, %348 : i5
          %abv_X_45, %PC_53, %abv_MEM_37, %abv_FENCE_37, %abv_RES_45, %PRIV_45, %DPC_45, %pc_written_22 = scf.if %349 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %350 = arith.constant 32 : i32
            %351 = arith.index_cast %336 : i5 to index
            %352 = arith.extui %345 : i16 to i32
            %abv_X_46 = coredsl.state.update %abv_X_44[%351], %352 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_46, %PC_52, %abv_MEM_36, %abv_FENCE_36, %abv_RES_44, %PRIV_44, %DPC_44, %337 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_45, %PC_53, %abv_MEM_37, %abv_FENCE_37, %abv_RES_45, %PRIV_45, %DPC_45, %pc_written_22 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb16(%353: i12, %354: i5, %355: i5, %abv_X_47: vector<32xi32>, %PC_54: i32, %abv_MEM_38: vector<4294967296xi8>, %abv_FENCE_38: vector<8xi32>, %abv_RES_46: vector<8xi8>, %PRIV_46: i3, %DPC_46: i32):
          %356 = arith.constant false
          %357 = arith.constant 32 : i32
          %358 = arith.index_cast %355 : i5 to index
          %X_read_18 = coredsl.state.read %abv_X_47[%358] : vector<32xi32>, index -> i32
          %359 = arith.extsi %353 : i12 to i32
          %360 = arith.addi %X_read_18, %359 : i32
          %361 = arith.index_cast %360 : i32 to index
          %362 = arith.constant 32 : i32
          %363 = arith.index_cast %354 : i5 to index
          %364 = arith.constant 32 : i32
          %365 = arith.index_cast %354 : i5 to index
          %X_read_19 = coredsl.state.read %abv_X_47[%365] : vector<32xi32>, index -> i32
          %366 = arith.trunci %X_read_19 : i32 to i8
          %abv_MEM_39 = coredsl.state.update %abv_MEM_38[%361], %366 : vector<4294967296xi8>, index, i8 -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_47, %PC_54, %abv_MEM_39, %abv_FENCE_38, %abv_RES_46, %PRIV_46, %DPC_46, %356 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb17(%367: i12, %368: i5, %369: i5, %abv_X_48: vector<32xi32>, %PC_55: i32, %abv_MEM_40: vector<4294967296xi8>, %abv_FENCE_39: vector<8xi32>, %abv_RES_47: vector<8xi8>, %PRIV_47: i3, %DPC_47: i32):
          %370 = arith.constant false
          %371 = arith.constant 32 : i32
          %372 = arith.index_cast %369 : i5 to index
          %X_read_20 = coredsl.state.read %abv_X_48[%372] : vector<32xi32>, index -> i32
          %373 = arith.extsi %367 : i12 to i32
          %374 = arith.addi %X_read_20, %373 : i32
          %375 = arith.index_cast %374 : i32 to index
          %376 = arith.constant 32 : i32
          %377 = arith.index_cast %368 : i5 to index
          %378 = arith.constant 32 : i32
          %379 = arith.index_cast %368 : i5 to index
          %X_read_21 = coredsl.state.read %abv_X_48[%379] : vector<32xi32>, index -> i32
          %380 = arith.trunci %X_read_21 : i32 to i16
          %381 = arith.constant dense<0> : vector<2xi8>
          %382 = comb.extract %380 from 0 :  (i16) -> i8
          %383 = vector.insert %382, %381 [0] : i8 into vector<2xi8>
          %384 = comb.extract %380 from 8 :  (i16) -> i8
          %385 = vector.insert %384, %383 [1] : i8 into vector<2xi8>
          %abv_MEM_41 = coredsl.state.update %abv_MEM_40[%375 x 2], %385 : vector<4294967296xi8>, index, vector<2xi8> -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_48, %PC_55, %abv_MEM_41, %abv_FENCE_39, %abv_RES_47, %PRIV_47, %DPC_47, %370 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
        ^bb18(%386: i12, %387: i5, %388: i5, %abv_X_49: vector<32xi32>, %PC_56: i32, %abv_MEM_42: vector<4294967296xi8>, %abv_FENCE_40: vector<8xi32>, %abv_RES_48: vector<8xi8>, %PRIV_48: i3, %DPC_48: i32):
          %389 = arith.constant false
          %390 = arith.constant 32 : i32
          %391 = arith.index_cast %388 : i5 to index
          %X_read_22 = coredsl.state.read %abv_X_49[%391] : vector<32xi32>, index -> i32
          %392 = arith.extsi %386 : i12 to i32
          %393 = arith.addi %X_read_22, %392 : i32
          %394 = arith.index_cast %393 : i32 to index
          %395 = arith.constant 32 : i32
          %396 = arith.index_cast %387 : i5 to index
          %397 = arith.constant 32 : i32
          %398 = arith.index_cast %387 : i5 to index
          %X_read_23 = coredsl.state.read %abv_X_49[%398] : vector<32xi32>, index -> i32
          %399 = arith.constant dense<0> : vector<4xi8>
          %400 = comb.extract %X_read_23 from 0 :  (i32) -> i8
          %401 = vector.insert %400, %399 [0] : i8 into vector<4xi8>
          %402 = comb.extract %X_read_23 from 8 :  (i32) -> i8
          %403 = vector.insert %402, %401 [1] : i8 into vector<4xi8>
          %404 = comb.extract %X_read_23 from 16 :  (i32) -> i8
          %405 = vector.insert %404, %403 [2] : i8 into vector<4xi8>
          %406 = comb.extract %X_read_23 from 24 :  (i32) -> i8
          %407 = vector.insert %406, %405 [3] : i8 into vector<4xi8>
          %abv_MEM_43 = coredsl.state.update %abv_MEM_42[%394 x 4], %407 : vector<4294967296xi8>, index, vector<4xi8> -> vector<4294967296xi8>
          coredsl.exec_yield %abv_X_49, %PC_56, %abv_MEM_43, %abv_FENCE_40, %abv_RES_48, %PRIV_48, %DPC_48, %389 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ADDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb19(%408: i12, %409: i5, %410: i5, %abv_X_50: vector<32xi32>, %PC_57: i32, %abv_MEM_44: vector<4294967296xi8>, %abv_FENCE_41: vector<8xi32>, %abv_RES_49: vector<8xi8>, %PRIV_49: i3, %DPC_49: i32):
          %411 = arith.constant false
          %412 = arith.constant 32 : i32
          %413 = arith.constant false
          %414 = arith.constant 0 : i5
          %415 = arith.cmpi ne, %410, %414 : i5
          %abv_X_51, %PC_58, %abv_MEM_45, %abv_FENCE_42, %abv_RES_50, %PRIV_50, %DPC_50, %pc_written_23 = scf.if %415 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %416 = arith.constant 32 : i32
            %417 = arith.index_cast %410 : i5 to index
            %418 = arith.constant 32 : i32
            %419 = arith.index_cast %409 : i5 to index
            %X_read_24 = coredsl.state.read %abv_X_50[%419] : vector<32xi32>, index -> i32
            %420 = arith.extsi %408 : i12 to i32
            %421 = arith.addi %X_read_24, %420 : i32
            %abv_X_52 = coredsl.state.update %abv_X_50[%417], %421 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_52, %PC_57, %abv_MEM_44, %abv_FENCE_41, %abv_RES_49, %PRIV_49, %DPC_49, %411 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_51, %PC_58, %abv_MEM_45, %abv_FENCE_42, %abv_RES_50, %PRIV_50, %DPC_50, %pc_written_23 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb20(%422: i12, %423: i5, %424: i5, %abv_X_53: vector<32xi32>, %PC_59: i32, %abv_MEM_46: vector<4294967296xi8>, %abv_FENCE_43: vector<8xi32>, %abv_RES_51: vector<8xi8>, %PRIV_51: i3, %DPC_51: i32):
          %425 = arith.constant false
          %426 = arith.constant 32 : i32
          %427 = arith.constant false
          %428 = arith.constant 0 : i5
          %429 = arith.cmpi ne, %424, %428 : i5
          %abv_X_54, %PC_60, %abv_MEM_47, %abv_FENCE_44, %abv_RES_52, %PRIV_52, %DPC_52, %pc_written_24 = scf.if %429 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %430 = arith.constant 32 : i32
            %431 = arith.index_cast %424 : i5 to index
            %432 = arith.constant 32 : i32
            %433 = arith.index_cast %423 : i5 to index
            %X_read_25 = coredsl.state.read %abv_X_53[%433] : vector<32xi32>, index -> i32
            %434 = arith.extsi %422 : i12 to i32
            %435 = arith.cmpi slt, %X_read_25, %434 : i32
            %436 = arith.constant true
            %437 = arith.constant false
            %438 = arith.select %435, %436, %437 : i1
            %439 = arith.extui %438 : i1 to i32
            %abv_X_55 = coredsl.state.update %abv_X_53[%431], %439 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_55, %PC_59, %abv_MEM_46, %abv_FENCE_43, %abv_RES_51, %PRIV_51, %DPC_51, %425 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_54, %PC_60, %abv_MEM_47, %abv_FENCE_44, %abv_RES_52, %PRIV_52, %DPC_52, %pc_written_24 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTIU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb21(%440: i12, %441: i5, %442: i5, %abv_X_56: vector<32xi32>, %PC_61: i32, %abv_MEM_48: vector<4294967296xi8>, %abv_FENCE_45: vector<8xi32>, %abv_RES_53: vector<8xi8>, %PRIV_53: i3, %DPC_53: i32):
          %443 = arith.constant false
          %444 = arith.constant 32 : i32
          %445 = arith.constant false
          %446 = arith.constant 0 : i5
          %447 = arith.cmpi ne, %442, %446 : i5
          %abv_X_57, %PC_62, %abv_MEM_49, %abv_FENCE_46, %abv_RES_54, %PRIV_54, %DPC_54, %pc_written_25 = scf.if %447 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %448 = arith.constant 32 : i32
            %449 = arith.index_cast %442 : i5 to index
            %450 = arith.constant 32 : i32
            %451 = arith.index_cast %441 : i5 to index
            %X_read_26 = coredsl.state.read %abv_X_56[%451] : vector<32xi32>, index -> i32
            %452 = arith.extsi %440 : i12 to i32
            %453 = arith.cmpi ult, %X_read_26, %452 : i32
            %454 = arith.constant true
            %455 = arith.constant false
            %456 = arith.select %453, %454, %455 : i1
            %457 = arith.extui %456 : i1 to i32
            %abv_X_58 = coredsl.state.update %abv_X_56[%449], %457 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_58, %PC_61, %abv_MEM_48, %abv_FENCE_45, %abv_RES_53, %PRIV_53, %DPC_53, %443 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_57, %PC_62, %abv_MEM_49, %abv_FENCE_46, %abv_RES_54, %PRIV_54, %DPC_54, %pc_written_25 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"XORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb22(%458: i12, %459: i5, %460: i5, %abv_X_59: vector<32xi32>, %PC_63: i32, %abv_MEM_50: vector<4294967296xi8>, %abv_FENCE_47: vector<8xi32>, %abv_RES_55: vector<8xi8>, %PRIV_55: i3, %DPC_55: i32):
          %461 = arith.constant false
          %462 = arith.constant 32 : i32
          %463 = arith.constant false
          %464 = arith.constant 0 : i5
          %465 = arith.cmpi ne, %460, %464 : i5
          %abv_X_60, %PC_64, %abv_MEM_51, %abv_FENCE_48, %abv_RES_56, %PRIV_56, %DPC_56, %pc_written_26 = scf.if %465 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %466 = arith.constant 32 : i32
            %467 = arith.index_cast %460 : i5 to index
            %468 = arith.constant 32 : i32
            %469 = arith.index_cast %459 : i5 to index
            %X_read_27 = coredsl.state.read %abv_X_59[%469] : vector<32xi32>, index -> i32
            %470 = arith.extsi %458 : i12 to i32
            %471 = arith.xori %X_read_27, %470 : i32
            %abv_X_61 = coredsl.state.update %abv_X_59[%467], %471 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_61, %PC_63, %abv_MEM_50, %abv_FENCE_47, %abv_RES_55, %PRIV_55, %DPC_55, %461 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_60, %PC_64, %abv_MEM_51, %abv_FENCE_48, %abv_RES_56, %PRIV_56, %DPC_56, %pc_written_26 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb23(%472: i12, %473: i5, %474: i5, %abv_X_62: vector<32xi32>, %PC_65: i32, %abv_MEM_52: vector<4294967296xi8>, %abv_FENCE_49: vector<8xi32>, %abv_RES_57: vector<8xi8>, %PRIV_57: i3, %DPC_57: i32):
          %475 = arith.constant false
          %476 = arith.constant 32 : i32
          %477 = arith.constant false
          %478 = arith.constant 0 : i5
          %479 = arith.cmpi ne, %474, %478 : i5
          %abv_X_63, %PC_66, %abv_MEM_53, %abv_FENCE_50, %abv_RES_58, %PRIV_58, %DPC_58, %pc_written_27 = scf.if %479 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %480 = arith.constant 32 : i32
            %481 = arith.index_cast %474 : i5 to index
            %482 = arith.constant 32 : i32
            %483 = arith.index_cast %473 : i5 to index
            %X_read_28 = coredsl.state.read %abv_X_62[%483] : vector<32xi32>, index -> i32
            %484 = arith.extsi %472 : i12 to i32
            %485 = arith.ori %X_read_28, %484 : i32
            %abv_X_64 = coredsl.state.update %abv_X_62[%481], %485 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_64, %PC_65, %abv_MEM_52, %abv_FENCE_49, %abv_RES_57, %PRIV_57, %DPC_57, %475 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_63, %PC_66, %abv_MEM_53, %abv_FENCE_50, %abv_RES_58, %PRIV_58, %DPC_58, %pc_written_27 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ANDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
        ^bb24(%486: i12, %487: i5, %488: i5, %abv_X_65: vector<32xi32>, %PC_67: i32, %abv_MEM_54: vector<4294967296xi8>, %abv_FENCE_51: vector<8xi32>, %abv_RES_59: vector<8xi8>, %PRIV_59: i3, %DPC_59: i32):
          %489 = arith.constant false
          %490 = arith.constant 32 : i32
          %491 = arith.constant false
          %492 = arith.constant 0 : i5
          %493 = arith.cmpi ne, %488, %492 : i5
          %abv_X_66, %PC_68, %abv_MEM_55, %abv_FENCE_52, %abv_RES_60, %PRIV_60, %DPC_60, %pc_written_28 = scf.if %493 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %494 = arith.constant 32 : i32
            %495 = arith.index_cast %488 : i5 to index
            %496 = arith.constant 32 : i32
            %497 = arith.index_cast %487 : i5 to index
            %X_read_29 = coredsl.state.read %abv_X_65[%497] : vector<32xi32>, index -> i32
            %498 = arith.extsi %486 : i12 to i32
            %499 = arith.andi %X_read_29, %498 : i32
            %abv_X_67 = coredsl.state.update %abv_X_65[%495], %499 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_67, %PC_67, %abv_MEM_54, %abv_FENCE_51, %abv_RES_59, %PRIV_59, %DPC_59, %489 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_66, %PC_68, %abv_MEM_55, %abv_FENCE_52, %abv_RES_60, %PRIV_60, %DPC_60, %pc_written_28 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb25(%500: i5, %501: i5, %502: i5, %abv_X_68: vector<32xi32>, %PC_69: i32, %abv_MEM_56: vector<4294967296xi8>, %abv_FENCE_53: vector<8xi32>, %abv_RES_61: vector<8xi8>, %PRIV_61: i3, %DPC_61: i32):
          %503 = arith.constant false
          %504 = arith.constant 32 : i32
          %505 = arith.constant false
          %506 = arith.constant 0 : i5
          %507 = arith.cmpi ne, %502, %506 : i5
          %abv_X_69, %PC_70, %abv_MEM_57, %abv_FENCE_54, %abv_RES_62, %PRIV_62, %DPC_62, %pc_written_29 = scf.if %507 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %508 = arith.constant 32 : i32
            %509 = arith.index_cast %502 : i5 to index
            %510 = arith.constant 32 : i32
            %511 = arith.index_cast %501 : i5 to index
            %X_read_30 = coredsl.state.read %abv_X_68[%511] : vector<32xi32>, index -> i32
            %512 = arith.extui %500 : i5 to i32
            %513 = arith.shli %X_read_30, %512 : i32
            %abv_X_70 = coredsl.state.update %abv_X_68[%509], %513 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_70, %PC_69, %abv_MEM_56, %abv_FENCE_53, %abv_RES_61, %PRIV_61, %DPC_61, %503 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_69, %PC_70, %abv_MEM_57, %abv_FENCE_54, %abv_RES_62, %PRIV_62, %DPC_62, %pc_written_29 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb26(%514: i5, %515: i5, %516: i5, %abv_X_71: vector<32xi32>, %PC_71: i32, %abv_MEM_58: vector<4294967296xi8>, %abv_FENCE_55: vector<8xi32>, %abv_RES_63: vector<8xi8>, %PRIV_63: i3, %DPC_63: i32):
          %517 = arith.constant false
          %518 = arith.constant 32 : i32
          %519 = arith.constant false
          %520 = arith.constant 0 : i5
          %521 = arith.cmpi ne, %516, %520 : i5
          %abv_X_72, %PC_72, %abv_MEM_59, %abv_FENCE_56, %abv_RES_64, %PRIV_64, %DPC_64, %pc_written_30 = scf.if %521 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %522 = arith.constant 32 : i32
            %523 = arith.index_cast %516 : i5 to index
            %524 = arith.constant 32 : i32
            %525 = arith.index_cast %515 : i5 to index
            %X_read_31 = coredsl.state.read %abv_X_71[%525] : vector<32xi32>, index -> i32
            %526 = arith.extui %514 : i5 to i32
            %527 = arith.shrui %X_read_31, %526 : i32
            %abv_X_73 = coredsl.state.update %abv_X_71[%523], %527 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_73, %PC_71, %abv_MEM_58, %abv_FENCE_55, %abv_RES_63, %PRIV_63, %DPC_63, %517 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_72, %PC_72, %abv_MEM_59, %abv_FENCE_56, %abv_RES_64, %PRIV_64, %DPC_64, %pc_written_30 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRAI", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
        ^bb27(%528: i5, %529: i5, %530: i5, %abv_X_74: vector<32xi32>, %PC_73: i32, %abv_MEM_60: vector<4294967296xi8>, %abv_FENCE_57: vector<8xi32>, %abv_RES_65: vector<8xi8>, %PRIV_65: i3, %DPC_65: i32):
          %531 = arith.constant false
          %532 = arith.constant 32 : i32
          %533 = arith.constant false
          %534 = arith.constant 0 : i5
          %535 = arith.cmpi ne, %530, %534 : i5
          %abv_X_75, %PC_74, %abv_MEM_61, %abv_FENCE_58, %abv_RES_66, %PRIV_66, %DPC_66, %pc_written_31 = scf.if %535 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %536 = arith.constant 32 : i32
            %537 = arith.index_cast %530 : i5 to index
            %538 = arith.constant 32 : i32
            %539 = arith.index_cast %529 : i5 to index
            %540 = arith.constant 32 : i32
            %541 = arith.index_cast %529 : i5 to index
            %X_read_32 = coredsl.state.read %abv_X_74[%541] : vector<32xi32>, index -> i32
            %542 = arith.extui %528 : i5 to i32
            %543 = arith.shrsi %X_read_32, %542 : i32
            %abv_X_76 = coredsl.state.update %abv_X_74[%537], %543 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_76, %PC_73, %abv_MEM_60, %abv_FENCE_57, %abv_RES_65, %PRIV_65, %DPC_65, %531 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_75, %PC_74, %abv_MEM_61, %abv_FENCE_58, %abv_RES_66, %PRIV_66, %DPC_66, %pc_written_31 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ADD", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb28(%544: i5, %545: i5, %546: i5, %abv_X_77: vector<32xi32>, %PC_75: i32, %abv_MEM_62: vector<4294967296xi8>, %abv_FENCE_59: vector<8xi32>, %abv_RES_67: vector<8xi8>, %PRIV_67: i3, %DPC_67: i32):
          %547 = arith.constant false
          %548 = arith.constant 32 : i32
          %549 = arith.constant false
          %550 = arith.constant 0 : i5
          %551 = arith.cmpi ne, %546, %550 : i5
          %abv_X_78, %PC_76, %abv_MEM_63, %abv_FENCE_60, %abv_RES_68, %PRIV_68, %DPC_68, %pc_written_32 = scf.if %551 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %552 = arith.constant 32 : i32
            %553 = arith.index_cast %546 : i5 to index
            %554 = arith.constant 32 : i32
            %555 = arith.index_cast %545 : i5 to index
            %X_read_33 = coredsl.state.read %abv_X_77[%555] : vector<32xi32>, index -> i32
            %556 = arith.constant 32 : i32
            %557 = arith.index_cast %544 : i5 to index
            %X_read_34 = coredsl.state.read %abv_X_77[%557] : vector<32xi32>, index -> i32
            %558 = arith.addi %X_read_33, %X_read_34 : i32
            %abv_X_79 = coredsl.state.update %abv_X_77[%553], %558 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_79, %PC_75, %abv_MEM_62, %abv_FENCE_59, %abv_RES_67, %PRIV_67, %DPC_67, %547 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_78, %PC_76, %abv_MEM_63, %abv_FENCE_60, %abv_RES_68, %PRIV_68, %DPC_68, %pc_written_32 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SUB", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb29(%559: i5, %560: i5, %561: i5, %abv_X_80: vector<32xi32>, %PC_77: i32, %abv_MEM_64: vector<4294967296xi8>, %abv_FENCE_61: vector<8xi32>, %abv_RES_69: vector<8xi8>, %PRIV_69: i3, %DPC_69: i32):
          %562 = arith.constant false
          %563 = arith.constant 32 : i32
          %564 = arith.constant false
          %565 = arith.constant 0 : i5
          %566 = arith.cmpi ne, %561, %565 : i5
          %abv_X_81, %PC_78, %abv_MEM_65, %abv_FENCE_62, %abv_RES_70, %PRIV_70, %DPC_70, %pc_written_33 = scf.if %566 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %567 = arith.constant 32 : i32
            %568 = arith.index_cast %561 : i5 to index
            %569 = arith.constant 32 : i32
            %570 = arith.index_cast %560 : i5 to index
            %X_read_35 = coredsl.state.read %abv_X_80[%570] : vector<32xi32>, index -> i32
            %571 = arith.constant 32 : i32
            %572 = arith.index_cast %559 : i5 to index
            %X_read_36 = coredsl.state.read %abv_X_80[%572] : vector<32xi32>, index -> i32
            %573 = arith.subi %X_read_35, %X_read_36 : i32
            %abv_X_82 = coredsl.state.update %abv_X_80[%568], %573 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_82, %PC_77, %abv_MEM_64, %abv_FENCE_61, %abv_RES_69, %PRIV_69, %DPC_69, %562 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_81, %PC_78, %abv_MEM_65, %abv_FENCE_62, %abv_RES_70, %PRIV_70, %DPC_70, %pc_written_33 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb30(%574: i5, %575: i5, %576: i5, %abv_X_83: vector<32xi32>, %PC_79: i32, %abv_MEM_66: vector<4294967296xi8>, %abv_FENCE_63: vector<8xi32>, %abv_RES_71: vector<8xi8>, %PRIV_71: i3, %DPC_71: i32):
          %577 = arith.constant false
          %578 = arith.constant 32 : i32
          %579 = arith.constant false
          %580 = arith.constant 0 : i5
          %581 = arith.cmpi ne, %576, %580 : i5
          %abv_X_84, %PC_80, %abv_MEM_67, %abv_FENCE_64, %abv_RES_72, %PRIV_72, %DPC_72, %pc_written_34 = scf.if %581 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %582 = arith.constant 32 : i32
            %583 = arith.index_cast %576 : i5 to index
            %584 = arith.constant 32 : i32
            %585 = arith.index_cast %575 : i5 to index
            %X_read_37 = coredsl.state.read %abv_X_83[%585] : vector<32xi32>, index -> i32
            %586 = arith.constant 32 : i32
            %587 = arith.index_cast %574 : i5 to index
            %X_read_38 = coredsl.state.read %abv_X_83[%587] : vector<32xi32>, index -> i32
            %588 = arith.constant 32 : i32
            %589 = arith.constant true
            %590 = arith.extui %589 : i1 to i32
            %591 = arith.subi %588, %590 : i32
            %592 = arith.andi %X_read_38, %591 : i32
            %593 = arith.shli %X_read_37, %592 : i32
            %abv_X_85 = coredsl.state.update %abv_X_83[%583], %593 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_85, %PC_79, %abv_MEM_66, %abv_FENCE_63, %abv_RES_71, %PRIV_71, %DPC_71, %577 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_84, %PC_80, %abv_MEM_67, %abv_FENCE_64, %abv_RES_72, %PRIV_72, %DPC_72, %pc_written_34 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLT", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb31(%594: i5, %595: i5, %596: i5, %abv_X_86: vector<32xi32>, %PC_81: i32, %abv_MEM_68: vector<4294967296xi8>, %abv_FENCE_65: vector<8xi32>, %abv_RES_73: vector<8xi8>, %PRIV_73: i3, %DPC_73: i32):
          %597 = arith.constant false
          %598 = arith.constant 32 : i32
          %599 = arith.constant false
          %600 = arith.constant 0 : i5
          %601 = arith.cmpi ne, %596, %600 : i5
          %abv_X_87, %PC_82, %abv_MEM_69, %abv_FENCE_66, %abv_RES_74, %PRIV_74, %DPC_74, %pc_written_35 = scf.if %601 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %602 = arith.constant 32 : i32
            %603 = arith.index_cast %596 : i5 to index
            %604 = arith.constant 32 : i32
            %605 = arith.index_cast %595 : i5 to index
            %X_read_39 = coredsl.state.read %abv_X_86[%605] : vector<32xi32>, index -> i32
            %606 = arith.constant 32 : i32
            %607 = arith.index_cast %594 : i5 to index
            %X_read_40 = coredsl.state.read %abv_X_86[%607] : vector<32xi32>, index -> i32
            %608 = arith.cmpi slt, %X_read_39, %X_read_40 : i32
            %609 = arith.constant true
            %610 = arith.constant false
            %611 = arith.select %608, %609, %610 : i1
            %612 = arith.extui %611 : i1 to i32
            %abv_X_88 = coredsl.state.update %abv_X_86[%603], %612 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_88, %PC_81, %abv_MEM_68, %abv_FENCE_65, %abv_RES_73, %PRIV_73, %DPC_73, %597 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_87, %PC_82, %abv_MEM_69, %abv_FENCE_66, %abv_RES_74, %PRIV_74, %DPC_74, %pc_written_35 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SLTU", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb32(%613: i5, %614: i5, %615: i5, %abv_X_89: vector<32xi32>, %PC_83: i32, %abv_MEM_70: vector<4294967296xi8>, %abv_FENCE_67: vector<8xi32>, %abv_RES_75: vector<8xi8>, %PRIV_75: i3, %DPC_75: i32):
          %616 = arith.constant false
          %617 = arith.constant 32 : i32
          %618 = arith.constant false
          %619 = arith.constant 0 : i5
          %620 = arith.cmpi ne, %615, %619 : i5
          %abv_X_90, %PC_84, %abv_MEM_71, %abv_FENCE_68, %abv_RES_76, %PRIV_76, %DPC_76, %pc_written_36 = scf.if %620 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %621 = arith.constant 32 : i32
            %622 = arith.index_cast %615 : i5 to index
            %623 = arith.constant 32 : i32
            %624 = arith.index_cast %614 : i5 to index
            %X_read_41 = coredsl.state.read %abv_X_89[%624] : vector<32xi32>, index -> i32
            %625 = arith.constant 32 : i32
            %626 = arith.index_cast %613 : i5 to index
            %X_read_42 = coredsl.state.read %abv_X_89[%626] : vector<32xi32>, index -> i32
            %627 = arith.cmpi ult, %X_read_41, %X_read_42 : i32
            %628 = arith.constant true
            %629 = arith.constant false
            %630 = arith.select %627, %628, %629 : i1
            %631 = arith.extui %630 : i1 to i32
            %abv_X_91 = coredsl.state.update %abv_X_89[%622], %631 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_91, %PC_83, %abv_MEM_70, %abv_FENCE_67, %abv_RES_75, %PRIV_75, %DPC_75, %616 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_90, %PC_84, %abv_MEM_71, %abv_FENCE_68, %abv_RES_76, %PRIV_76, %DPC_76, %pc_written_36 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"XOR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb33(%632: i5, %633: i5, %634: i5, %abv_X_92: vector<32xi32>, %PC_85: i32, %abv_MEM_72: vector<4294967296xi8>, %abv_FENCE_69: vector<8xi32>, %abv_RES_77: vector<8xi8>, %PRIV_77: i3, %DPC_77: i32):
          %635 = arith.constant false
          %636 = arith.constant 32 : i32
          %637 = arith.constant false
          %638 = arith.constant 0 : i5
          %639 = arith.cmpi ne, %634, %638 : i5
          %abv_X_93, %PC_86, %abv_MEM_73, %abv_FENCE_70, %abv_RES_78, %PRIV_78, %DPC_78, %pc_written_37 = scf.if %639 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %640 = arith.constant 32 : i32
            %641 = arith.index_cast %634 : i5 to index
            %642 = arith.constant 32 : i32
            %643 = arith.index_cast %633 : i5 to index
            %X_read_43 = coredsl.state.read %abv_X_92[%643] : vector<32xi32>, index -> i32
            %644 = arith.constant 32 : i32
            %645 = arith.index_cast %632 : i5 to index
            %X_read_44 = coredsl.state.read %abv_X_92[%645] : vector<32xi32>, index -> i32
            %646 = arith.xori %X_read_43, %X_read_44 : i32
            %abv_X_94 = coredsl.state.update %abv_X_92[%641], %646 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_94, %PC_85, %abv_MEM_72, %abv_FENCE_69, %abv_RES_77, %PRIV_77, %DPC_77, %635 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_93, %PC_86, %abv_MEM_73, %abv_FENCE_70, %abv_RES_78, %PRIV_78, %DPC_78, %pc_written_37 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb34(%647: i5, %648: i5, %649: i5, %abv_X_95: vector<32xi32>, %PC_87: i32, %abv_MEM_74: vector<4294967296xi8>, %abv_FENCE_71: vector<8xi32>, %abv_RES_79: vector<8xi8>, %PRIV_79: i3, %DPC_79: i32):
          %650 = arith.constant false
          %651 = arith.constant 32 : i32
          %652 = arith.constant false
          %653 = arith.constant 0 : i5
          %654 = arith.cmpi ne, %649, %653 : i5
          %abv_X_96, %PC_88, %abv_MEM_75, %abv_FENCE_72, %abv_RES_80, %PRIV_80, %DPC_80, %pc_written_38 = scf.if %654 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %655 = arith.constant 32 : i32
            %656 = arith.index_cast %649 : i5 to index
            %657 = arith.constant 32 : i32
            %658 = arith.index_cast %648 : i5 to index
            %X_read_45 = coredsl.state.read %abv_X_95[%658] : vector<32xi32>, index -> i32
            %659 = arith.constant 32 : i32
            %660 = arith.index_cast %647 : i5 to index
            %X_read_46 = coredsl.state.read %abv_X_95[%660] : vector<32xi32>, index -> i32
            %661 = arith.constant 32 : i32
            %662 = arith.constant true
            %663 = arith.extui %662 : i1 to i32
            %664 = arith.subi %661, %663 : i32
            %665 = arith.andi %X_read_46, %664 : i32
            %666 = arith.shrui %X_read_45, %665 : i32
            %abv_X_97 = coredsl.state.update %abv_X_95[%656], %666 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_97, %PC_87, %abv_MEM_74, %abv_FENCE_71, %abv_RES_79, %PRIV_79, %DPC_79, %650 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_96, %PC_88, %abv_MEM_75, %abv_FENCE_72, %abv_RES_80, %PRIV_80, %DPC_80, %pc_written_38 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"SRA", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb35(%667: i5, %668: i5, %669: i5, %abv_X_98: vector<32xi32>, %PC_89: i32, %abv_MEM_76: vector<4294967296xi8>, %abv_FENCE_73: vector<8xi32>, %abv_RES_81: vector<8xi8>, %PRIV_81: i3, %DPC_81: i32):
          %670 = arith.constant false
          %671 = arith.constant 32 : i32
          %672 = arith.constant false
          %673 = arith.constant 0 : i5
          %674 = arith.cmpi ne, %669, %673 : i5
          %abv_X_99, %PC_90, %abv_MEM_77, %abv_FENCE_74, %abv_RES_82, %PRIV_82, %DPC_82, %pc_written_39 = scf.if %674 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %675 = arith.constant 32 : i32
            %676 = arith.index_cast %669 : i5 to index
            %677 = arith.constant 32 : i32
            %678 = arith.index_cast %668 : i5 to index
            %X_read_47 = coredsl.state.read %abv_X_98[%678] : vector<32xi32>, index -> i32
            %679 = arith.constant 32 : i32
            %680 = arith.index_cast %667 : i5 to index
            %X_read_48 = coredsl.state.read %abv_X_98[%680] : vector<32xi32>, index -> i32
            %681 = arith.constant 32 : i32
            %682 = arith.constant true
            %683 = arith.extui %682 : i1 to i32
            %684 = arith.subi %681, %683 : i32
            %685 = arith.andi %X_read_48, %684 : i32
            %686 = arith.shrsi %X_read_47, %685 : i32
            %abv_X_100 = coredsl.state.update %abv_X_98[%676], %686 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_100, %PC_89, %abv_MEM_76, %abv_FENCE_73, %abv_RES_81, %PRIV_81, %DPC_81, %670 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_99, %PC_90, %abv_MEM_77, %abv_FENCE_74, %abv_RES_82, %PRIV_82, %DPC_82, %pc_written_39 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"OR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb36(%687: i5, %688: i5, %689: i5, %abv_X_101: vector<32xi32>, %PC_91: i32, %abv_MEM_78: vector<4294967296xi8>, %abv_FENCE_75: vector<8xi32>, %abv_RES_83: vector<8xi8>, %PRIV_83: i3, %DPC_83: i32):
          %690 = arith.constant false
          %691 = arith.constant 32 : i32
          %692 = arith.constant false
          %693 = arith.constant 0 : i5
          %694 = arith.cmpi ne, %689, %693 : i5
          %abv_X_102, %PC_92, %abv_MEM_79, %abv_FENCE_76, %abv_RES_84, %PRIV_84, %DPC_84, %pc_written_40 = scf.if %694 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %695 = arith.constant 32 : i32
            %696 = arith.index_cast %689 : i5 to index
            %697 = arith.constant 32 : i32
            %698 = arith.index_cast %688 : i5 to index
            %X_read_49 = coredsl.state.read %abv_X_101[%698] : vector<32xi32>, index -> i32
            %699 = arith.constant 32 : i32
            %700 = arith.index_cast %687 : i5 to index
            %X_read_50 = coredsl.state.read %abv_X_101[%700] : vector<32xi32>, index -> i32
            %701 = arith.ori %X_read_49, %X_read_50 : i32
            %abv_X_103 = coredsl.state.update %abv_X_101[%696], %701 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_103, %PC_91, %abv_MEM_78, %abv_FENCE_75, %abv_RES_83, %PRIV_83, %DPC_83, %690 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_102, %PC_92, %abv_MEM_79, %abv_FENCE_76, %abv_RES_84, %PRIV_84, %DPC_84, %pc_written_40 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"AND", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
        ^bb37(%702: i5, %703: i5, %704: i5, %abv_X_104: vector<32xi32>, %PC_93: i32, %abv_MEM_80: vector<4294967296xi8>, %abv_FENCE_77: vector<8xi32>, %abv_RES_85: vector<8xi8>, %PRIV_85: i3, %DPC_85: i32):
          %705 = arith.constant false
          %706 = arith.constant 32 : i32
          %707 = arith.constant false
          %708 = arith.constant 0 : i5
          %709 = arith.cmpi ne, %704, %708 : i5
          %abv_X_105, %PC_94, %abv_MEM_81, %abv_FENCE_78, %abv_RES_86, %PRIV_86, %DPC_86, %pc_written_41 = scf.if %709 -> (vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1) {
            %710 = arith.constant 32 : i32
            %711 = arith.index_cast %704 : i5 to index
            %712 = arith.constant 32 : i32
            %713 = arith.index_cast %703 : i5 to index
            %X_read_51 = coredsl.state.read %abv_X_104[%713] : vector<32xi32>, index -> i32
            %714 = arith.constant 32 : i32
            %715 = arith.index_cast %702 : i5 to index
            %X_read_52 = coredsl.state.read %abv_X_104[%715] : vector<32xi32>, index -> i32
            %716 = arith.andi %X_read_51, %X_read_52 : i32
            %abv_X_106 = coredsl.state.update %abv_X_104[%711], %716 : vector<32xi32>, index, i32 -> vector<32xi32>
            scf.yield %abv_X_106, %PC_93, %abv_MEM_80, %abv_FENCE_77, %abv_RES_85, %PRIV_85, %DPC_85, %705 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
          }
          coredsl.exec_yield %abv_X_105, %PC_94, %abv_MEM_81, %abv_FENCE_78, %abv_RES_86, %PRIV_86, %DPC_86, %pc_written_41 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"FENCE", [], [#coredsl.encoding<"field", none, "fm", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "pred", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "succ", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 15 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{pred}, {succ} ({fm} , {name(rs1)}, {name(rd)})"> {
        ^bb38(%717: i4, %718: i4, %719: i4, %720: i5, %721: i5, %abv_X_107: vector<32xi32>, %PC_95: i32, %abv_MEM_82: vector<4294967296xi8>, %abv_FENCE_79: vector<8xi32>, %abv_RES_87: vector<8xi8>, %PRIV_87: i3, %DPC_87: i32):
          %722 = arith.constant false
          %723 = arith.constant 0 : i32
          %724 = arith.index_cast %723 : i32 to index
          %725 = comb.concat %718, %719 : i4, i4
          %726 = arith.extui %725 : i8 to i32
          %abv_FENCE_80 = coredsl.state.update %abv_FENCE_79[%724], %726 : vector<8xi32>, index, i32 -> vector<8xi32>
          coredsl.exec_yield %abv_X_107, %PC_95, %abv_MEM_82, %abv_FENCE_80, %abv_RES_87, %PRIV_87, %DPC_87, %722 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"ECALL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 0 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb39(%abv_X_108: vector<32xi32>, %PC_96: i32, %abv_MEM_83: vector<4294967296xi8>, %abv_FENCE_81: vector<8xi32>, %abv_RES_88: vector<8xi8>, %PRIV_88: i3, %DPC_88: i32):
          %727 = arith.constant false
          %728 = arith.constant false
          %729 = arith.extui %728 : i1 to i32
          %730 = arith.constant -5 : i4
          %731 = arith.extui %730 : i4 to i32
          %PC_read_18 = coredsl.state.read %PC_96 : i32 -> i32
          %DPC_89 = coredsl.state.update %DPC_88, %PC_read_18 : i32, i32 -> i32
          %732 = arith.constant -1 : i2
          %733 = arith.extui %732 : i2 to i3
          %PRIV_89 = coredsl.state.update %PRIV_88, %733 : i3, i3 -> i3
          %PC_97 = coredsl.state.update %PC_96, %731 : i32, i32 -> i32
          %734 = arith.constant true
          %735 = arith.constant false
          %736 = arith.index_cast %735 : i1 to index
          %737 = arith.trunci %729 : i32 to i8
          %abv_RES_89 = coredsl.state.update %abv_RES_88[%736], %737 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_108, %PC_97, %abv_MEM_83, %abv_FENCE_81, %abv_RES_89, %PRIV_89, %DPC_89, %734 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"EBREAK", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 1 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb40(%abv_X_109: vector<32xi32>, %PC_98: i32, %abv_MEM_84: vector<4294967296xi8>, %abv_FENCE_82: vector<8xi32>, %abv_RES_90: vector<8xi8>, %PRIV_90: i3, %DPC_90: i32):
          %738 = arith.constant false
          %739 = arith.constant false
          %740 = arith.extui %739 : i1 to i32
          %741 = arith.constant 3 : i32
          %PC_read_19 = coredsl.state.read %PC_98 : i32 -> i32
          %DPC_91 = coredsl.state.update %DPC_90, %PC_read_19 : i32, i32 -> i32
          %742 = arith.constant -1 : i2
          %743 = arith.extui %742 : i2 to i3
          %PRIV_91 = coredsl.state.update %PRIV_90, %743 : i3, i3 -> i3
          %PC_99 = coredsl.state.update %PC_98, %741 : i32, i32 -> i32
          %744 = arith.constant true
          %745 = arith.constant false
          %746 = arith.index_cast %745 : i1 to index
          %747 = arith.trunci %740 : i32 to i8
          %abv_RES_91 = coredsl.state.update %abv_RES_90[%746], %747 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_109, %PC_99, %abv_MEM_84, %abv_FENCE_82, %abv_RES_91, %PRIV_91, %DPC_91, %744 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"MRET", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 24 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 2 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb41(%abv_X_110: vector<32xi32>, %PC_100: i32, %abv_MEM_85: vector<4294967296xi8>, %abv_FENCE_83: vector<8xi32>, %abv_RES_92: vector<8xi8>, %PRIV_92: i3, %DPC_92: i32):
          %748 = arith.constant false
          %749 = arith.constant -1 : i2
          %750 = arith.extui %749 : i2 to i32
          %DPC_read = coredsl.state.read %DPC_92 : i32 -> i32
          %PC_101 = coredsl.state.update %PC_100, %DPC_read : i32, i32 -> i32
          %751 = arith.constant true
          %752 = arith.trunci %750 : i32 to i3
          %PRIV_93 = coredsl.state.update %PRIV_92, %752 : i3, i3 -> i3
          coredsl.exec_yield %abv_X_110, %PC_101, %abv_MEM_85, %abv_FENCE_83, %abv_RES_92, %PRIV_93, %DPC_92, %751 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
        coredsl.exec_instruction<"WFI", [], [#coredsl.encoding<"value", 8 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 5 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
        ^bb42(%abv_X_111: vector<32xi32>, %PC_102: i32, %abv_MEM_86: vector<4294967296xi8>, %abv_FENCE_84: vector<8xi32>, %abv_RES_93: vector<8xi8>, %PRIV_94: i3, %DPC_93: i32):
          %753 = arith.constant false
          %754 = arith.constant true
          %755 = arith.extui %754 : i1 to i32
          %756 = arith.constant false
          %757 = arith.index_cast %756 : i1 to index
          %758 = arith.trunci %755 : i32 to i8
          %abv_RES_94 = coredsl.state.update %abv_RES_93[%757], %758 : vector<8xi8>, index, i8 -> vector<8xi8>
          coredsl.exec_yield %abv_X_111, %PC_102, %abv_MEM_86, %abv_FENCE_84, %abv_RES_94, %PRIV_94, %DPC_93, %753 : vector<32xi32>, i32, vector<4294967296xi8>, vector<8xi32>, vector<8xi8>, i3, i32, i1
        }
      }
    }
  }
}
