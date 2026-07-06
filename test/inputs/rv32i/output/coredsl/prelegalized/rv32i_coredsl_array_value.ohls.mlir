builtin.module {
  ohls.task @rv32i_cpu {
    %0 = ohls.interface @done : !ohls.io<data=i1,dir=out>
    %1 = ohls.interface @trap : !ohls.io<data=i1,dir=out>
    %X = ohls.scratchpad {depth = 32 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>
    %PC = ohls.scratchpad {depth = 1 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>
    %MEM = ohls.scratchpad {depth = 64 : i32, init = dense<[115, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]> : tensor<64xi8>} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>
    %FENCE = ohls.scratchpad {depth = 8 : i32} : !ohls.mem<name=FENCE,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>
    %RES = ohls.scratchpad {depth = 8 : i32} : !ohls.mem<name=RES,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>
    %PRIV = ohls.scratchpad {depth = 1 : i32, init = dense<3> : tensor<1xi3>} : !ohls.mem<name=PRIV,addr=i32,dataType=i3,kind=local,rd=1024,wr=1,lat=1>
    %DPC = ohls.scratchpad {depth = 1 : i32} : !ohls.mem<name=DPC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>
    %2 = ohls.untimed.loop iter_args() inputs(%X : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, %PC : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, %MEM : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, %FENCE : !ohls.mem<name=FENCE,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, %RES : !ohls.mem<name=RES,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, %PRIV : !ohls.mem<name=PRIV,addr=i32,dataType=i3,kind=local,rd=1024,wr=1,lat=1>, %DPC : !ohls.mem<name=DPC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>) successors(^bb0) -> (i1) attrs  {pipeline_enable = 1 : i32, pipeline_ii = 1 : i32, loop_header = "rv32i_fetch_decode_execute"} {
    ^bb1(%X_1: !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, %PC_1: !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, %MEM_1: !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, %FENCE_1: !ohls.mem<name=FENCE,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, %RES_1: !ohls.mem<name=RES,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, %PRIV_1: !ohls.mem<name=PRIV,addr=i32,dataType=i3,kind=local,rd=1024,wr=1,lat=1>, %DPC_1: !ohls.mem<name=DPC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>):
      %3 = arith.constant 0 : i32
      %4 = ohls.load %PC_1[%3] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32 -> i32
      %5 = arith.constant 60 : i32
      %6 = arith.cmpi ule, %4, %5 : i32
      %7 = arith.constant 3 : i32
      %8 = arith.andi %4, %7 : i32
      %9 = arith.constant 0 : i32
      %10 = arith.cmpi eq, %8, %9 : i32
      %11 = arith.andi %6, %10 : i1
      %12 = arith.constant 0 : i32
      %13 = arith.select %11, %4, %12 : i32
      %14 = arith.constant true
      %15 = arith.constant 0 : i32
      %16 = arith.select %14, %13, %15 : i32
      %17 = arith.constant 0 : i32
      %18 = arith.constant 0 : i32
      %19 = arith.addi %16, %18 : i32
      %20 = ohls.load %MEM_1[%19] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %21 = arith.extui %20 : i8 to i32
      %22 = arith.ori %17, %21 : i32
      %23 = arith.constant 1 : i32
      %24 = arith.addi %16, %23 : i32
      %25 = ohls.load %MEM_1[%24] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %26 = arith.extui %25 : i8 to i32
      %27 = arith.constant 8 : i32
      %28 = arith.shli %26, %27 : i32
      %29 = arith.ori %22, %28 : i32
      %30 = arith.constant 2 : i32
      %31 = arith.addi %16, %30 : i32
      %32 = ohls.load %MEM_1[%31] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %33 = arith.extui %32 : i8 to i32
      %34 = arith.constant 16 : i32
      %35 = arith.shli %33, %34 : i32
      %36 = arith.ori %29, %35 : i32
      %37 = arith.constant 3 : i32
      %38 = arith.addi %16, %37 : i32
      %39 = ohls.load %MEM_1[%38] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %40 = arith.extui %39 : i8 to i32
      %41 = arith.constant 24 : i32
      %42 = arith.shli %40, %41 : i32
      %43 = arith.ori %36, %42 : i32
      %LUI_match = coredsl.extract_match_any %43[0, 7) cases {55 => ["LUI"]} : i32
      %LUI_selected = arith.andi %11, %LUI_match : i1
      %44 = comb.extract %43 from 12 :  (i32) -> i20
      %45 = arith.constant 0 : i12
      %46 = comb.concat %44, %45 : i20, i12
      %47 = comb.extract %43 from 7 :  (i32) -> i5
      %AUIPC_match = coredsl.extract_match_any %43[0, 7) cases {23 => ["AUIPC"]} : i32
      %any_decode_match = arith.ori %LUI_match, %AUIPC_match : i1
      %AUIPC_selected = arith.andi %11, %AUIPC_match : i1
      %48 = comb.extract %43 from 12 :  (i32) -> i20
      %49 = arith.constant 0 : i12
      %50 = comb.concat %48, %49 : i20, i12
      %51 = comb.extract %43 from 7 :  (i32) -> i5
      %JAL_match = coredsl.extract_match_any %43[0, 7) cases {111 => ["JAL"]} : i32
      %any_decode_match_1 = arith.ori %any_decode_match, %JAL_match : i1
      %JAL_selected = arith.andi %11, %JAL_match : i1
      %52 = comb.extract %43 from 31 :  (i32) -> i1
      %53 = comb.extract %43 from 12 :  (i32) -> i8
      %54 = comb.extract %43 from 20 :  (i32) -> i1
      %55 = comb.extract %43 from 21 :  (i32) -> i10
      %56 = arith.constant false
      %57 = comb.concat %52, %53, %54, %55, %56 : i1, i8, i1, i10, i1
      %58 = comb.extract %43 from 7 :  (i32) -> i5
      %59 = coredsl.extract_match_any %43[0, 7) cases {103 => ["JALR"]} : i32
      %60 = coredsl.extract_match_any %43[12, 15) cases {0 => ["JALR"]} : i32
      %JALR_match = arith.andi %59, %60 : i1
      %any_decode_match_2 = arith.ori %any_decode_match_1, %JALR_match : i1
      %JALR_selected = arith.andi %11, %JALR_match : i1
      %61 = comb.extract %43 from 20 :  (i32) -> i12
      %62 = comb.extract %43 from 15 :  (i32) -> i5
      %63 = comb.extract %43 from 7 :  (i32) -> i5
      %64 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BEQ"]} : i32
      %65 = coredsl.extract_match_any %43[12, 15) cases {0 => ["BEQ"]} : i32
      %BEQ_match = arith.andi %64, %65 : i1
      %any_decode_match_3 = arith.ori %any_decode_match_2, %BEQ_match : i1
      %BEQ_selected = arith.andi %11, %BEQ_match : i1
      %66 = comb.extract %43 from 31 :  (i32) -> i1
      %67 = comb.extract %43 from 7 :  (i32) -> i1
      %68 = comb.extract %43 from 25 :  (i32) -> i6
      %69 = comb.extract %43 from 8 :  (i32) -> i4
      %70 = arith.constant false
      %71 = comb.concat %66, %67, %68, %69, %70 : i1, i1, i6, i4, i1
      %72 = comb.extract %43 from 20 :  (i32) -> i5
      %73 = comb.extract %43 from 15 :  (i32) -> i5
      %74 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BNE"]} : i32
      %75 = coredsl.extract_match_any %43[12, 15) cases {1 => ["BNE"]} : i32
      %BNE_match = arith.andi %74, %75 : i1
      %any_decode_match_4 = arith.ori %any_decode_match_3, %BNE_match : i1
      %BNE_selected = arith.andi %11, %BNE_match : i1
      %76 = comb.extract %43 from 31 :  (i32) -> i1
      %77 = comb.extract %43 from 7 :  (i32) -> i1
      %78 = comb.extract %43 from 25 :  (i32) -> i6
      %79 = comb.extract %43 from 8 :  (i32) -> i4
      %80 = arith.constant false
      %81 = comb.concat %76, %77, %78, %79, %80 : i1, i1, i6, i4, i1
      %82 = comb.extract %43 from 20 :  (i32) -> i5
      %83 = comb.extract %43 from 15 :  (i32) -> i5
      %84 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BLT"]} : i32
      %85 = coredsl.extract_match_any %43[12, 15) cases {4 => ["BLT"]} : i32
      %BLT_match = arith.andi %84, %85 : i1
      %any_decode_match_5 = arith.ori %any_decode_match_4, %BLT_match : i1
      %BLT_selected = arith.andi %11, %BLT_match : i1
      %86 = comb.extract %43 from 31 :  (i32) -> i1
      %87 = comb.extract %43 from 7 :  (i32) -> i1
      %88 = comb.extract %43 from 25 :  (i32) -> i6
      %89 = comb.extract %43 from 8 :  (i32) -> i4
      %90 = arith.constant false
      %91 = comb.concat %86, %87, %88, %89, %90 : i1, i1, i6, i4, i1
      %92 = comb.extract %43 from 20 :  (i32) -> i5
      %93 = comb.extract %43 from 15 :  (i32) -> i5
      %94 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BGE"]} : i32
      %95 = coredsl.extract_match_any %43[12, 15) cases {5 => ["BGE"]} : i32
      %BGE_match = arith.andi %94, %95 : i1
      %any_decode_match_6 = arith.ori %any_decode_match_5, %BGE_match : i1
      %BGE_selected = arith.andi %11, %BGE_match : i1
      %96 = comb.extract %43 from 31 :  (i32) -> i1
      %97 = comb.extract %43 from 7 :  (i32) -> i1
      %98 = comb.extract %43 from 25 :  (i32) -> i6
      %99 = comb.extract %43 from 8 :  (i32) -> i4
      %100 = arith.constant false
      %101 = comb.concat %96, %97, %98, %99, %100 : i1, i1, i6, i4, i1
      %102 = comb.extract %43 from 20 :  (i32) -> i5
      %103 = comb.extract %43 from 15 :  (i32) -> i5
      %104 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BLTU"]} : i32
      %105 = coredsl.extract_match_any %43[12, 15) cases {6 => ["BLTU"]} : i32
      %BLTU_match = arith.andi %104, %105 : i1
      %any_decode_match_7 = arith.ori %any_decode_match_6, %BLTU_match : i1
      %BLTU_selected = arith.andi %11, %BLTU_match : i1
      %106 = comb.extract %43 from 31 :  (i32) -> i1
      %107 = comb.extract %43 from 7 :  (i32) -> i1
      %108 = comb.extract %43 from 25 :  (i32) -> i6
      %109 = comb.extract %43 from 8 :  (i32) -> i4
      %110 = arith.constant false
      %111 = comb.concat %106, %107, %108, %109, %110 : i1, i1, i6, i4, i1
      %112 = comb.extract %43 from 20 :  (i32) -> i5
      %113 = comb.extract %43 from 15 :  (i32) -> i5
      %114 = coredsl.extract_match_any %43[0, 7) cases {99 => ["BGEU"]} : i32
      %115 = coredsl.extract_match_any %43[12, 15) cases {7 => ["BGEU"]} : i32
      %BGEU_match = arith.andi %114, %115 : i1
      %any_decode_match_8 = arith.ori %any_decode_match_7, %BGEU_match : i1
      %BGEU_selected = arith.andi %11, %BGEU_match : i1
      %116 = comb.extract %43 from 31 :  (i32) -> i1
      %117 = comb.extract %43 from 7 :  (i32) -> i1
      %118 = comb.extract %43 from 25 :  (i32) -> i6
      %119 = comb.extract %43 from 8 :  (i32) -> i4
      %120 = arith.constant false
      %121 = comb.concat %116, %117, %118, %119, %120 : i1, i1, i6, i4, i1
      %122 = comb.extract %43 from 20 :  (i32) -> i5
      %123 = comb.extract %43 from 15 :  (i32) -> i5
      %124 = coredsl.extract_match_any %43[0, 7) cases {3 => ["LB"]} : i32
      %125 = coredsl.extract_match_any %43[12, 15) cases {0 => ["LB"]} : i32
      %LB_match = arith.andi %124, %125 : i1
      %any_decode_match_9 = arith.ori %any_decode_match_8, %LB_match : i1
      %LB_selected = arith.andi %11, %LB_match : i1
      %126 = comb.extract %43 from 20 :  (i32) -> i12
      %127 = comb.extract %43 from 15 :  (i32) -> i5
      %128 = comb.extract %43 from 7 :  (i32) -> i5
      %129 = coredsl.extract_match_any %43[0, 7) cases {3 => ["LH"]} : i32
      %130 = coredsl.extract_match_any %43[12, 15) cases {1 => ["LH"]} : i32
      %LH_match = arith.andi %129, %130 : i1
      %any_decode_match_10 = arith.ori %any_decode_match_9, %LH_match : i1
      %LH_selected = arith.andi %11, %LH_match : i1
      %131 = comb.extract %43 from 20 :  (i32) -> i12
      %132 = comb.extract %43 from 15 :  (i32) -> i5
      %133 = comb.extract %43 from 7 :  (i32) -> i5
      %134 = coredsl.extract_match_any %43[0, 7) cases {3 => ["LW"]} : i32
      %135 = coredsl.extract_match_any %43[12, 15) cases {2 => ["LW"]} : i32
      %LW_match = arith.andi %134, %135 : i1
      %any_decode_match_11 = arith.ori %any_decode_match_10, %LW_match : i1
      %LW_selected = arith.andi %11, %LW_match : i1
      %136 = comb.extract %43 from 20 :  (i32) -> i12
      %137 = comb.extract %43 from 15 :  (i32) -> i5
      %138 = comb.extract %43 from 7 :  (i32) -> i5
      %139 = coredsl.extract_match_any %43[0, 7) cases {3 => ["LBU"]} : i32
      %140 = coredsl.extract_match_any %43[12, 15) cases {4 => ["LBU"]} : i32
      %LBU_match = arith.andi %139, %140 : i1
      %any_decode_match_12 = arith.ori %any_decode_match_11, %LBU_match : i1
      %LBU_selected = arith.andi %11, %LBU_match : i1
      %141 = comb.extract %43 from 20 :  (i32) -> i12
      %142 = comb.extract %43 from 15 :  (i32) -> i5
      %143 = comb.extract %43 from 7 :  (i32) -> i5
      %144 = coredsl.extract_match_any %43[0, 7) cases {3 => ["LHU"]} : i32
      %145 = coredsl.extract_match_any %43[12, 15) cases {5 => ["LHU"]} : i32
      %LHU_match = arith.andi %144, %145 : i1
      %any_decode_match_13 = arith.ori %any_decode_match_12, %LHU_match : i1
      %LHU_selected = arith.andi %11, %LHU_match : i1
      %146 = comb.extract %43 from 20 :  (i32) -> i12
      %147 = comb.extract %43 from 15 :  (i32) -> i5
      %148 = comb.extract %43 from 7 :  (i32) -> i5
      %149 = coredsl.extract_match_any %43[0, 7) cases {35 => ["SB"]} : i32
      %150 = coredsl.extract_match_any %43[12, 15) cases {0 => ["SB"]} : i32
      %SB_match = arith.andi %149, %150 : i1
      %any_decode_match_14 = arith.ori %any_decode_match_13, %SB_match : i1
      %SB_selected = arith.andi %11, %SB_match : i1
      %151 = comb.extract %43 from 25 :  (i32) -> i7
      %152 = comb.extract %43 from 7 :  (i32) -> i5
      %153 = comb.concat %151, %152 : i7, i5
      %154 = comb.extract %43 from 20 :  (i32) -> i5
      %155 = comb.extract %43 from 15 :  (i32) -> i5
      %156 = coredsl.extract_match_any %43[0, 7) cases {35 => ["SH"]} : i32
      %157 = coredsl.extract_match_any %43[12, 15) cases {1 => ["SH"]} : i32
      %SH_match = arith.andi %156, %157 : i1
      %any_decode_match_15 = arith.ori %any_decode_match_14, %SH_match : i1
      %SH_selected = arith.andi %11, %SH_match : i1
      %158 = comb.extract %43 from 25 :  (i32) -> i7
      %159 = comb.extract %43 from 7 :  (i32) -> i5
      %160 = comb.concat %158, %159 : i7, i5
      %161 = comb.extract %43 from 20 :  (i32) -> i5
      %162 = comb.extract %43 from 15 :  (i32) -> i5
      %163 = coredsl.extract_match_any %43[0, 7) cases {35 => ["SW"]} : i32
      %164 = coredsl.extract_match_any %43[12, 15) cases {2 => ["SW"]} : i32
      %SW_match = arith.andi %163, %164 : i1
      %any_decode_match_16 = arith.ori %any_decode_match_15, %SW_match : i1
      %SW_selected = arith.andi %11, %SW_match : i1
      %165 = comb.extract %43 from 25 :  (i32) -> i7
      %166 = comb.extract %43 from 7 :  (i32) -> i5
      %167 = comb.concat %165, %166 : i7, i5
      %168 = comb.extract %43 from 20 :  (i32) -> i5
      %169 = comb.extract %43 from 15 :  (i32) -> i5
      %170 = coredsl.extract_match_any %43[0, 7) cases {19 => ["ADDI"]} : i32
      %171 = coredsl.extract_match_any %43[12, 15) cases {0 => ["ADDI"]} : i32
      %ADDI_match = arith.andi %170, %171 : i1
      %any_decode_match_17 = arith.ori %any_decode_match_16, %ADDI_match : i1
      %ADDI_selected = arith.andi %11, %ADDI_match : i1
      %172 = comb.extract %43 from 20 :  (i32) -> i12
      %173 = comb.extract %43 from 15 :  (i32) -> i5
      %174 = comb.extract %43 from 7 :  (i32) -> i5
      %175 = coredsl.extract_match_any %43[0, 7) cases {19 => ["SLTI"]} : i32
      %176 = coredsl.extract_match_any %43[12, 15) cases {2 => ["SLTI"]} : i32
      %SLTI_match = arith.andi %175, %176 : i1
      %any_decode_match_18 = arith.ori %any_decode_match_17, %SLTI_match : i1
      %SLTI_selected = arith.andi %11, %SLTI_match : i1
      %177 = comb.extract %43 from 20 :  (i32) -> i12
      %178 = comb.extract %43 from 15 :  (i32) -> i5
      %179 = comb.extract %43 from 7 :  (i32) -> i5
      %180 = coredsl.extract_match_any %43[0, 7) cases {19 => ["SLTIU"]} : i32
      %181 = coredsl.extract_match_any %43[12, 15) cases {3 => ["SLTIU"]} : i32
      %SLTIU_match = arith.andi %180, %181 : i1
      %any_decode_match_19 = arith.ori %any_decode_match_18, %SLTIU_match : i1
      %SLTIU_selected = arith.andi %11, %SLTIU_match : i1
      %182 = comb.extract %43 from 20 :  (i32) -> i12
      %183 = comb.extract %43 from 15 :  (i32) -> i5
      %184 = comb.extract %43 from 7 :  (i32) -> i5
      %185 = coredsl.extract_match_any %43[0, 7) cases {19 => ["XORI"]} : i32
      %186 = coredsl.extract_match_any %43[12, 15) cases {4 => ["XORI"]} : i32
      %XORI_match = arith.andi %185, %186 : i1
      %any_decode_match_20 = arith.ori %any_decode_match_19, %XORI_match : i1
      %XORI_selected = arith.andi %11, %XORI_match : i1
      %187 = comb.extract %43 from 20 :  (i32) -> i12
      %188 = comb.extract %43 from 15 :  (i32) -> i5
      %189 = comb.extract %43 from 7 :  (i32) -> i5
      %190 = coredsl.extract_match_any %43[0, 7) cases {19 => ["ORI"]} : i32
      %191 = coredsl.extract_match_any %43[12, 15) cases {6 => ["ORI"]} : i32
      %ORI_match = arith.andi %190, %191 : i1
      %any_decode_match_21 = arith.ori %any_decode_match_20, %ORI_match : i1
      %ORI_selected = arith.andi %11, %ORI_match : i1
      %192 = comb.extract %43 from 20 :  (i32) -> i12
      %193 = comb.extract %43 from 15 :  (i32) -> i5
      %194 = comb.extract %43 from 7 :  (i32) -> i5
      %195 = coredsl.extract_match_any %43[0, 7) cases {19 => ["ANDI"]} : i32
      %196 = coredsl.extract_match_any %43[12, 15) cases {7 => ["ANDI"]} : i32
      %ANDI_match = arith.andi %195, %196 : i1
      %any_decode_match_22 = arith.ori %any_decode_match_21, %ANDI_match : i1
      %ANDI_selected = arith.andi %11, %ANDI_match : i1
      %197 = comb.extract %43 from 20 :  (i32) -> i12
      %198 = comb.extract %43 from 15 :  (i32) -> i5
      %199 = comb.extract %43 from 7 :  (i32) -> i5
      %200 = coredsl.extract_match_any %43[0, 7) cases {19 => ["SLLI"]} : i32
      %201 = coredsl.extract_match_any %43[12, 15) cases {1 => ["SLLI"]} : i32
      %202 = arith.andi %200, %201 : i1
      %203 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SLLI"]} : i32
      %SLLI_match = arith.andi %202, %203 : i1
      %any_decode_match_23 = arith.ori %any_decode_match_22, %SLLI_match : i1
      %SLLI_selected = arith.andi %11, %SLLI_match : i1
      %204 = comb.extract %43 from 20 :  (i32) -> i5
      %205 = comb.extract %43 from 15 :  (i32) -> i5
      %206 = comb.extract %43 from 7 :  (i32) -> i5
      %207 = coredsl.extract_match_any %43[0, 7) cases {19 => ["SRLI"]} : i32
      %208 = coredsl.extract_match_any %43[12, 15) cases {5 => ["SRLI"]} : i32
      %209 = arith.andi %207, %208 : i1
      %210 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SRLI"]} : i32
      %SRLI_match = arith.andi %209, %210 : i1
      %any_decode_match_24 = arith.ori %any_decode_match_23, %SRLI_match : i1
      %SRLI_selected = arith.andi %11, %SRLI_match : i1
      %211 = comb.extract %43 from 20 :  (i32) -> i5
      %212 = comb.extract %43 from 15 :  (i32) -> i5
      %213 = comb.extract %43 from 7 :  (i32) -> i5
      %214 = coredsl.extract_match_any %43[0, 7) cases {19 => ["SRAI"]} : i32
      %215 = coredsl.extract_match_any %43[12, 15) cases {5 => ["SRAI"]} : i32
      %216 = arith.andi %214, %215 : i1
      %217 = coredsl.extract_match_any %43[25, 32) cases {32 => ["SRAI"]} : i32
      %SRAI_match = arith.andi %216, %217 : i1
      %any_decode_match_25 = arith.ori %any_decode_match_24, %SRAI_match : i1
      %SRAI_selected = arith.andi %11, %SRAI_match : i1
      %218 = comb.extract %43 from 20 :  (i32) -> i5
      %219 = comb.extract %43 from 15 :  (i32) -> i5
      %220 = comb.extract %43 from 7 :  (i32) -> i5
      %221 = coredsl.extract_match_any %43[0, 7) cases {51 => ["ADD"]} : i32
      %222 = coredsl.extract_match_any %43[12, 15) cases {0 => ["ADD"]} : i32
      %223 = arith.andi %221, %222 : i1
      %224 = coredsl.extract_match_any %43[25, 32) cases {0 => ["ADD"]} : i32
      %ADD_match = arith.andi %223, %224 : i1
      %any_decode_match_26 = arith.ori %any_decode_match_25, %ADD_match : i1
      %ADD_selected = arith.andi %11, %ADD_match : i1
      %225 = comb.extract %43 from 20 :  (i32) -> i5
      %226 = comb.extract %43 from 15 :  (i32) -> i5
      %227 = comb.extract %43 from 7 :  (i32) -> i5
      %228 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SUB"]} : i32
      %229 = coredsl.extract_match_any %43[12, 15) cases {0 => ["SUB"]} : i32
      %230 = arith.andi %228, %229 : i1
      %231 = coredsl.extract_match_any %43[25, 32) cases {32 => ["SUB"]} : i32
      %SUB_match = arith.andi %230, %231 : i1
      %any_decode_match_27 = arith.ori %any_decode_match_26, %SUB_match : i1
      %SUB_selected = arith.andi %11, %SUB_match : i1
      %232 = comb.extract %43 from 20 :  (i32) -> i5
      %233 = comb.extract %43 from 15 :  (i32) -> i5
      %234 = comb.extract %43 from 7 :  (i32) -> i5
      %235 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SLL"]} : i32
      %236 = coredsl.extract_match_any %43[12, 15) cases {1 => ["SLL"]} : i32
      %237 = arith.andi %235, %236 : i1
      %238 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SLL"]} : i32
      %SLL_match = arith.andi %237, %238 : i1
      %any_decode_match_28 = arith.ori %any_decode_match_27, %SLL_match : i1
      %SLL_selected = arith.andi %11, %SLL_match : i1
      %239 = comb.extract %43 from 20 :  (i32) -> i5
      %240 = comb.extract %43 from 15 :  (i32) -> i5
      %241 = comb.extract %43 from 7 :  (i32) -> i5
      %242 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SLT"]} : i32
      %243 = coredsl.extract_match_any %43[12, 15) cases {2 => ["SLT"]} : i32
      %244 = arith.andi %242, %243 : i1
      %245 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SLT"]} : i32
      %SLT_match = arith.andi %244, %245 : i1
      %any_decode_match_29 = arith.ori %any_decode_match_28, %SLT_match : i1
      %SLT_selected = arith.andi %11, %SLT_match : i1
      %246 = comb.extract %43 from 20 :  (i32) -> i5
      %247 = comb.extract %43 from 15 :  (i32) -> i5
      %248 = comb.extract %43 from 7 :  (i32) -> i5
      %249 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SLTU"]} : i32
      %250 = coredsl.extract_match_any %43[12, 15) cases {3 => ["SLTU"]} : i32
      %251 = arith.andi %249, %250 : i1
      %252 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SLTU"]} : i32
      %SLTU_match = arith.andi %251, %252 : i1
      %any_decode_match_30 = arith.ori %any_decode_match_29, %SLTU_match : i1
      %SLTU_selected = arith.andi %11, %SLTU_match : i1
      %253 = comb.extract %43 from 20 :  (i32) -> i5
      %254 = comb.extract %43 from 15 :  (i32) -> i5
      %255 = comb.extract %43 from 7 :  (i32) -> i5
      %256 = coredsl.extract_match_any %43[0, 7) cases {51 => ["XOR"]} : i32
      %257 = coredsl.extract_match_any %43[12, 15) cases {4 => ["XOR"]} : i32
      %258 = arith.andi %256, %257 : i1
      %259 = coredsl.extract_match_any %43[25, 32) cases {0 => ["XOR"]} : i32
      %XOR_match = arith.andi %258, %259 : i1
      %any_decode_match_31 = arith.ori %any_decode_match_30, %XOR_match : i1
      %XOR_selected = arith.andi %11, %XOR_match : i1
      %260 = comb.extract %43 from 20 :  (i32) -> i5
      %261 = comb.extract %43 from 15 :  (i32) -> i5
      %262 = comb.extract %43 from 7 :  (i32) -> i5
      %263 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SRL"]} : i32
      %264 = coredsl.extract_match_any %43[12, 15) cases {5 => ["SRL"]} : i32
      %265 = arith.andi %263, %264 : i1
      %266 = coredsl.extract_match_any %43[25, 32) cases {0 => ["SRL"]} : i32
      %SRL_match = arith.andi %265, %266 : i1
      %any_decode_match_32 = arith.ori %any_decode_match_31, %SRL_match : i1
      %SRL_selected = arith.andi %11, %SRL_match : i1
      %267 = comb.extract %43 from 20 :  (i32) -> i5
      %268 = comb.extract %43 from 15 :  (i32) -> i5
      %269 = comb.extract %43 from 7 :  (i32) -> i5
      %270 = coredsl.extract_match_any %43[0, 7) cases {51 => ["SRA"]} : i32
      %271 = coredsl.extract_match_any %43[12, 15) cases {5 => ["SRA"]} : i32
      %272 = arith.andi %270, %271 : i1
      %273 = coredsl.extract_match_any %43[25, 32) cases {32 => ["SRA"]} : i32
      %SRA_match = arith.andi %272, %273 : i1
      %any_decode_match_33 = arith.ori %any_decode_match_32, %SRA_match : i1
      %SRA_selected = arith.andi %11, %SRA_match : i1
      %274 = comb.extract %43 from 20 :  (i32) -> i5
      %275 = comb.extract %43 from 15 :  (i32) -> i5
      %276 = comb.extract %43 from 7 :  (i32) -> i5
      %277 = coredsl.extract_match_any %43[0, 7) cases {51 => ["OR"]} : i32
      %278 = coredsl.extract_match_any %43[12, 15) cases {6 => ["OR"]} : i32
      %279 = arith.andi %277, %278 : i1
      %280 = coredsl.extract_match_any %43[25, 32) cases {0 => ["OR"]} : i32
      %OR_match = arith.andi %279, %280 : i1
      %any_decode_match_34 = arith.ori %any_decode_match_33, %OR_match : i1
      %OR_selected = arith.andi %11, %OR_match : i1
      %281 = comb.extract %43 from 20 :  (i32) -> i5
      %282 = comb.extract %43 from 15 :  (i32) -> i5
      %283 = comb.extract %43 from 7 :  (i32) -> i5
      %284 = coredsl.extract_match_any %43[0, 7) cases {51 => ["AND"]} : i32
      %285 = coredsl.extract_match_any %43[12, 15) cases {7 => ["AND"]} : i32
      %286 = arith.andi %284, %285 : i1
      %287 = coredsl.extract_match_any %43[25, 32) cases {0 => ["AND"]} : i32
      %AND_match = arith.andi %286, %287 : i1
      %any_decode_match_35 = arith.ori %any_decode_match_34, %AND_match : i1
      %AND_selected = arith.andi %11, %AND_match : i1
      %288 = comb.extract %43 from 20 :  (i32) -> i5
      %289 = comb.extract %43 from 15 :  (i32) -> i5
      %290 = comb.extract %43 from 7 :  (i32) -> i5
      %291 = coredsl.extract_match_any %43[0, 7) cases {15 => ["FENCE"]} : i32
      %292 = coredsl.extract_match_any %43[12, 15) cases {0 => ["FENCE"]} : i32
      %FENCE_match = arith.andi %291, %292 : i1
      %any_decode_match_36 = arith.ori %any_decode_match_35, %FENCE_match : i1
      %FENCE_selected = arith.andi %11, %FENCE_match : i1
      %293 = comb.extract %43 from 28 :  (i32) -> i4
      %294 = comb.extract %43 from 24 :  (i32) -> i4
      %295 = comb.extract %43 from 20 :  (i32) -> i4
      %296 = comb.extract %43 from 15 :  (i32) -> i5
      %297 = comb.extract %43 from 7 :  (i32) -> i5
      %ECALL_match = coredsl.extract_match_any %43[0, 32) cases {115 => ["ECALL"]} : i32
      %any_decode_match_37 = arith.ori %any_decode_match_36, %ECALL_match : i1
      %ECALL_selected = arith.andi %11, %ECALL_match : i1
      %EBREAK_match = coredsl.extract_match_any %43[0, 32) cases {1048691 => ["EBREAK"]} : i32
      %any_decode_match_38 = arith.ori %any_decode_match_37, %EBREAK_match : i1
      %EBREAK_selected = arith.andi %11, %EBREAK_match : i1
      %MRET_match = coredsl.extract_match_any %43[0, 32) cases {807403635 => ["MRET"]} : i32
      %any_decode_match_39 = arith.ori %any_decode_match_38, %MRET_match : i1
      %MRET_selected = arith.andi %11, %MRET_match : i1
      %WFI_match = coredsl.extract_match_any %43[0, 32) cases {273678451 => ["WFI"]} : i32
      %any_decode_match_40 = arith.ori %any_decode_match_39, %WFI_match : i1
      %WFI_selected = arith.andi %11, %WFI_match : i1
      %298 = arith.constant true
      %299 = arith.xori %any_decode_match_40, %298 : i1
      %decode_miss = arith.andi %11, %299 : i1
      %300 = arith.constant true
      %301 = arith.xori %11, %300 : i1
      %302 = arith.extui %47 : i5 to i32
      %303 = arith.constant 0 : i32
      %304 = arith.cmpi ne, %302, %303 : i32
      %305 = arith.andi %LUI_selected, %304 : i1
      ohls.store %X_1[%302], %46, %305 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %306 = arith.constant false
      %307 = arith.constant true
      %308 = arith.xori %306, %307 : i1
      %309 = arith.andi %LUI_selected, %308 : i1
      %310 = arith.constant 4 : i32
      %311 = arith.addi %4, %310 : i32
      %312 = arith.constant 0 : i32
      ohls.store %PC_1[%312], %311, %309 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %313 = arith.ori %301, %306 : i1
      %314 = arith.addi %4, %50 : i32
      %315 = arith.extui %51 : i5 to i32
      %316 = arith.constant 0 : i32
      %317 = arith.cmpi ne, %315, %316 : i32
      %318 = arith.andi %AUIPC_selected, %317 : i1
      ohls.store %X_1[%315], %314, %318 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %319 = arith.constant false
      %320 = arith.constant true
      %321 = arith.xori %319, %320 : i1
      %322 = arith.andi %AUIPC_selected, %321 : i1
      %323 = arith.constant 4 : i32
      %324 = arith.addi %4, %323 : i32
      %325 = arith.constant 0 : i32
      ohls.store %PC_1[%325], %324, %322 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %326 = arith.ori %313, %319 : i1
      %327 = arith.extui %57 : i21 to i32
      %328 = arith.constant 11 : i32
      %329 = arith.shli %327, %328 : i32
      %330 = arith.constant 11 : i32
      %331 = arith.shrsi %329, %330 : i32
      %332 = arith.addi %4, %331 : i32
      %333 = arith.constant 3 : i32
      %334 = arith.andi %332, %333 : i32
      %335 = arith.constant 0 : i32
      %336 = arith.cmpi ne, %334, %335 : i32
      %337 = arith.andi %JAL_selected, %336 : i1
      %338 = arith.constant true
      %339 = arith.xori %337, %338 : i1
      %340 = arith.andi %JAL_selected, %339 : i1
      %341 = arith.constant 4 : i32
      %342 = arith.addi %4, %341 : i32
      %343 = arith.extui %58 : i5 to i32
      %344 = arith.constant 0 : i32
      %345 = arith.cmpi ne, %343, %344 : i32
      %346 = arith.andi %340, %345 : i1
      ohls.store %X_1[%343], %342, %346 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %347 = arith.constant 0 : i32
      ohls.store %PC_1[%347], %332, %340 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %348 = arith.ori %326, %337 : i1
      %349 = arith.extui %62 : i5 to i32
      %350 = ohls.load %X_1[%349], %JALR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %351 = arith.extui %61 : i12 to i32
      %352 = arith.constant 20 : i32
      %353 = arith.shli %351, %352 : i32
      %354 = arith.constant 20 : i32
      %355 = arith.shrsi %353, %354 : i32
      %356 = arith.addi %350, %355 : i32
      %357 = arith.constant -2 : i32
      %358 = arith.andi %356, %357 : i32
      %359 = arith.constant 3 : i32
      %360 = arith.andi %358, %359 : i32
      %361 = arith.constant 0 : i32
      %362 = arith.cmpi ne, %360, %361 : i32
      %363 = arith.andi %JALR_selected, %362 : i1
      %364 = arith.constant true
      %365 = arith.xori %363, %364 : i1
      %366 = arith.andi %JALR_selected, %365 : i1
      %367 = arith.constant 4 : i32
      %368 = arith.addi %4, %367 : i32
      %369 = arith.extui %63 : i5 to i32
      %370 = arith.constant 0 : i32
      %371 = arith.cmpi ne, %369, %370 : i32
      %372 = arith.andi %366, %371 : i1
      ohls.store %X_1[%369], %368, %372 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %373 = arith.constant 0 : i32
      ohls.store %PC_1[%373], %358, %366 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %374 = arith.ori %348, %363 : i1
      %375 = arith.extui %73 : i5 to i32
      %376 = ohls.load %X_1[%375], %BEQ_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %377 = arith.extui %72 : i5 to i32
      %378 = ohls.load %X_1[%377], %BEQ_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %379 = arith.cmpi eq, %376, %378 : i32
      %380 = arith.extui %71 : i13 to i32
      %381 = arith.constant 19 : i32
      %382 = arith.shli %380, %381 : i32
      %383 = arith.constant 19 : i32
      %384 = arith.shrsi %382, %383 : i32
      %385 = arith.addi %4, %384 : i32
      %386 = arith.constant 3 : i32
      %387 = arith.andi %385, %386 : i32
      %388 = arith.constant 0 : i32
      %389 = arith.cmpi ne, %387, %388 : i32
      %390 = arith.andi %379, %389 : i1
      %391 = arith.andi %BEQ_selected, %390 : i1
      %392 = arith.constant 4 : i32
      %393 = arith.addi %4, %392 : i32
      %394 = arith.select %379, %385, %393 : i32
      %395 = arith.constant true
      %396 = arith.xori %391, %395 : i1
      %397 = arith.andi %BEQ_selected, %396 : i1
      %398 = arith.constant 0 : i32
      ohls.store %PC_1[%398], %394, %397 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %399 = arith.ori %374, %391 : i1
      %400 = arith.extui %83 : i5 to i32
      %401 = ohls.load %X_1[%400], %BNE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %402 = arith.extui %82 : i5 to i32
      %403 = ohls.load %X_1[%402], %BNE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %404 = arith.cmpi ne, %401, %403 : i32
      %405 = arith.extui %81 : i13 to i32
      %406 = arith.constant 19 : i32
      %407 = arith.shli %405, %406 : i32
      %408 = arith.constant 19 : i32
      %409 = arith.shrsi %407, %408 : i32
      %410 = arith.addi %4, %409 : i32
      %411 = arith.constant 3 : i32
      %412 = arith.andi %410, %411 : i32
      %413 = arith.constant 0 : i32
      %414 = arith.cmpi ne, %412, %413 : i32
      %415 = arith.andi %404, %414 : i1
      %416 = arith.andi %BNE_selected, %415 : i1
      %417 = arith.constant 4 : i32
      %418 = arith.addi %4, %417 : i32
      %419 = arith.select %404, %410, %418 : i32
      %420 = arith.constant true
      %421 = arith.xori %416, %420 : i1
      %422 = arith.andi %BNE_selected, %421 : i1
      %423 = arith.constant 0 : i32
      ohls.store %PC_1[%423], %419, %422 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %424 = arith.ori %399, %416 : i1
      %425 = arith.extui %93 : i5 to i32
      %426 = ohls.load %X_1[%425], %BLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %427 = arith.extui %92 : i5 to i32
      %428 = ohls.load %X_1[%427], %BLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %429 = arith.cmpi slt, %426, %428 : i32
      %430 = arith.extui %91 : i13 to i32
      %431 = arith.constant 19 : i32
      %432 = arith.shli %430, %431 : i32
      %433 = arith.constant 19 : i32
      %434 = arith.shrsi %432, %433 : i32
      %435 = arith.addi %4, %434 : i32
      %436 = arith.constant 3 : i32
      %437 = arith.andi %435, %436 : i32
      %438 = arith.constant 0 : i32
      %439 = arith.cmpi ne, %437, %438 : i32
      %440 = arith.andi %429, %439 : i1
      %441 = arith.andi %BLT_selected, %440 : i1
      %442 = arith.constant 4 : i32
      %443 = arith.addi %4, %442 : i32
      %444 = arith.select %429, %435, %443 : i32
      %445 = arith.constant true
      %446 = arith.xori %441, %445 : i1
      %447 = arith.andi %BLT_selected, %446 : i1
      %448 = arith.constant 0 : i32
      ohls.store %PC_1[%448], %444, %447 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %449 = arith.ori %424, %441 : i1
      %450 = arith.extui %103 : i5 to i32
      %451 = ohls.load %X_1[%450], %BGE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %452 = arith.extui %102 : i5 to i32
      %453 = ohls.load %X_1[%452], %BGE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %454 = arith.cmpi sge, %451, %453 : i32
      %455 = arith.extui %101 : i13 to i32
      %456 = arith.constant 19 : i32
      %457 = arith.shli %455, %456 : i32
      %458 = arith.constant 19 : i32
      %459 = arith.shrsi %457, %458 : i32
      %460 = arith.addi %4, %459 : i32
      %461 = arith.constant 3 : i32
      %462 = arith.andi %460, %461 : i32
      %463 = arith.constant 0 : i32
      %464 = arith.cmpi ne, %462, %463 : i32
      %465 = arith.andi %454, %464 : i1
      %466 = arith.andi %BGE_selected, %465 : i1
      %467 = arith.constant 4 : i32
      %468 = arith.addi %4, %467 : i32
      %469 = arith.select %454, %460, %468 : i32
      %470 = arith.constant true
      %471 = arith.xori %466, %470 : i1
      %472 = arith.andi %BGE_selected, %471 : i1
      %473 = arith.constant 0 : i32
      ohls.store %PC_1[%473], %469, %472 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %474 = arith.ori %449, %466 : i1
      %475 = arith.extui %113 : i5 to i32
      %476 = ohls.load %X_1[%475], %BLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %477 = arith.extui %112 : i5 to i32
      %478 = ohls.load %X_1[%477], %BLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %479 = arith.cmpi ult, %476, %478 : i32
      %480 = arith.extui %111 : i13 to i32
      %481 = arith.constant 19 : i32
      %482 = arith.shli %480, %481 : i32
      %483 = arith.constant 19 : i32
      %484 = arith.shrsi %482, %483 : i32
      %485 = arith.addi %4, %484 : i32
      %486 = arith.constant 3 : i32
      %487 = arith.andi %485, %486 : i32
      %488 = arith.constant 0 : i32
      %489 = arith.cmpi ne, %487, %488 : i32
      %490 = arith.andi %479, %489 : i1
      %491 = arith.andi %BLTU_selected, %490 : i1
      %492 = arith.constant 4 : i32
      %493 = arith.addi %4, %492 : i32
      %494 = arith.select %479, %485, %493 : i32
      %495 = arith.constant true
      %496 = arith.xori %491, %495 : i1
      %497 = arith.andi %BLTU_selected, %496 : i1
      %498 = arith.constant 0 : i32
      ohls.store %PC_1[%498], %494, %497 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %499 = arith.ori %474, %491 : i1
      %500 = arith.extui %123 : i5 to i32
      %501 = ohls.load %X_1[%500], %BGEU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %502 = arith.extui %122 : i5 to i32
      %503 = ohls.load %X_1[%502], %BGEU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %504 = arith.cmpi uge, %501, %503 : i32
      %505 = arith.extui %121 : i13 to i32
      %506 = arith.constant 19 : i32
      %507 = arith.shli %505, %506 : i32
      %508 = arith.constant 19 : i32
      %509 = arith.shrsi %507, %508 : i32
      %510 = arith.addi %4, %509 : i32
      %511 = arith.constant 3 : i32
      %512 = arith.andi %510, %511 : i32
      %513 = arith.constant 0 : i32
      %514 = arith.cmpi ne, %512, %513 : i32
      %515 = arith.andi %504, %514 : i1
      %516 = arith.andi %BGEU_selected, %515 : i1
      %517 = arith.constant 4 : i32
      %518 = arith.addi %4, %517 : i32
      %519 = arith.select %504, %510, %518 : i32
      %520 = arith.constant true
      %521 = arith.xori %516, %520 : i1
      %522 = arith.andi %BGEU_selected, %521 : i1
      %523 = arith.constant 0 : i32
      ohls.store %PC_1[%523], %519, %522 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %524 = arith.ori %499, %516 : i1
      %525 = arith.extui %127 : i5 to i32
      %526 = ohls.load %X_1[%525], %LB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %527 = arith.extui %126 : i12 to i32
      %528 = arith.constant 20 : i32
      %529 = arith.shli %527, %528 : i32
      %530 = arith.constant 20 : i32
      %531 = arith.shrsi %529, %530 : i32
      %532 = arith.addi %526, %531 : i32
      %533 = arith.constant 63 : i32
      %534 = arith.cmpi ule, %532, %533 : i32
      %535 = arith.constant true
      %536 = arith.xori %534, %535 : i1
      %537 = arith.andi %LB_selected, %536 : i1
      %538 = arith.andi %LB_selected, %534 : i1
      %539 = arith.constant 0 : i32
      %540 = arith.select %534, %532, %539 : i32
      %541 = arith.constant 0 : i32
      %542 = arith.constant 0 : i32
      %543 = arith.addi %540, %542 : i32
      %544 = ohls.load %MEM_1[%543] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %545 = arith.extui %544 : i8 to i32
      %546 = arith.ori %541, %545 : i32
      %547 = arith.constant 24 : i32
      %548 = arith.shli %546, %547 : i32
      %549 = arith.constant 24 : i32
      %550 = arith.shrsi %548, %549 : i32
      %551 = arith.extui %128 : i5 to i32
      %552 = arith.constant 0 : i32
      %553 = arith.cmpi ne, %551, %552 : i32
      %554 = arith.andi %538, %553 : i1
      ohls.store %X_1[%551], %550, %554 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %555 = arith.constant true
      %556 = arith.xori %537, %555 : i1
      %557 = arith.andi %LB_selected, %556 : i1
      %558 = arith.constant 4 : i32
      %559 = arith.addi %4, %558 : i32
      %560 = arith.constant 0 : i32
      ohls.store %PC_1[%560], %559, %557 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %561 = arith.ori %524, %537 : i1
      %562 = arith.extui %132 : i5 to i32
      %563 = ohls.load %X_1[%562], %LH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %564 = arith.extui %131 : i12 to i32
      %565 = arith.constant 20 : i32
      %566 = arith.shli %564, %565 : i32
      %567 = arith.constant 20 : i32
      %568 = arith.shrsi %566, %567 : i32
      %569 = arith.addi %563, %568 : i32
      %570 = arith.constant 62 : i32
      %571 = arith.cmpi ule, %569, %570 : i32
      %572 = arith.constant true
      %573 = arith.xori %571, %572 : i1
      %574 = arith.andi %LH_selected, %573 : i1
      %575 = arith.andi %LH_selected, %571 : i1
      %576 = arith.constant 0 : i32
      %577 = arith.select %571, %569, %576 : i32
      %578 = arith.constant 0 : i32
      %579 = arith.constant 0 : i32
      %580 = arith.addi %577, %579 : i32
      %581 = ohls.load %MEM_1[%580] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %582 = arith.extui %581 : i8 to i32
      %583 = arith.ori %578, %582 : i32
      %584 = arith.constant 1 : i32
      %585 = arith.addi %577, %584 : i32
      %586 = ohls.load %MEM_1[%585] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %587 = arith.extui %586 : i8 to i32
      %588 = arith.constant 8 : i32
      %589 = arith.shli %587, %588 : i32
      %590 = arith.ori %583, %589 : i32
      %591 = arith.constant 16 : i32
      %592 = arith.shli %590, %591 : i32
      %593 = arith.constant 16 : i32
      %594 = arith.shrsi %592, %593 : i32
      %595 = arith.extui %133 : i5 to i32
      %596 = arith.constant 0 : i32
      %597 = arith.cmpi ne, %595, %596 : i32
      %598 = arith.andi %575, %597 : i1
      ohls.store %X_1[%595], %594, %598 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %599 = arith.constant true
      %600 = arith.xori %574, %599 : i1
      %601 = arith.andi %LH_selected, %600 : i1
      %602 = arith.constant 4 : i32
      %603 = arith.addi %4, %602 : i32
      %604 = arith.constant 0 : i32
      ohls.store %PC_1[%604], %603, %601 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %605 = arith.ori %561, %574 : i1
      %606 = arith.extui %137 : i5 to i32
      %607 = ohls.load %X_1[%606], %LW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %608 = arith.extui %136 : i12 to i32
      %609 = arith.constant 20 : i32
      %610 = arith.shli %608, %609 : i32
      %611 = arith.constant 20 : i32
      %612 = arith.shrsi %610, %611 : i32
      %613 = arith.addi %607, %612 : i32
      %614 = arith.constant 60 : i32
      %615 = arith.cmpi ule, %613, %614 : i32
      %616 = arith.constant true
      %617 = arith.xori %615, %616 : i1
      %618 = arith.andi %LW_selected, %617 : i1
      %619 = arith.andi %LW_selected, %615 : i1
      %620 = arith.constant 0 : i32
      %621 = arith.select %615, %613, %620 : i32
      %622 = arith.constant 0 : i32
      %623 = arith.constant 0 : i32
      %624 = arith.addi %621, %623 : i32
      %625 = ohls.load %MEM_1[%624] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %626 = arith.extui %625 : i8 to i32
      %627 = arith.ori %622, %626 : i32
      %628 = arith.constant 1 : i32
      %629 = arith.addi %621, %628 : i32
      %630 = ohls.load %MEM_1[%629] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %631 = arith.extui %630 : i8 to i32
      %632 = arith.constant 8 : i32
      %633 = arith.shli %631, %632 : i32
      %634 = arith.ori %627, %633 : i32
      %635 = arith.constant 2 : i32
      %636 = arith.addi %621, %635 : i32
      %637 = ohls.load %MEM_1[%636] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %638 = arith.extui %637 : i8 to i32
      %639 = arith.constant 16 : i32
      %640 = arith.shli %638, %639 : i32
      %641 = arith.ori %634, %640 : i32
      %642 = arith.constant 3 : i32
      %643 = arith.addi %621, %642 : i32
      %644 = ohls.load %MEM_1[%643] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %645 = arith.extui %644 : i8 to i32
      %646 = arith.constant 24 : i32
      %647 = arith.shli %645, %646 : i32
      %648 = arith.ori %641, %647 : i32
      %649 = arith.extui %138 : i5 to i32
      %650 = arith.constant 0 : i32
      %651 = arith.cmpi ne, %649, %650 : i32
      %652 = arith.andi %619, %651 : i1
      ohls.store %X_1[%649], %648, %652 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %653 = arith.constant true
      %654 = arith.xori %618, %653 : i1
      %655 = arith.andi %LW_selected, %654 : i1
      %656 = arith.constant 4 : i32
      %657 = arith.addi %4, %656 : i32
      %658 = arith.constant 0 : i32
      ohls.store %PC_1[%658], %657, %655 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %659 = arith.ori %605, %618 : i1
      %660 = arith.extui %142 : i5 to i32
      %661 = ohls.load %X_1[%660], %LBU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %662 = arith.extui %141 : i12 to i32
      %663 = arith.constant 20 : i32
      %664 = arith.shli %662, %663 : i32
      %665 = arith.constant 20 : i32
      %666 = arith.shrsi %664, %665 : i32
      %667 = arith.addi %661, %666 : i32
      %668 = arith.constant 63 : i32
      %669 = arith.cmpi ule, %667, %668 : i32
      %670 = arith.constant true
      %671 = arith.xori %669, %670 : i1
      %672 = arith.andi %LBU_selected, %671 : i1
      %673 = arith.andi %LBU_selected, %669 : i1
      %674 = arith.constant 0 : i32
      %675 = arith.select %669, %667, %674 : i32
      %676 = arith.constant 0 : i32
      %677 = arith.constant 0 : i32
      %678 = arith.addi %675, %677 : i32
      %679 = ohls.load %MEM_1[%678] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %680 = arith.extui %679 : i8 to i32
      %681 = arith.ori %676, %680 : i32
      %682 = arith.extui %143 : i5 to i32
      %683 = arith.constant 0 : i32
      %684 = arith.cmpi ne, %682, %683 : i32
      %685 = arith.andi %673, %684 : i1
      ohls.store %X_1[%682], %681, %685 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %686 = arith.constant true
      %687 = arith.xori %672, %686 : i1
      %688 = arith.andi %LBU_selected, %687 : i1
      %689 = arith.constant 4 : i32
      %690 = arith.addi %4, %689 : i32
      %691 = arith.constant 0 : i32
      ohls.store %PC_1[%691], %690, %688 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %692 = arith.ori %659, %672 : i1
      %693 = arith.extui %147 : i5 to i32
      %694 = ohls.load %X_1[%693], %LHU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %695 = arith.extui %146 : i12 to i32
      %696 = arith.constant 20 : i32
      %697 = arith.shli %695, %696 : i32
      %698 = arith.constant 20 : i32
      %699 = arith.shrsi %697, %698 : i32
      %700 = arith.addi %694, %699 : i32
      %701 = arith.constant 62 : i32
      %702 = arith.cmpi ule, %700, %701 : i32
      %703 = arith.constant true
      %704 = arith.xori %702, %703 : i1
      %705 = arith.andi %LHU_selected, %704 : i1
      %706 = arith.andi %LHU_selected, %702 : i1
      %707 = arith.constant 0 : i32
      %708 = arith.select %702, %700, %707 : i32
      %709 = arith.constant 0 : i32
      %710 = arith.constant 0 : i32
      %711 = arith.addi %708, %710 : i32
      %712 = ohls.load %MEM_1[%711] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %713 = arith.extui %712 : i8 to i32
      %714 = arith.ori %709, %713 : i32
      %715 = arith.constant 1 : i32
      %716 = arith.addi %708, %715 : i32
      %717 = ohls.load %MEM_1[%716] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %718 = arith.extui %717 : i8 to i32
      %719 = arith.constant 8 : i32
      %720 = arith.shli %718, %719 : i32
      %721 = arith.ori %714, %720 : i32
      %722 = arith.extui %148 : i5 to i32
      %723 = arith.constant 0 : i32
      %724 = arith.cmpi ne, %722, %723 : i32
      %725 = arith.andi %706, %724 : i1
      ohls.store %X_1[%722], %721, %725 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %726 = arith.constant true
      %727 = arith.xori %705, %726 : i1
      %728 = arith.andi %LHU_selected, %727 : i1
      %729 = arith.constant 4 : i32
      %730 = arith.addi %4, %729 : i32
      %731 = arith.constant 0 : i32
      ohls.store %PC_1[%731], %730, %728 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %732 = arith.ori %692, %705 : i1
      %733 = arith.extui %155 : i5 to i32
      %734 = ohls.load %X_1[%733], %SB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %735 = arith.extui %153 : i12 to i32
      %736 = arith.constant 20 : i32
      %737 = arith.shli %735, %736 : i32
      %738 = arith.constant 20 : i32
      %739 = arith.shrsi %737, %738 : i32
      %740 = arith.addi %734, %739 : i32
      %741 = arith.constant 63 : i32
      %742 = arith.cmpi ule, %740, %741 : i32
      %743 = arith.constant true
      %744 = arith.xori %742, %743 : i1
      %745 = arith.andi %SB_selected, %744 : i1
      %746 = arith.andi %SB_selected, %742 : i1
      %747 = arith.extui %154 : i5 to i32
      %748 = ohls.load %X_1[%747], %SB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %749 = arith.constant 0 : i32
      %750 = arith.select %742, %740, %749 : i32
      %751 = arith.constant 0 : i32
      %752 = arith.addi %750, %751 : i32
      %753 = arith.constant 255 : i32
      %754 = arith.andi %748, %753 : i32
      %755 = arith.trunci %754 : i32 to i8
      ohls.store %MEM_1[%752], %755, %746 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %756 = arith.constant true
      %757 = arith.xori %745, %756 : i1
      %758 = arith.andi %SB_selected, %757 : i1
      %759 = arith.constant 4 : i32
      %760 = arith.addi %4, %759 : i32
      %761 = arith.constant 0 : i32
      ohls.store %PC_1[%761], %760, %758 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %762 = arith.ori %732, %745 : i1
      %763 = arith.extui %162 : i5 to i32
      %764 = ohls.load %X_1[%763], %SH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %765 = arith.extui %160 : i12 to i32
      %766 = arith.constant 20 : i32
      %767 = arith.shli %765, %766 : i32
      %768 = arith.constant 20 : i32
      %769 = arith.shrsi %767, %768 : i32
      %770 = arith.addi %764, %769 : i32
      %771 = arith.constant 62 : i32
      %772 = arith.cmpi ule, %770, %771 : i32
      %773 = arith.constant true
      %774 = arith.xori %772, %773 : i1
      %775 = arith.andi %SH_selected, %774 : i1
      %776 = arith.andi %SH_selected, %772 : i1
      %777 = arith.extui %161 : i5 to i32
      %778 = ohls.load %X_1[%777], %SH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %779 = arith.constant 0 : i32
      %780 = arith.select %772, %770, %779 : i32
      %781 = arith.constant 0 : i32
      %782 = arith.addi %780, %781 : i32
      %783 = arith.constant 255 : i32
      %784 = arith.andi %778, %783 : i32
      %785 = arith.trunci %784 : i32 to i8
      ohls.store %MEM_1[%782], %785, %776 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %786 = arith.constant 1 : i32
      %787 = arith.addi %780, %786 : i32
      %788 = arith.constant 8 : i32
      %789 = arith.shrui %778, %788 : i32
      %790 = arith.constant 255 : i32
      %791 = arith.andi %789, %790 : i32
      %792 = arith.trunci %791 : i32 to i8
      ohls.store %MEM_1[%787], %792, %776 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %793 = arith.constant true
      %794 = arith.xori %775, %793 : i1
      %795 = arith.andi %SH_selected, %794 : i1
      %796 = arith.constant 4 : i32
      %797 = arith.addi %4, %796 : i32
      %798 = arith.constant 0 : i32
      ohls.store %PC_1[%798], %797, %795 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %799 = arith.ori %762, %775 : i1
      %800 = arith.extui %169 : i5 to i32
      %801 = ohls.load %X_1[%800], %SW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %802 = arith.extui %167 : i12 to i32
      %803 = arith.constant 20 : i32
      %804 = arith.shli %802, %803 : i32
      %805 = arith.constant 20 : i32
      %806 = arith.shrsi %804, %805 : i32
      %807 = arith.addi %801, %806 : i32
      %808 = arith.constant 60 : i32
      %809 = arith.cmpi ule, %807, %808 : i32
      %810 = arith.constant true
      %811 = arith.xori %809, %810 : i1
      %812 = arith.andi %SW_selected, %811 : i1
      %813 = arith.andi %SW_selected, %809 : i1
      %814 = arith.extui %168 : i5 to i32
      %815 = ohls.load %X_1[%814], %SW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %816 = arith.constant 0 : i32
      %817 = arith.select %809, %807, %816 : i32
      %818 = arith.constant 0 : i32
      %819 = arith.addi %817, %818 : i32
      %820 = arith.constant 255 : i32
      %821 = arith.andi %815, %820 : i32
      %822 = arith.trunci %821 : i32 to i8
      ohls.store %MEM_1[%819], %822, %813 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %823 = arith.constant 1 : i32
      %824 = arith.addi %817, %823 : i32
      %825 = arith.constant 8 : i32
      %826 = arith.shrui %815, %825 : i32
      %827 = arith.constant 255 : i32
      %828 = arith.andi %826, %827 : i32
      %829 = arith.trunci %828 : i32 to i8
      ohls.store %MEM_1[%824], %829, %813 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %830 = arith.constant 2 : i32
      %831 = arith.addi %817, %830 : i32
      %832 = arith.constant 16 : i32
      %833 = arith.shrui %815, %832 : i32
      %834 = arith.constant 255 : i32
      %835 = arith.andi %833, %834 : i32
      %836 = arith.trunci %835 : i32 to i8
      ohls.store %MEM_1[%831], %836, %813 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %837 = arith.constant 3 : i32
      %838 = arith.addi %817, %837 : i32
      %839 = arith.constant 24 : i32
      %840 = arith.shrui %815, %839 : i32
      %841 = arith.constant 255 : i32
      %842 = arith.andi %840, %841 : i32
      %843 = arith.trunci %842 : i32 to i8
      ohls.store %MEM_1[%838], %843, %813 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %844 = arith.constant true
      %845 = arith.xori %812, %844 : i1
      %846 = arith.andi %SW_selected, %845 : i1
      %847 = arith.constant 4 : i32
      %848 = arith.addi %4, %847 : i32
      %849 = arith.constant 0 : i32
      ohls.store %PC_1[%849], %848, %846 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %850 = arith.ori %799, %812 : i1
      %851 = arith.extui %173 : i5 to i32
      %852 = ohls.load %X_1[%851], %ADDI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %853 = arith.extui %172 : i12 to i32
      %854 = arith.constant 20 : i32
      %855 = arith.shli %853, %854 : i32
      %856 = arith.constant 20 : i32
      %857 = arith.shrsi %855, %856 : i32
      %858 = arith.addi %852, %857 : i32
      %859 = arith.extui %174 : i5 to i32
      %860 = arith.constant 0 : i32
      %861 = arith.cmpi ne, %859, %860 : i32
      %862 = arith.andi %ADDI_selected, %861 : i1
      ohls.store %X_1[%859], %858, %862 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %863 = arith.constant false
      %864 = arith.constant true
      %865 = arith.xori %863, %864 : i1
      %866 = arith.andi %ADDI_selected, %865 : i1
      %867 = arith.constant 4 : i32
      %868 = arith.addi %4, %867 : i32
      %869 = arith.constant 0 : i32
      ohls.store %PC_1[%869], %868, %866 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %870 = arith.ori %850, %863 : i1
      %871 = arith.extui %178 : i5 to i32
      %872 = ohls.load %X_1[%871], %SLTI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %873 = arith.extui %177 : i12 to i32
      %874 = arith.constant 20 : i32
      %875 = arith.shli %873, %874 : i32
      %876 = arith.constant 20 : i32
      %877 = arith.shrsi %875, %876 : i32
      %878 = arith.cmpi slt, %872, %877 : i32
      %879 = arith.extui %878 : i1 to i32
      %880 = arith.extui %179 : i5 to i32
      %881 = arith.constant 0 : i32
      %882 = arith.cmpi ne, %880, %881 : i32
      %883 = arith.andi %SLTI_selected, %882 : i1
      ohls.store %X_1[%880], %879, %883 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %884 = arith.constant false
      %885 = arith.constant true
      %886 = arith.xori %884, %885 : i1
      %887 = arith.andi %SLTI_selected, %886 : i1
      %888 = arith.constant 4 : i32
      %889 = arith.addi %4, %888 : i32
      %890 = arith.constant 0 : i32
      ohls.store %PC_1[%890], %889, %887 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %891 = arith.ori %870, %884 : i1
      %892 = arith.extui %183 : i5 to i32
      %893 = ohls.load %X_1[%892], %SLTIU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %894 = arith.extui %182 : i12 to i32
      %895 = arith.constant 20 : i32
      %896 = arith.shli %894, %895 : i32
      %897 = arith.constant 20 : i32
      %898 = arith.shrsi %896, %897 : i32
      %899 = arith.cmpi ult, %893, %898 : i32
      %900 = arith.extui %899 : i1 to i32
      %901 = arith.extui %184 : i5 to i32
      %902 = arith.constant 0 : i32
      %903 = arith.cmpi ne, %901, %902 : i32
      %904 = arith.andi %SLTIU_selected, %903 : i1
      ohls.store %X_1[%901], %900, %904 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %905 = arith.constant false
      %906 = arith.constant true
      %907 = arith.xori %905, %906 : i1
      %908 = arith.andi %SLTIU_selected, %907 : i1
      %909 = arith.constant 4 : i32
      %910 = arith.addi %4, %909 : i32
      %911 = arith.constant 0 : i32
      ohls.store %PC_1[%911], %910, %908 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %912 = arith.ori %891, %905 : i1
      %913 = arith.extui %188 : i5 to i32
      %914 = ohls.load %X_1[%913], %XORI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %915 = arith.extui %187 : i12 to i32
      %916 = arith.constant 20 : i32
      %917 = arith.shli %915, %916 : i32
      %918 = arith.constant 20 : i32
      %919 = arith.shrsi %917, %918 : i32
      %920 = arith.xori %914, %919 : i32
      %921 = arith.extui %189 : i5 to i32
      %922 = arith.constant 0 : i32
      %923 = arith.cmpi ne, %921, %922 : i32
      %924 = arith.andi %XORI_selected, %923 : i1
      ohls.store %X_1[%921], %920, %924 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %925 = arith.constant false
      %926 = arith.constant true
      %927 = arith.xori %925, %926 : i1
      %928 = arith.andi %XORI_selected, %927 : i1
      %929 = arith.constant 4 : i32
      %930 = arith.addi %4, %929 : i32
      %931 = arith.constant 0 : i32
      ohls.store %PC_1[%931], %930, %928 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %932 = arith.ori %912, %925 : i1
      %933 = arith.extui %193 : i5 to i32
      %934 = ohls.load %X_1[%933], %ORI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %935 = arith.extui %192 : i12 to i32
      %936 = arith.constant 20 : i32
      %937 = arith.shli %935, %936 : i32
      %938 = arith.constant 20 : i32
      %939 = arith.shrsi %937, %938 : i32
      %940 = arith.ori %934, %939 : i32
      %941 = arith.extui %194 : i5 to i32
      %942 = arith.constant 0 : i32
      %943 = arith.cmpi ne, %941, %942 : i32
      %944 = arith.andi %ORI_selected, %943 : i1
      ohls.store %X_1[%941], %940, %944 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %945 = arith.constant false
      %946 = arith.constant true
      %947 = arith.xori %945, %946 : i1
      %948 = arith.andi %ORI_selected, %947 : i1
      %949 = arith.constant 4 : i32
      %950 = arith.addi %4, %949 : i32
      %951 = arith.constant 0 : i32
      ohls.store %PC_1[%951], %950, %948 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %952 = arith.ori %932, %945 : i1
      %953 = arith.extui %198 : i5 to i32
      %954 = ohls.load %X_1[%953], %ANDI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %955 = arith.extui %197 : i12 to i32
      %956 = arith.constant 20 : i32
      %957 = arith.shli %955, %956 : i32
      %958 = arith.constant 20 : i32
      %959 = arith.shrsi %957, %958 : i32
      %960 = arith.andi %954, %959 : i32
      %961 = arith.extui %199 : i5 to i32
      %962 = arith.constant 0 : i32
      %963 = arith.cmpi ne, %961, %962 : i32
      %964 = arith.andi %ANDI_selected, %963 : i1
      ohls.store %X_1[%961], %960, %964 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %965 = arith.constant false
      %966 = arith.constant true
      %967 = arith.xori %965, %966 : i1
      %968 = arith.andi %ANDI_selected, %967 : i1
      %969 = arith.constant 4 : i32
      %970 = arith.addi %4, %969 : i32
      %971 = arith.constant 0 : i32
      ohls.store %PC_1[%971], %970, %968 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %972 = arith.ori %952, %965 : i1
      %973 = arith.extui %205 : i5 to i32
      %974 = ohls.load %X_1[%973], %SLLI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %975 = arith.extui %204 : i5 to i32
      %976 = arith.shli %974, %975 : i32
      %977 = arith.extui %206 : i5 to i32
      %978 = arith.constant 0 : i32
      %979 = arith.cmpi ne, %977, %978 : i32
      %980 = arith.andi %SLLI_selected, %979 : i1
      ohls.store %X_1[%977], %976, %980 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %981 = arith.constant false
      %982 = arith.constant true
      %983 = arith.xori %981, %982 : i1
      %984 = arith.andi %SLLI_selected, %983 : i1
      %985 = arith.constant 4 : i32
      %986 = arith.addi %4, %985 : i32
      %987 = arith.constant 0 : i32
      ohls.store %PC_1[%987], %986, %984 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %988 = arith.ori %972, %981 : i1
      %989 = arith.extui %212 : i5 to i32
      %990 = ohls.load %X_1[%989], %SRLI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %991 = arith.extui %211 : i5 to i32
      %992 = arith.shrui %990, %991 : i32
      %993 = arith.extui %213 : i5 to i32
      %994 = arith.constant 0 : i32
      %995 = arith.cmpi ne, %993, %994 : i32
      %996 = arith.andi %SRLI_selected, %995 : i1
      ohls.store %X_1[%993], %992, %996 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %997 = arith.constant false
      %998 = arith.constant true
      %999 = arith.xori %997, %998 : i1
      %1000 = arith.andi %SRLI_selected, %999 : i1
      %1001 = arith.constant 4 : i32
      %1002 = arith.addi %4, %1001 : i32
      %1003 = arith.constant 0 : i32
      ohls.store %PC_1[%1003], %1002, %1000 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1004 = arith.ori %988, %997 : i1
      %1005 = arith.extui %219 : i5 to i32
      %1006 = ohls.load %X_1[%1005], %SRAI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1007 = arith.extui %218 : i5 to i32
      %1008 = arith.shrsi %1006, %1007 : i32
      %1009 = arith.extui %220 : i5 to i32
      %1010 = arith.constant 0 : i32
      %1011 = arith.cmpi ne, %1009, %1010 : i32
      %1012 = arith.andi %SRAI_selected, %1011 : i1
      ohls.store %X_1[%1009], %1008, %1012 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1013 = arith.constant false
      %1014 = arith.constant true
      %1015 = arith.xori %1013, %1014 : i1
      %1016 = arith.andi %SRAI_selected, %1015 : i1
      %1017 = arith.constant 4 : i32
      %1018 = arith.addi %4, %1017 : i32
      %1019 = arith.constant 0 : i32
      ohls.store %PC_1[%1019], %1018, %1016 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1020 = arith.ori %1004, %1013 : i1
      %1021 = arith.extui %226 : i5 to i32
      %1022 = ohls.load %X_1[%1021], %ADD_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1023 = arith.extui %225 : i5 to i32
      %1024 = ohls.load %X_1[%1023], %ADD_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1025 = arith.constant 31 : i32
      %1026 = arith.andi %1024, %1025 : i32
      %1027 = arith.addi %1022, %1024 : i32
      %1028 = arith.extui %227 : i5 to i32
      %1029 = arith.constant 0 : i32
      %1030 = arith.cmpi ne, %1028, %1029 : i32
      %1031 = arith.andi %ADD_selected, %1030 : i1
      ohls.store %X_1[%1028], %1027, %1031 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1032 = arith.constant false
      %1033 = arith.constant true
      %1034 = arith.xori %1032, %1033 : i1
      %1035 = arith.andi %ADD_selected, %1034 : i1
      %1036 = arith.constant 4 : i32
      %1037 = arith.addi %4, %1036 : i32
      %1038 = arith.constant 0 : i32
      ohls.store %PC_1[%1038], %1037, %1035 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1039 = arith.ori %1020, %1032 : i1
      %1040 = arith.extui %233 : i5 to i32
      %1041 = ohls.load %X_1[%1040], %SUB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1042 = arith.extui %232 : i5 to i32
      %1043 = ohls.load %X_1[%1042], %SUB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1044 = arith.constant 31 : i32
      %1045 = arith.andi %1043, %1044 : i32
      %1046 = arith.subi %1041, %1043 : i32
      %1047 = arith.extui %234 : i5 to i32
      %1048 = arith.constant 0 : i32
      %1049 = arith.cmpi ne, %1047, %1048 : i32
      %1050 = arith.andi %SUB_selected, %1049 : i1
      ohls.store %X_1[%1047], %1046, %1050 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1051 = arith.constant false
      %1052 = arith.constant true
      %1053 = arith.xori %1051, %1052 : i1
      %1054 = arith.andi %SUB_selected, %1053 : i1
      %1055 = arith.constant 4 : i32
      %1056 = arith.addi %4, %1055 : i32
      %1057 = arith.constant 0 : i32
      ohls.store %PC_1[%1057], %1056, %1054 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1058 = arith.ori %1039, %1051 : i1
      %1059 = arith.extui %240 : i5 to i32
      %1060 = ohls.load %X_1[%1059], %SLL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1061 = arith.extui %239 : i5 to i32
      %1062 = ohls.load %X_1[%1061], %SLL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1063 = arith.constant 31 : i32
      %1064 = arith.andi %1062, %1063 : i32
      %1065 = arith.shli %1060, %1064 : i32
      %1066 = arith.extui %241 : i5 to i32
      %1067 = arith.constant 0 : i32
      %1068 = arith.cmpi ne, %1066, %1067 : i32
      %1069 = arith.andi %SLL_selected, %1068 : i1
      ohls.store %X_1[%1066], %1065, %1069 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1070 = arith.constant false
      %1071 = arith.constant true
      %1072 = arith.xori %1070, %1071 : i1
      %1073 = arith.andi %SLL_selected, %1072 : i1
      %1074 = arith.constant 4 : i32
      %1075 = arith.addi %4, %1074 : i32
      %1076 = arith.constant 0 : i32
      ohls.store %PC_1[%1076], %1075, %1073 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1077 = arith.ori %1058, %1070 : i1
      %1078 = arith.extui %247 : i5 to i32
      %1079 = ohls.load %X_1[%1078], %SLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1080 = arith.extui %246 : i5 to i32
      %1081 = ohls.load %X_1[%1080], %SLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1082 = arith.constant 31 : i32
      %1083 = arith.andi %1081, %1082 : i32
      %1084 = arith.cmpi slt, %1079, %1081 : i32
      %1085 = arith.extui %1084 : i1 to i32
      %1086 = arith.extui %248 : i5 to i32
      %1087 = arith.constant 0 : i32
      %1088 = arith.cmpi ne, %1086, %1087 : i32
      %1089 = arith.andi %SLT_selected, %1088 : i1
      ohls.store %X_1[%1086], %1085, %1089 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1090 = arith.constant false
      %1091 = arith.constant true
      %1092 = arith.xori %1090, %1091 : i1
      %1093 = arith.andi %SLT_selected, %1092 : i1
      %1094 = arith.constant 4 : i32
      %1095 = arith.addi %4, %1094 : i32
      %1096 = arith.constant 0 : i32
      ohls.store %PC_1[%1096], %1095, %1093 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1097 = arith.ori %1077, %1090 : i1
      %1098 = arith.extui %254 : i5 to i32
      %1099 = ohls.load %X_1[%1098], %SLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1100 = arith.extui %253 : i5 to i32
      %1101 = ohls.load %X_1[%1100], %SLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1102 = arith.constant 31 : i32
      %1103 = arith.andi %1101, %1102 : i32
      %1104 = arith.cmpi ult, %1099, %1101 : i32
      %1105 = arith.extui %1104 : i1 to i32
      %1106 = arith.extui %255 : i5 to i32
      %1107 = arith.constant 0 : i32
      %1108 = arith.cmpi ne, %1106, %1107 : i32
      %1109 = arith.andi %SLTU_selected, %1108 : i1
      ohls.store %X_1[%1106], %1105, %1109 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1110 = arith.constant false
      %1111 = arith.constant true
      %1112 = arith.xori %1110, %1111 : i1
      %1113 = arith.andi %SLTU_selected, %1112 : i1
      %1114 = arith.constant 4 : i32
      %1115 = arith.addi %4, %1114 : i32
      %1116 = arith.constant 0 : i32
      ohls.store %PC_1[%1116], %1115, %1113 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1117 = arith.ori %1097, %1110 : i1
      %1118 = arith.extui %261 : i5 to i32
      %1119 = ohls.load %X_1[%1118], %XOR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1120 = arith.extui %260 : i5 to i32
      %1121 = ohls.load %X_1[%1120], %XOR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1122 = arith.constant 31 : i32
      %1123 = arith.andi %1121, %1122 : i32
      %1124 = arith.xori %1119, %1121 : i32
      %1125 = arith.extui %262 : i5 to i32
      %1126 = arith.constant 0 : i32
      %1127 = arith.cmpi ne, %1125, %1126 : i32
      %1128 = arith.andi %XOR_selected, %1127 : i1
      ohls.store %X_1[%1125], %1124, %1128 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1129 = arith.constant false
      %1130 = arith.constant true
      %1131 = arith.xori %1129, %1130 : i1
      %1132 = arith.andi %XOR_selected, %1131 : i1
      %1133 = arith.constant 4 : i32
      %1134 = arith.addi %4, %1133 : i32
      %1135 = arith.constant 0 : i32
      ohls.store %PC_1[%1135], %1134, %1132 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1136 = arith.ori %1117, %1129 : i1
      %1137 = arith.extui %268 : i5 to i32
      %1138 = ohls.load %X_1[%1137], %SRL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1139 = arith.extui %267 : i5 to i32
      %1140 = ohls.load %X_1[%1139], %SRL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1141 = arith.constant 31 : i32
      %1142 = arith.andi %1140, %1141 : i32
      %1143 = arith.shrui %1138, %1142 : i32
      %1144 = arith.extui %269 : i5 to i32
      %1145 = arith.constant 0 : i32
      %1146 = arith.cmpi ne, %1144, %1145 : i32
      %1147 = arith.andi %SRL_selected, %1146 : i1
      ohls.store %X_1[%1144], %1143, %1147 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1148 = arith.constant false
      %1149 = arith.constant true
      %1150 = arith.xori %1148, %1149 : i1
      %1151 = arith.andi %SRL_selected, %1150 : i1
      %1152 = arith.constant 4 : i32
      %1153 = arith.addi %4, %1152 : i32
      %1154 = arith.constant 0 : i32
      ohls.store %PC_1[%1154], %1153, %1151 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1155 = arith.ori %1136, %1148 : i1
      %1156 = arith.extui %275 : i5 to i32
      %1157 = ohls.load %X_1[%1156], %SRA_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1158 = arith.extui %274 : i5 to i32
      %1159 = ohls.load %X_1[%1158], %SRA_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1160 = arith.constant 31 : i32
      %1161 = arith.andi %1159, %1160 : i32
      %1162 = arith.shrsi %1157, %1161 : i32
      %1163 = arith.extui %276 : i5 to i32
      %1164 = arith.constant 0 : i32
      %1165 = arith.cmpi ne, %1163, %1164 : i32
      %1166 = arith.andi %SRA_selected, %1165 : i1
      ohls.store %X_1[%1163], %1162, %1166 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1167 = arith.constant false
      %1168 = arith.constant true
      %1169 = arith.xori %1167, %1168 : i1
      %1170 = arith.andi %SRA_selected, %1169 : i1
      %1171 = arith.constant 4 : i32
      %1172 = arith.addi %4, %1171 : i32
      %1173 = arith.constant 0 : i32
      ohls.store %PC_1[%1173], %1172, %1170 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1174 = arith.ori %1155, %1167 : i1
      %1175 = arith.extui %282 : i5 to i32
      %1176 = ohls.load %X_1[%1175], %OR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1177 = arith.extui %281 : i5 to i32
      %1178 = ohls.load %X_1[%1177], %OR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1179 = arith.constant 31 : i32
      %1180 = arith.andi %1178, %1179 : i32
      %1181 = arith.ori %1176, %1178 : i32
      %1182 = arith.extui %283 : i5 to i32
      %1183 = arith.constant 0 : i32
      %1184 = arith.cmpi ne, %1182, %1183 : i32
      %1185 = arith.andi %OR_selected, %1184 : i1
      ohls.store %X_1[%1182], %1181, %1185 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1186 = arith.constant false
      %1187 = arith.constant true
      %1188 = arith.xori %1186, %1187 : i1
      %1189 = arith.andi %OR_selected, %1188 : i1
      %1190 = arith.constant 4 : i32
      %1191 = arith.addi %4, %1190 : i32
      %1192 = arith.constant 0 : i32
      ohls.store %PC_1[%1192], %1191, %1189 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1193 = arith.ori %1174, %1186 : i1
      %1194 = arith.extui %289 : i5 to i32
      %1195 = ohls.load %X_1[%1194], %AND_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1196 = arith.extui %288 : i5 to i32
      %1197 = ohls.load %X_1[%1196], %AND_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1198 = arith.constant 31 : i32
      %1199 = arith.andi %1197, %1198 : i32
      %1200 = arith.andi %1195, %1197 : i32
      %1201 = arith.extui %290 : i5 to i32
      %1202 = arith.constant 0 : i32
      %1203 = arith.cmpi ne, %1201, %1202 : i32
      %1204 = arith.andi %AND_selected, %1203 : i1
      ohls.store %X_1[%1201], %1200, %1204 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1205 = arith.constant false
      %1206 = arith.constant true
      %1207 = arith.xori %1205, %1206 : i1
      %1208 = arith.andi %AND_selected, %1207 : i1
      %1209 = arith.constant 4 : i32
      %1210 = arith.addi %4, %1209 : i32
      %1211 = arith.constant 0 : i32
      ohls.store %PC_1[%1211], %1210, %1208 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1212 = arith.ori %1193, %1205 : i1
      %1213 = arith.extui %294 : i4 to i32
      %1214 = arith.constant 4 : i32
      %1215 = arith.shli %1213, %1214 : i32
      %1216 = arith.extui %295 : i4 to i32
      %1217 = arith.ori %1215, %1216 : i32
      %1218 = arith.constant 0 : i32
      ohls.store %FENCE_1[%1218], %1217, %FENCE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=FENCE,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1219 = arith.constant false
      %1220 = arith.constant true
      %1221 = arith.xori %1219, %1220 : i1
      %1222 = arith.andi %FENCE_selected, %1221 : i1
      %1223 = arith.constant 4 : i32
      %1224 = arith.addi %4, %1223 : i32
      %1225 = arith.constant 0 : i32
      ohls.store %PC_1[%1225], %1224, %1222 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1226 = arith.ori %1212, %1219 : i1
      %1227 = arith.ori %1226, %ECALL_selected : i1
      %1228 = arith.ori %1227, %EBREAK_selected : i1
      %1229 = arith.ori %1228, %MRET_selected : i1
      %1230 = arith.constant false
      %1231 = arith.constant true
      %1232 = arith.xori %1230, %1231 : i1
      %1233 = arith.andi %WFI_selected, %1232 : i1
      %1234 = arith.constant 4 : i32
      %1235 = arith.addi %4, %1234 : i32
      %1236 = arith.constant 0 : i32
      ohls.store %PC_1[%1236], %1235, %1233 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1237 = arith.ori %1229, %1230 : i1
      %1238 = arith.ori %1237, %decode_miss : i1
      %1239 = arith.constant 0 : i32
      ohls.store %DPC_1[%1239], %4, %1238 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=DPC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1240 = arith.constant true
      %1241 = arith.xori %1238, %1240 : i1
      ohls.iter_yield%1241, %1238 : i1, i1
    }
  ^bb0:
    %1242 = arith.constant true
    ohls.output%0(%1242 : i1), %1(%2 : i1)
  }
}
