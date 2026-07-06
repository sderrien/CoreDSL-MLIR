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
      %14 = ohls.load %MEM_1[%13] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %15 = arith.extui %14 : i8 to i32
      %16 = arith.constant 1 : i32
      %17 = arith.addi %13, %16 : i32
      %18 = ohls.load %MEM_1[%17] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %19 = arith.extui %18 : i8 to i32
      %20 = arith.constant 8 : i32
      %21 = arith.shli %19, %20 : i32
      %22 = arith.ori %15, %21 : i32
      %23 = arith.constant 2 : i32
      %24 = arith.addi %13, %23 : i32
      %25 = ohls.load %MEM_1[%24] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %26 = arith.extui %25 : i8 to i32
      %27 = arith.constant 16 : i32
      %28 = arith.shli %26, %27 : i32
      %29 = arith.ori %22, %28 : i32
      %30 = arith.constant 3 : i32
      %31 = arith.addi %13, %30 : i32
      %32 = ohls.load %MEM_1[%31] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %33 = arith.extui %32 : i8 to i32
      %34 = arith.constant 24 : i32
      %35 = arith.shli %33, %34 : i32
      %36 = arith.ori %29, %35 : i32
      %LUI_match = comb.extract %36 from 0 :  (i32) -> i7
      %LUI_match_1 = arith.constant 55 : i7
      %LUI_match_2 = arith.cmpi eq, %LUI_match, %LUI_match_1 : i7
      %LUI_selected = arith.andi %11, %LUI_match_2 : i1
      %37 = comb.extract %36 from 12 :  (i32) -> i20
      %38 = arith.constant 0 : i12
      %39 = comb.concat %37, %38 : i20, i12
      %40 = comb.extract %36 from 7 :  (i32) -> i5
      %AUIPC_match = comb.extract %36 from 0 :  (i32) -> i7
      %AUIPC_match_1 = arith.constant 23 : i7
      %AUIPC_match_2 = arith.cmpi eq, %AUIPC_match, %AUIPC_match_1 : i7
      %AUIPC_selected = arith.andi %11, %AUIPC_match_2 : i1
      %41 = comb.extract %36 from 12 :  (i32) -> i20
      %42 = arith.constant 0 : i12
      %43 = comb.concat %41, %42 : i20, i12
      %44 = comb.extract %36 from 7 :  (i32) -> i5
      %JAL_match = comb.extract %36 from 0 :  (i32) -> i7
      %JAL_match_1 = arith.constant -17 : i7
      %JAL_match_2 = arith.cmpi eq, %JAL_match, %JAL_match_1 : i7
      %any_decode_match = comb.extract %36 from 0 :  (i32) -> i7
      %any_decode_match_1 = arith.constant 23 : i7
      %any_decode_match_2 = arith.cmpi eq, %any_decode_match, %any_decode_match_1 : i7
      %any_decode_match_3 = arith.constant 55 : i7
      %any_decode_match_4 = arith.cmpi eq, %any_decode_match, %any_decode_match_3 : i7
      %any_decode_match_5 = arith.ori %any_decode_match_2, %any_decode_match_4 : i1
      %any_decode_match_6 = arith.constant -17 : i7
      %any_decode_match_7 = arith.cmpi eq, %any_decode_match, %any_decode_match_6 : i7
      %any_decode_match_8 = arith.ori %any_decode_match_5, %any_decode_match_7 : i1
      %JAL_selected = arith.andi %11, %JAL_match_2 : i1
      %45 = comb.extract %36 from 31 :  (i32) -> i1
      %46 = comb.extract %36 from 12 :  (i32) -> i8
      %47 = comb.extract %36 from 20 :  (i32) -> i1
      %48 = comb.extract %36 from 21 :  (i32) -> i10
      %49 = arith.constant false
      %50 = comb.concat %45, %46, %47, %48, %49 : i1, i8, i1, i10, i1
      %51 = comb.extract %36 from 7 :  (i32) -> i5
      %52 = comb.extract %36 from 0 :  (i32) -> i7
      %53 = arith.constant -25 : i7
      %54 = arith.cmpi eq, %52, %53 : i7
      %55 = comb.extract %36 from 12 :  (i32) -> i3
      %56 = arith.constant 0 : i3
      %57 = arith.cmpi eq, %55, %56 : i3
      %JALR_match = arith.andi %54, %57 : i1
      %any_decode_match_9 = arith.ori %any_decode_match_8, %JALR_match : i1
      %JALR_selected = arith.andi %11, %JALR_match : i1
      %58 = comb.extract %36 from 20 :  (i32) -> i12
      %59 = comb.extract %36 from 15 :  (i32) -> i5
      %60 = comb.extract %36 from 7 :  (i32) -> i5
      %61 = comb.extract %36 from 0 :  (i32) -> i7
      %62 = arith.constant -29 : i7
      %63 = arith.cmpi eq, %61, %62 : i7
      %64 = comb.extract %36 from 12 :  (i32) -> i3
      %65 = arith.constant 0 : i3
      %66 = arith.cmpi eq, %64, %65 : i3
      %BEQ_match = arith.andi %63, %66 : i1
      %any_decode_match_10 = arith.ori %any_decode_match_9, %BEQ_match : i1
      %BEQ_selected = arith.andi %11, %BEQ_match : i1
      %67 = comb.extract %36 from 31 :  (i32) -> i1
      %68 = comb.extract %36 from 7 :  (i32) -> i1
      %69 = comb.extract %36 from 25 :  (i32) -> i6
      %70 = comb.extract %36 from 8 :  (i32) -> i4
      %71 = arith.constant false
      %72 = comb.concat %67, %68, %69, %70, %71 : i1, i1, i6, i4, i1
      %73 = comb.extract %36 from 20 :  (i32) -> i5
      %74 = comb.extract %36 from 15 :  (i32) -> i5
      %75 = comb.extract %36 from 0 :  (i32) -> i7
      %76 = arith.constant -29 : i7
      %77 = arith.cmpi eq, %75, %76 : i7
      %78 = comb.extract %36 from 12 :  (i32) -> i3
      %79 = arith.constant 1 : i3
      %80 = arith.cmpi eq, %78, %79 : i3
      %BNE_match = arith.andi %77, %80 : i1
      %any_decode_match_11 = arith.ori %any_decode_match_10, %BNE_match : i1
      %BNE_selected = arith.andi %11, %BNE_match : i1
      %81 = comb.extract %36 from 31 :  (i32) -> i1
      %82 = comb.extract %36 from 7 :  (i32) -> i1
      %83 = comb.extract %36 from 25 :  (i32) -> i6
      %84 = comb.extract %36 from 8 :  (i32) -> i4
      %85 = arith.constant false
      %86 = comb.concat %81, %82, %83, %84, %85 : i1, i1, i6, i4, i1
      %87 = comb.extract %36 from 20 :  (i32) -> i5
      %88 = comb.extract %36 from 15 :  (i32) -> i5
      %89 = comb.extract %36 from 0 :  (i32) -> i7
      %90 = arith.constant -29 : i7
      %91 = arith.cmpi eq, %89, %90 : i7
      %92 = comb.extract %36 from 12 :  (i32) -> i3
      %93 = arith.constant -4 : i3
      %94 = arith.cmpi eq, %92, %93 : i3
      %BLT_match = arith.andi %91, %94 : i1
      %any_decode_match_12 = arith.ori %any_decode_match_11, %BLT_match : i1
      %BLT_selected = arith.andi %11, %BLT_match : i1
      %95 = comb.extract %36 from 31 :  (i32) -> i1
      %96 = comb.extract %36 from 7 :  (i32) -> i1
      %97 = comb.extract %36 from 25 :  (i32) -> i6
      %98 = comb.extract %36 from 8 :  (i32) -> i4
      %99 = arith.constant false
      %100 = comb.concat %95, %96, %97, %98, %99 : i1, i1, i6, i4, i1
      %101 = comb.extract %36 from 20 :  (i32) -> i5
      %102 = comb.extract %36 from 15 :  (i32) -> i5
      %103 = comb.extract %36 from 0 :  (i32) -> i7
      %104 = arith.constant -29 : i7
      %105 = arith.cmpi eq, %103, %104 : i7
      %106 = comb.extract %36 from 12 :  (i32) -> i3
      %107 = arith.constant -3 : i3
      %108 = arith.cmpi eq, %106, %107 : i3
      %BGE_match = arith.andi %105, %108 : i1
      %any_decode_match_13 = arith.ori %any_decode_match_12, %BGE_match : i1
      %BGE_selected = arith.andi %11, %BGE_match : i1
      %109 = comb.extract %36 from 31 :  (i32) -> i1
      %110 = comb.extract %36 from 7 :  (i32) -> i1
      %111 = comb.extract %36 from 25 :  (i32) -> i6
      %112 = comb.extract %36 from 8 :  (i32) -> i4
      %113 = arith.constant false
      %114 = comb.concat %109, %110, %111, %112, %113 : i1, i1, i6, i4, i1
      %115 = comb.extract %36 from 20 :  (i32) -> i5
      %116 = comb.extract %36 from 15 :  (i32) -> i5
      %117 = comb.extract %36 from 0 :  (i32) -> i7
      %118 = arith.constant -29 : i7
      %119 = arith.cmpi eq, %117, %118 : i7
      %120 = comb.extract %36 from 12 :  (i32) -> i3
      %121 = arith.constant -2 : i3
      %122 = arith.cmpi eq, %120, %121 : i3
      %BLTU_match = arith.andi %119, %122 : i1
      %any_decode_match_14 = arith.ori %any_decode_match_13, %BLTU_match : i1
      %BLTU_selected = arith.andi %11, %BLTU_match : i1
      %123 = comb.extract %36 from 31 :  (i32) -> i1
      %124 = comb.extract %36 from 7 :  (i32) -> i1
      %125 = comb.extract %36 from 25 :  (i32) -> i6
      %126 = comb.extract %36 from 8 :  (i32) -> i4
      %127 = arith.constant false
      %128 = comb.concat %123, %124, %125, %126, %127 : i1, i1, i6, i4, i1
      %129 = comb.extract %36 from 20 :  (i32) -> i5
      %130 = comb.extract %36 from 15 :  (i32) -> i5
      %131 = comb.extract %36 from 0 :  (i32) -> i7
      %132 = arith.constant -29 : i7
      %133 = arith.cmpi eq, %131, %132 : i7
      %134 = comb.extract %36 from 12 :  (i32) -> i3
      %135 = arith.constant -1 : i3
      %136 = arith.cmpi eq, %134, %135 : i3
      %BGEU_match = arith.andi %133, %136 : i1
      %any_decode_match_15 = arith.ori %any_decode_match_14, %BGEU_match : i1
      %BGEU_selected = arith.andi %11, %BGEU_match : i1
      %137 = comb.extract %36 from 31 :  (i32) -> i1
      %138 = comb.extract %36 from 7 :  (i32) -> i1
      %139 = comb.extract %36 from 25 :  (i32) -> i6
      %140 = comb.extract %36 from 8 :  (i32) -> i4
      %141 = arith.constant false
      %142 = comb.concat %137, %138, %139, %140, %141 : i1, i1, i6, i4, i1
      %143 = comb.extract %36 from 20 :  (i32) -> i5
      %144 = comb.extract %36 from 15 :  (i32) -> i5
      %145 = comb.extract %36 from 0 :  (i32) -> i7
      %146 = arith.constant 3 : i7
      %147 = arith.cmpi eq, %145, %146 : i7
      %148 = comb.extract %36 from 12 :  (i32) -> i3
      %149 = arith.constant 0 : i3
      %150 = arith.cmpi eq, %148, %149 : i3
      %LB_match = arith.andi %147, %150 : i1
      %any_decode_match_16 = arith.ori %any_decode_match_15, %LB_match : i1
      %LB_selected = arith.andi %11, %LB_match : i1
      %151 = comb.extract %36 from 20 :  (i32) -> i12
      %152 = comb.extract %36 from 15 :  (i32) -> i5
      %153 = comb.extract %36 from 7 :  (i32) -> i5
      %154 = comb.extract %36 from 0 :  (i32) -> i7
      %155 = arith.constant 3 : i7
      %156 = arith.cmpi eq, %154, %155 : i7
      %157 = comb.extract %36 from 12 :  (i32) -> i3
      %158 = arith.constant 1 : i3
      %159 = arith.cmpi eq, %157, %158 : i3
      %LH_match = arith.andi %156, %159 : i1
      %any_decode_match_17 = arith.ori %any_decode_match_16, %LH_match : i1
      %LH_selected = arith.andi %11, %LH_match : i1
      %160 = comb.extract %36 from 20 :  (i32) -> i12
      %161 = comb.extract %36 from 15 :  (i32) -> i5
      %162 = comb.extract %36 from 7 :  (i32) -> i5
      %163 = comb.extract %36 from 0 :  (i32) -> i7
      %164 = arith.constant 3 : i7
      %165 = arith.cmpi eq, %163, %164 : i7
      %166 = comb.extract %36 from 12 :  (i32) -> i3
      %167 = arith.constant 2 : i3
      %168 = arith.cmpi eq, %166, %167 : i3
      %LW_match = arith.andi %165, %168 : i1
      %any_decode_match_18 = arith.ori %any_decode_match_17, %LW_match : i1
      %LW_selected = arith.andi %11, %LW_match : i1
      %169 = comb.extract %36 from 20 :  (i32) -> i12
      %170 = comb.extract %36 from 15 :  (i32) -> i5
      %171 = comb.extract %36 from 7 :  (i32) -> i5
      %172 = comb.extract %36 from 0 :  (i32) -> i7
      %173 = arith.constant 3 : i7
      %174 = arith.cmpi eq, %172, %173 : i7
      %175 = comb.extract %36 from 12 :  (i32) -> i3
      %176 = arith.constant -4 : i3
      %177 = arith.cmpi eq, %175, %176 : i3
      %LBU_match = arith.andi %174, %177 : i1
      %any_decode_match_19 = arith.ori %any_decode_match_18, %LBU_match : i1
      %LBU_selected = arith.andi %11, %LBU_match : i1
      %178 = comb.extract %36 from 20 :  (i32) -> i12
      %179 = comb.extract %36 from 15 :  (i32) -> i5
      %180 = comb.extract %36 from 7 :  (i32) -> i5
      %181 = comb.extract %36 from 0 :  (i32) -> i7
      %182 = arith.constant 3 : i7
      %183 = arith.cmpi eq, %181, %182 : i7
      %184 = comb.extract %36 from 12 :  (i32) -> i3
      %185 = arith.constant -3 : i3
      %186 = arith.cmpi eq, %184, %185 : i3
      %LHU_match = arith.andi %183, %186 : i1
      %any_decode_match_20 = arith.ori %any_decode_match_19, %LHU_match : i1
      %LHU_selected = arith.andi %11, %LHU_match : i1
      %187 = comb.extract %36 from 20 :  (i32) -> i12
      %188 = comb.extract %36 from 15 :  (i32) -> i5
      %189 = comb.extract %36 from 7 :  (i32) -> i5
      %190 = comb.extract %36 from 0 :  (i32) -> i7
      %191 = arith.constant 35 : i7
      %192 = arith.cmpi eq, %190, %191 : i7
      %193 = comb.extract %36 from 12 :  (i32) -> i3
      %194 = arith.constant 0 : i3
      %195 = arith.cmpi eq, %193, %194 : i3
      %SB_match = arith.andi %192, %195 : i1
      %any_decode_match_21 = arith.ori %any_decode_match_20, %SB_match : i1
      %SB_selected = arith.andi %11, %SB_match : i1
      %196 = comb.extract %36 from 25 :  (i32) -> i7
      %197 = comb.extract %36 from 7 :  (i32) -> i5
      %198 = comb.concat %196, %197 : i7, i5
      %199 = comb.extract %36 from 20 :  (i32) -> i5
      %200 = comb.extract %36 from 15 :  (i32) -> i5
      %201 = comb.extract %36 from 0 :  (i32) -> i7
      %202 = arith.constant 35 : i7
      %203 = arith.cmpi eq, %201, %202 : i7
      %204 = comb.extract %36 from 12 :  (i32) -> i3
      %205 = arith.constant 1 : i3
      %206 = arith.cmpi eq, %204, %205 : i3
      %SH_match = arith.andi %203, %206 : i1
      %any_decode_match_22 = arith.ori %any_decode_match_21, %SH_match : i1
      %SH_selected = arith.andi %11, %SH_match : i1
      %207 = comb.extract %36 from 25 :  (i32) -> i7
      %208 = comb.extract %36 from 7 :  (i32) -> i5
      %209 = comb.concat %207, %208 : i7, i5
      %210 = comb.extract %36 from 20 :  (i32) -> i5
      %211 = comb.extract %36 from 15 :  (i32) -> i5
      %212 = comb.extract %36 from 0 :  (i32) -> i7
      %213 = arith.constant 35 : i7
      %214 = arith.cmpi eq, %212, %213 : i7
      %215 = comb.extract %36 from 12 :  (i32) -> i3
      %216 = arith.constant 2 : i3
      %217 = arith.cmpi eq, %215, %216 : i3
      %SW_match = arith.andi %214, %217 : i1
      %any_decode_match_23 = arith.ori %any_decode_match_22, %SW_match : i1
      %SW_selected = arith.andi %11, %SW_match : i1
      %218 = comb.extract %36 from 25 :  (i32) -> i7
      %219 = comb.extract %36 from 7 :  (i32) -> i5
      %220 = comb.concat %218, %219 : i7, i5
      %221 = comb.extract %36 from 20 :  (i32) -> i5
      %222 = comb.extract %36 from 15 :  (i32) -> i5
      %223 = comb.extract %36 from 0 :  (i32) -> i7
      %224 = arith.constant 19 : i7
      %225 = arith.cmpi eq, %223, %224 : i7
      %226 = comb.extract %36 from 12 :  (i32) -> i3
      %227 = arith.constant 0 : i3
      %228 = arith.cmpi eq, %226, %227 : i3
      %ADDI_match = arith.andi %225, %228 : i1
      %any_decode_match_24 = arith.ori %any_decode_match_23, %ADDI_match : i1
      %ADDI_selected = arith.andi %11, %ADDI_match : i1
      %229 = comb.extract %36 from 20 :  (i32) -> i12
      %230 = comb.extract %36 from 15 :  (i32) -> i5
      %231 = comb.extract %36 from 7 :  (i32) -> i5
      %232 = comb.extract %36 from 0 :  (i32) -> i7
      %233 = arith.constant 19 : i7
      %234 = arith.cmpi eq, %232, %233 : i7
      %235 = comb.extract %36 from 12 :  (i32) -> i3
      %236 = arith.constant 2 : i3
      %237 = arith.cmpi eq, %235, %236 : i3
      %SLTI_match = arith.andi %234, %237 : i1
      %any_decode_match_25 = arith.ori %any_decode_match_24, %SLTI_match : i1
      %SLTI_selected = arith.andi %11, %SLTI_match : i1
      %238 = comb.extract %36 from 20 :  (i32) -> i12
      %239 = comb.extract %36 from 15 :  (i32) -> i5
      %240 = comb.extract %36 from 7 :  (i32) -> i5
      %241 = comb.extract %36 from 0 :  (i32) -> i7
      %242 = arith.constant 19 : i7
      %243 = arith.cmpi eq, %241, %242 : i7
      %244 = comb.extract %36 from 12 :  (i32) -> i3
      %245 = arith.constant 3 : i3
      %246 = arith.cmpi eq, %244, %245 : i3
      %SLTIU_match = arith.andi %243, %246 : i1
      %any_decode_match_26 = arith.ori %any_decode_match_25, %SLTIU_match : i1
      %SLTIU_selected = arith.andi %11, %SLTIU_match : i1
      %247 = comb.extract %36 from 20 :  (i32) -> i12
      %248 = comb.extract %36 from 15 :  (i32) -> i5
      %249 = comb.extract %36 from 7 :  (i32) -> i5
      %250 = comb.extract %36 from 0 :  (i32) -> i7
      %251 = arith.constant 19 : i7
      %252 = arith.cmpi eq, %250, %251 : i7
      %253 = comb.extract %36 from 12 :  (i32) -> i3
      %254 = arith.constant -4 : i3
      %255 = arith.cmpi eq, %253, %254 : i3
      %XORI_match = arith.andi %252, %255 : i1
      %any_decode_match_27 = arith.ori %any_decode_match_26, %XORI_match : i1
      %XORI_selected = arith.andi %11, %XORI_match : i1
      %256 = comb.extract %36 from 20 :  (i32) -> i12
      %257 = comb.extract %36 from 15 :  (i32) -> i5
      %258 = comb.extract %36 from 7 :  (i32) -> i5
      %259 = comb.extract %36 from 0 :  (i32) -> i7
      %260 = arith.constant 19 : i7
      %261 = arith.cmpi eq, %259, %260 : i7
      %262 = comb.extract %36 from 12 :  (i32) -> i3
      %263 = arith.constant -2 : i3
      %264 = arith.cmpi eq, %262, %263 : i3
      %ORI_match = arith.andi %261, %264 : i1
      %any_decode_match_28 = arith.ori %any_decode_match_27, %ORI_match : i1
      %ORI_selected = arith.andi %11, %ORI_match : i1
      %265 = comb.extract %36 from 20 :  (i32) -> i12
      %266 = comb.extract %36 from 15 :  (i32) -> i5
      %267 = comb.extract %36 from 7 :  (i32) -> i5
      %268 = comb.extract %36 from 0 :  (i32) -> i7
      %269 = arith.constant 19 : i7
      %270 = arith.cmpi eq, %268, %269 : i7
      %271 = comb.extract %36 from 12 :  (i32) -> i3
      %272 = arith.constant -1 : i3
      %273 = arith.cmpi eq, %271, %272 : i3
      %ANDI_match = arith.andi %270, %273 : i1
      %any_decode_match_29 = arith.ori %any_decode_match_28, %ANDI_match : i1
      %ANDI_selected = arith.andi %11, %ANDI_match : i1
      %274 = comb.extract %36 from 20 :  (i32) -> i12
      %275 = comb.extract %36 from 15 :  (i32) -> i5
      %276 = comb.extract %36 from 7 :  (i32) -> i5
      %277 = comb.extract %36 from 0 :  (i32) -> i7
      %278 = arith.constant 19 : i7
      %279 = arith.cmpi eq, %277, %278 : i7
      %280 = comb.extract %36 from 12 :  (i32) -> i3
      %281 = arith.constant 1 : i3
      %282 = arith.cmpi eq, %280, %281 : i3
      %283 = arith.andi %279, %282 : i1
      %284 = comb.extract %36 from 25 :  (i32) -> i7
      %285 = arith.constant 0 : i7
      %286 = arith.cmpi eq, %284, %285 : i7
      %SLLI_match = arith.andi %283, %286 : i1
      %any_decode_match_30 = arith.ori %any_decode_match_29, %SLLI_match : i1
      %SLLI_selected = arith.andi %11, %SLLI_match : i1
      %287 = comb.extract %36 from 20 :  (i32) -> i5
      %288 = comb.extract %36 from 15 :  (i32) -> i5
      %289 = comb.extract %36 from 7 :  (i32) -> i5
      %290 = comb.extract %36 from 0 :  (i32) -> i7
      %291 = arith.constant 19 : i7
      %292 = arith.cmpi eq, %290, %291 : i7
      %293 = comb.extract %36 from 12 :  (i32) -> i3
      %294 = arith.constant -3 : i3
      %295 = arith.cmpi eq, %293, %294 : i3
      %296 = arith.andi %292, %295 : i1
      %297 = comb.extract %36 from 25 :  (i32) -> i7
      %298 = arith.constant 0 : i7
      %299 = arith.cmpi eq, %297, %298 : i7
      %SRLI_match = arith.andi %296, %299 : i1
      %any_decode_match_31 = arith.ori %any_decode_match_30, %SRLI_match : i1
      %SRLI_selected = arith.andi %11, %SRLI_match : i1
      %300 = comb.extract %36 from 20 :  (i32) -> i5
      %301 = comb.extract %36 from 15 :  (i32) -> i5
      %302 = comb.extract %36 from 7 :  (i32) -> i5
      %303 = comb.extract %36 from 0 :  (i32) -> i7
      %304 = arith.constant 19 : i7
      %305 = arith.cmpi eq, %303, %304 : i7
      %306 = comb.extract %36 from 12 :  (i32) -> i3
      %307 = arith.constant -3 : i3
      %308 = arith.cmpi eq, %306, %307 : i3
      %309 = arith.andi %305, %308 : i1
      %310 = comb.extract %36 from 25 :  (i32) -> i7
      %311 = arith.constant 32 : i7
      %312 = arith.cmpi eq, %310, %311 : i7
      %SRAI_match = arith.andi %309, %312 : i1
      %any_decode_match_32 = arith.ori %any_decode_match_31, %SRAI_match : i1
      %SRAI_selected = arith.andi %11, %SRAI_match : i1
      %313 = comb.extract %36 from 20 :  (i32) -> i5
      %314 = comb.extract %36 from 15 :  (i32) -> i5
      %315 = comb.extract %36 from 7 :  (i32) -> i5
      %316 = comb.extract %36 from 0 :  (i32) -> i7
      %317 = arith.constant 51 : i7
      %318 = arith.cmpi eq, %316, %317 : i7
      %319 = comb.extract %36 from 12 :  (i32) -> i3
      %320 = arith.constant 0 : i3
      %321 = arith.cmpi eq, %319, %320 : i3
      %322 = arith.andi %318, %321 : i1
      %323 = comb.extract %36 from 25 :  (i32) -> i7
      %324 = arith.constant 0 : i7
      %325 = arith.cmpi eq, %323, %324 : i7
      %ADD_match = arith.andi %322, %325 : i1
      %any_decode_match_33 = arith.ori %any_decode_match_32, %ADD_match : i1
      %ADD_selected = arith.andi %11, %ADD_match : i1
      %326 = comb.extract %36 from 20 :  (i32) -> i5
      %327 = comb.extract %36 from 15 :  (i32) -> i5
      %328 = comb.extract %36 from 7 :  (i32) -> i5
      %329 = comb.extract %36 from 0 :  (i32) -> i7
      %330 = arith.constant 51 : i7
      %331 = arith.cmpi eq, %329, %330 : i7
      %332 = comb.extract %36 from 12 :  (i32) -> i3
      %333 = arith.constant 0 : i3
      %334 = arith.cmpi eq, %332, %333 : i3
      %335 = arith.andi %331, %334 : i1
      %336 = comb.extract %36 from 25 :  (i32) -> i7
      %337 = arith.constant 32 : i7
      %338 = arith.cmpi eq, %336, %337 : i7
      %SUB_match = arith.andi %335, %338 : i1
      %any_decode_match_34 = arith.ori %any_decode_match_33, %SUB_match : i1
      %SUB_selected = arith.andi %11, %SUB_match : i1
      %339 = comb.extract %36 from 20 :  (i32) -> i5
      %340 = comb.extract %36 from 15 :  (i32) -> i5
      %341 = comb.extract %36 from 7 :  (i32) -> i5
      %342 = comb.extract %36 from 0 :  (i32) -> i7
      %343 = arith.constant 51 : i7
      %344 = arith.cmpi eq, %342, %343 : i7
      %345 = comb.extract %36 from 12 :  (i32) -> i3
      %346 = arith.constant 1 : i3
      %347 = arith.cmpi eq, %345, %346 : i3
      %348 = arith.andi %344, %347 : i1
      %349 = comb.extract %36 from 25 :  (i32) -> i7
      %350 = arith.constant 0 : i7
      %351 = arith.cmpi eq, %349, %350 : i7
      %SLL_match = arith.andi %348, %351 : i1
      %any_decode_match_35 = arith.ori %any_decode_match_34, %SLL_match : i1
      %SLL_selected = arith.andi %11, %SLL_match : i1
      %352 = comb.extract %36 from 20 :  (i32) -> i5
      %353 = comb.extract %36 from 15 :  (i32) -> i5
      %354 = comb.extract %36 from 7 :  (i32) -> i5
      %355 = comb.extract %36 from 0 :  (i32) -> i7
      %356 = arith.constant 51 : i7
      %357 = arith.cmpi eq, %355, %356 : i7
      %358 = comb.extract %36 from 12 :  (i32) -> i3
      %359 = arith.constant 2 : i3
      %360 = arith.cmpi eq, %358, %359 : i3
      %361 = arith.andi %357, %360 : i1
      %362 = comb.extract %36 from 25 :  (i32) -> i7
      %363 = arith.constant 0 : i7
      %364 = arith.cmpi eq, %362, %363 : i7
      %SLT_match = arith.andi %361, %364 : i1
      %any_decode_match_36 = arith.ori %any_decode_match_35, %SLT_match : i1
      %SLT_selected = arith.andi %11, %SLT_match : i1
      %365 = comb.extract %36 from 20 :  (i32) -> i5
      %366 = comb.extract %36 from 15 :  (i32) -> i5
      %367 = comb.extract %36 from 7 :  (i32) -> i5
      %368 = comb.extract %36 from 0 :  (i32) -> i7
      %369 = arith.constant 51 : i7
      %370 = arith.cmpi eq, %368, %369 : i7
      %371 = comb.extract %36 from 12 :  (i32) -> i3
      %372 = arith.constant 3 : i3
      %373 = arith.cmpi eq, %371, %372 : i3
      %374 = arith.andi %370, %373 : i1
      %375 = comb.extract %36 from 25 :  (i32) -> i7
      %376 = arith.constant 0 : i7
      %377 = arith.cmpi eq, %375, %376 : i7
      %SLTU_match = arith.andi %374, %377 : i1
      %any_decode_match_37 = arith.ori %any_decode_match_36, %SLTU_match : i1
      %SLTU_selected = arith.andi %11, %SLTU_match : i1
      %378 = comb.extract %36 from 20 :  (i32) -> i5
      %379 = comb.extract %36 from 15 :  (i32) -> i5
      %380 = comb.extract %36 from 7 :  (i32) -> i5
      %381 = comb.extract %36 from 0 :  (i32) -> i7
      %382 = arith.constant 51 : i7
      %383 = arith.cmpi eq, %381, %382 : i7
      %384 = comb.extract %36 from 12 :  (i32) -> i3
      %385 = arith.constant -4 : i3
      %386 = arith.cmpi eq, %384, %385 : i3
      %387 = arith.andi %383, %386 : i1
      %388 = comb.extract %36 from 25 :  (i32) -> i7
      %389 = arith.constant 0 : i7
      %390 = arith.cmpi eq, %388, %389 : i7
      %XOR_match = arith.andi %387, %390 : i1
      %any_decode_match_38 = arith.ori %any_decode_match_37, %XOR_match : i1
      %XOR_selected = arith.andi %11, %XOR_match : i1
      %391 = comb.extract %36 from 20 :  (i32) -> i5
      %392 = comb.extract %36 from 15 :  (i32) -> i5
      %393 = comb.extract %36 from 7 :  (i32) -> i5
      %394 = comb.extract %36 from 0 :  (i32) -> i7
      %395 = arith.constant 51 : i7
      %396 = arith.cmpi eq, %394, %395 : i7
      %397 = comb.extract %36 from 12 :  (i32) -> i3
      %398 = arith.constant -3 : i3
      %399 = arith.cmpi eq, %397, %398 : i3
      %400 = arith.andi %396, %399 : i1
      %401 = comb.extract %36 from 25 :  (i32) -> i7
      %402 = arith.constant 0 : i7
      %403 = arith.cmpi eq, %401, %402 : i7
      %SRL_match = arith.andi %400, %403 : i1
      %any_decode_match_39 = arith.ori %any_decode_match_38, %SRL_match : i1
      %SRL_selected = arith.andi %11, %SRL_match : i1
      %404 = comb.extract %36 from 20 :  (i32) -> i5
      %405 = comb.extract %36 from 15 :  (i32) -> i5
      %406 = comb.extract %36 from 7 :  (i32) -> i5
      %407 = comb.extract %36 from 0 :  (i32) -> i7
      %408 = arith.constant 51 : i7
      %409 = arith.cmpi eq, %407, %408 : i7
      %410 = comb.extract %36 from 12 :  (i32) -> i3
      %411 = arith.constant -3 : i3
      %412 = arith.cmpi eq, %410, %411 : i3
      %413 = arith.andi %409, %412 : i1
      %414 = comb.extract %36 from 25 :  (i32) -> i7
      %415 = arith.constant 32 : i7
      %416 = arith.cmpi eq, %414, %415 : i7
      %SRA_match = arith.andi %413, %416 : i1
      %any_decode_match_40 = arith.ori %any_decode_match_39, %SRA_match : i1
      %SRA_selected = arith.andi %11, %SRA_match : i1
      %417 = comb.extract %36 from 20 :  (i32) -> i5
      %418 = comb.extract %36 from 15 :  (i32) -> i5
      %419 = comb.extract %36 from 7 :  (i32) -> i5
      %420 = comb.extract %36 from 0 :  (i32) -> i7
      %421 = arith.constant 51 : i7
      %422 = arith.cmpi eq, %420, %421 : i7
      %423 = comb.extract %36 from 12 :  (i32) -> i3
      %424 = arith.constant -2 : i3
      %425 = arith.cmpi eq, %423, %424 : i3
      %426 = arith.andi %422, %425 : i1
      %427 = comb.extract %36 from 25 :  (i32) -> i7
      %428 = arith.constant 0 : i7
      %429 = arith.cmpi eq, %427, %428 : i7
      %OR_match = arith.andi %426, %429 : i1
      %any_decode_match_41 = arith.ori %any_decode_match_40, %OR_match : i1
      %OR_selected = arith.andi %11, %OR_match : i1
      %430 = comb.extract %36 from 20 :  (i32) -> i5
      %431 = comb.extract %36 from 15 :  (i32) -> i5
      %432 = comb.extract %36 from 7 :  (i32) -> i5
      %433 = comb.extract %36 from 0 :  (i32) -> i7
      %434 = arith.constant 51 : i7
      %435 = arith.cmpi eq, %433, %434 : i7
      %436 = comb.extract %36 from 12 :  (i32) -> i3
      %437 = arith.constant -1 : i3
      %438 = arith.cmpi eq, %436, %437 : i3
      %439 = arith.andi %435, %438 : i1
      %440 = comb.extract %36 from 25 :  (i32) -> i7
      %441 = arith.constant 0 : i7
      %442 = arith.cmpi eq, %440, %441 : i7
      %AND_match = arith.andi %439, %442 : i1
      %any_decode_match_42 = arith.ori %any_decode_match_41, %AND_match : i1
      %AND_selected = arith.andi %11, %AND_match : i1
      %443 = comb.extract %36 from 20 :  (i32) -> i5
      %444 = comb.extract %36 from 15 :  (i32) -> i5
      %445 = comb.extract %36 from 7 :  (i32) -> i5
      %446 = comb.extract %36 from 0 :  (i32) -> i7
      %447 = arith.constant 15 : i7
      %448 = arith.cmpi eq, %446, %447 : i7
      %449 = comb.extract %36 from 12 :  (i32) -> i3
      %450 = arith.constant 0 : i3
      %451 = arith.cmpi eq, %449, %450 : i3
      %FENCE_match = arith.andi %448, %451 : i1
      %any_decode_match_43 = arith.ori %any_decode_match_42, %FENCE_match : i1
      %FENCE_selected = arith.andi %11, %FENCE_match : i1
      %452 = comb.extract %36 from 24 :  (i32) -> i4
      %453 = comb.extract %36 from 20 :  (i32) -> i4
      %ECALL_match = comb.extract %36 from 0 :  (i32) -> i32
      %ECALL_match_1 = arith.constant 115 : i32
      %ECALL_match_2 = arith.cmpi eq, %ECALL_match, %ECALL_match_1 : i32
      %any_decode_match_44 = arith.ori %any_decode_match_43, %ECALL_match_2 : i1
      %ECALL_selected = arith.andi %11, %ECALL_match_2 : i1
      %EBREAK_match = comb.extract %36 from 0 :  (i32) -> i32
      %EBREAK_match_1 = arith.constant 1048691 : i32
      %EBREAK_match_2 = arith.cmpi eq, %EBREAK_match, %EBREAK_match_1 : i32
      %any_decode_match_45 = arith.ori %any_decode_match_44, %EBREAK_match_2 : i1
      %EBREAK_selected = arith.andi %11, %EBREAK_match_2 : i1
      %MRET_match = comb.extract %36 from 0 :  (i32) -> i32
      %MRET_match_1 = arith.constant 807403635 : i32
      %MRET_match_2 = arith.cmpi eq, %MRET_match, %MRET_match_1 : i32
      %any_decode_match_46 = arith.ori %any_decode_match_45, %MRET_match_2 : i1
      %MRET_selected = arith.andi %11, %MRET_match_2 : i1
      %WFI_match = comb.extract %36 from 0 :  (i32) -> i32
      %WFI_match_1 = arith.constant 273678451 : i32
      %WFI_match_2 = arith.cmpi eq, %WFI_match, %WFI_match_1 : i32
      %any_decode_match_47 = arith.ori %any_decode_match_46, %WFI_match_2 : i1
      %WFI_selected = arith.andi %11, %WFI_match_2 : i1
      %454 = arith.constant true
      %455 = arith.xori %any_decode_match_47, %454 : i1
      %decode_miss = arith.andi %11, %455 : i1
      %456 = arith.constant true
      %457 = arith.xori %11, %456 : i1
      %458 = arith.extui %40 : i5 to i32
      %459 = arith.constant 0 : i32
      %460 = arith.cmpi ne, %458, %459 : i32
      %461 = arith.andi %LUI_selected, %460 : i1
      ohls.store %X_1[%458], %39, %461 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %462 = arith.constant true
      %463 = arith.andi %LUI_selected, %462 : i1
      %464 = arith.constant 4 : i32
      %465 = arith.addi %4, %464 : i32
      %466 = arith.constant 0 : i32
      ohls.store %PC_1[%466], %465, %463 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %467 = arith.addi %4, %43 : i32
      %468 = arith.extui %44 : i5 to i32
      %469 = arith.constant 0 : i32
      %470 = arith.cmpi ne, %468, %469 : i32
      %471 = arith.andi %AUIPC_selected, %470 : i1
      ohls.store %X_1[%468], %467, %471 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %472 = arith.constant true
      %473 = arith.andi %AUIPC_selected, %472 : i1
      %474 = arith.constant 4 : i32
      %475 = arith.addi %4, %474 : i32
      %476 = arith.constant 0 : i32
      ohls.store %PC_1[%476], %475, %473 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %477 = arith.extui %50 : i21 to i32
      %478 = arith.constant 11 : i32
      %479 = arith.shli %477, %478 : i32
      %480 = arith.constant 11 : i32
      %481 = arith.shrsi %479, %480 : i32
      %482 = arith.addi %4, %481 : i32
      %483 = arith.constant 3 : i32
      %484 = arith.andi %482, %483 : i32
      %485 = arith.constant 0 : i32
      %486 = arith.cmpi ne, %484, %485 : i32
      %487 = arith.andi %JAL_selected, %486 : i1
      %488 = arith.constant true
      %489 = arith.xori %487, %488 : i1
      %490 = arith.andi %JAL_selected, %489 : i1
      %491 = arith.constant 4 : i32
      %492 = arith.addi %4, %491 : i32
      %493 = arith.extui %51 : i5 to i32
      %494 = arith.constant 0 : i32
      %495 = arith.cmpi ne, %493, %494 : i32
      %496 = arith.andi %490, %495 : i1
      ohls.store %X_1[%493], %492, %496 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %497 = arith.constant 0 : i32
      ohls.store %PC_1[%497], %482, %490 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %498 = arith.ori %457, %487 : i1
      %499 = arith.extui %59 : i5 to i32
      %500 = ohls.load %X_1[%499], %JALR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %501 = arith.extui %58 : i12 to i32
      %502 = arith.constant 20 : i32
      %503 = arith.shli %501, %502 : i32
      %504 = arith.constant 20 : i32
      %505 = arith.shrsi %503, %504 : i32
      %506 = arith.addi %500, %505 : i32
      %507 = arith.constant -2 : i32
      %508 = arith.andi %506, %507 : i32
      %509 = arith.constant 3 : i32
      %510 = arith.andi %508, %509 : i32
      %511 = arith.constant 0 : i32
      %512 = arith.cmpi ne, %510, %511 : i32
      %513 = arith.andi %JALR_selected, %512 : i1
      %514 = arith.constant true
      %515 = arith.xori %513, %514 : i1
      %516 = arith.andi %JALR_selected, %515 : i1
      %517 = arith.constant 4 : i32
      %518 = arith.addi %4, %517 : i32
      %519 = arith.extui %60 : i5 to i32
      %520 = arith.constant 0 : i32
      %521 = arith.cmpi ne, %519, %520 : i32
      %522 = arith.andi %516, %521 : i1
      ohls.store %X_1[%519], %518, %522 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %523 = arith.constant 0 : i32
      ohls.store %PC_1[%523], %508, %516 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %524 = arith.ori %498, %513 : i1
      %525 = arith.extui %74 : i5 to i32
      %526 = ohls.load %X_1[%525], %BEQ_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %527 = arith.extui %73 : i5 to i32
      %528 = ohls.load %X_1[%527], %BEQ_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %529 = arith.cmpi eq, %526, %528 : i32
      %530 = arith.extui %72 : i13 to i32
      %531 = arith.constant 19 : i32
      %532 = arith.shli %530, %531 : i32
      %533 = arith.constant 19 : i32
      %534 = arith.shrsi %532, %533 : i32
      %535 = arith.addi %4, %534 : i32
      %536 = arith.constant 3 : i32
      %537 = arith.andi %535, %536 : i32
      %538 = arith.constant 0 : i32
      %539 = arith.cmpi ne, %537, %538 : i32
      %540 = arith.andi %529, %539 : i1
      %541 = arith.andi %BEQ_selected, %540 : i1
      %542 = arith.constant 4 : i32
      %543 = arith.addi %4, %542 : i32
      %544 = arith.select %529, %535, %543 : i32
      %545 = arith.constant true
      %546 = arith.xori %541, %545 : i1
      %547 = arith.andi %BEQ_selected, %546 : i1
      %548 = arith.constant 0 : i32
      ohls.store %PC_1[%548], %544, %547 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %549 = arith.ori %524, %541 : i1
      %550 = arith.extui %88 : i5 to i32
      %551 = ohls.load %X_1[%550], %BNE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %552 = arith.extui %87 : i5 to i32
      %553 = ohls.load %X_1[%552], %BNE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %554 = arith.cmpi ne, %551, %553 : i32
      %555 = arith.extui %86 : i13 to i32
      %556 = arith.constant 19 : i32
      %557 = arith.shli %555, %556 : i32
      %558 = arith.constant 19 : i32
      %559 = arith.shrsi %557, %558 : i32
      %560 = arith.addi %4, %559 : i32
      %561 = arith.constant 3 : i32
      %562 = arith.andi %560, %561 : i32
      %563 = arith.constant 0 : i32
      %564 = arith.cmpi ne, %562, %563 : i32
      %565 = arith.andi %554, %564 : i1
      %566 = arith.andi %BNE_selected, %565 : i1
      %567 = arith.constant 4 : i32
      %568 = arith.addi %4, %567 : i32
      %569 = arith.select %554, %560, %568 : i32
      %570 = arith.constant true
      %571 = arith.xori %566, %570 : i1
      %572 = arith.andi %BNE_selected, %571 : i1
      %573 = arith.constant 0 : i32
      ohls.store %PC_1[%573], %569, %572 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %574 = arith.ori %549, %566 : i1
      %575 = arith.extui %102 : i5 to i32
      %576 = ohls.load %X_1[%575], %BLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %577 = arith.extui %101 : i5 to i32
      %578 = ohls.load %X_1[%577], %BLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %579 = arith.cmpi slt, %576, %578 : i32
      %580 = arith.extui %100 : i13 to i32
      %581 = arith.constant 19 : i32
      %582 = arith.shli %580, %581 : i32
      %583 = arith.constant 19 : i32
      %584 = arith.shrsi %582, %583 : i32
      %585 = arith.addi %4, %584 : i32
      %586 = arith.constant 3 : i32
      %587 = arith.andi %585, %586 : i32
      %588 = arith.constant 0 : i32
      %589 = arith.cmpi ne, %587, %588 : i32
      %590 = arith.andi %579, %589 : i1
      %591 = arith.andi %BLT_selected, %590 : i1
      %592 = arith.constant 4 : i32
      %593 = arith.addi %4, %592 : i32
      %594 = arith.select %579, %585, %593 : i32
      %595 = arith.constant true
      %596 = arith.xori %591, %595 : i1
      %597 = arith.andi %BLT_selected, %596 : i1
      %598 = arith.constant 0 : i32
      ohls.store %PC_1[%598], %594, %597 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %599 = arith.ori %574, %591 : i1
      %600 = arith.extui %116 : i5 to i32
      %601 = ohls.load %X_1[%600], %BGE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %602 = arith.extui %115 : i5 to i32
      %603 = ohls.load %X_1[%602], %BGE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %604 = arith.cmpi sge, %601, %603 : i32
      %605 = arith.extui %114 : i13 to i32
      %606 = arith.constant 19 : i32
      %607 = arith.shli %605, %606 : i32
      %608 = arith.constant 19 : i32
      %609 = arith.shrsi %607, %608 : i32
      %610 = arith.addi %4, %609 : i32
      %611 = arith.constant 3 : i32
      %612 = arith.andi %610, %611 : i32
      %613 = arith.constant 0 : i32
      %614 = arith.cmpi ne, %612, %613 : i32
      %615 = arith.andi %604, %614 : i1
      %616 = arith.andi %BGE_selected, %615 : i1
      %617 = arith.constant 4 : i32
      %618 = arith.addi %4, %617 : i32
      %619 = arith.select %604, %610, %618 : i32
      %620 = arith.constant true
      %621 = arith.xori %616, %620 : i1
      %622 = arith.andi %BGE_selected, %621 : i1
      %623 = arith.constant 0 : i32
      ohls.store %PC_1[%623], %619, %622 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %624 = arith.ori %599, %616 : i1
      %625 = arith.extui %130 : i5 to i32
      %626 = ohls.load %X_1[%625], %BLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %627 = arith.extui %129 : i5 to i32
      %628 = ohls.load %X_1[%627], %BLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %629 = arith.cmpi ult, %626, %628 : i32
      %630 = arith.extui %128 : i13 to i32
      %631 = arith.constant 19 : i32
      %632 = arith.shli %630, %631 : i32
      %633 = arith.constant 19 : i32
      %634 = arith.shrsi %632, %633 : i32
      %635 = arith.addi %4, %634 : i32
      %636 = arith.constant 3 : i32
      %637 = arith.andi %635, %636 : i32
      %638 = arith.constant 0 : i32
      %639 = arith.cmpi ne, %637, %638 : i32
      %640 = arith.andi %629, %639 : i1
      %641 = arith.andi %BLTU_selected, %640 : i1
      %642 = arith.constant 4 : i32
      %643 = arith.addi %4, %642 : i32
      %644 = arith.select %629, %635, %643 : i32
      %645 = arith.constant true
      %646 = arith.xori %641, %645 : i1
      %647 = arith.andi %BLTU_selected, %646 : i1
      %648 = arith.constant 0 : i32
      ohls.store %PC_1[%648], %644, %647 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %649 = arith.ori %624, %641 : i1
      %650 = arith.extui %144 : i5 to i32
      %651 = ohls.load %X_1[%650], %BGEU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %652 = arith.extui %143 : i5 to i32
      %653 = ohls.load %X_1[%652], %BGEU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %654 = arith.cmpi uge, %651, %653 : i32
      %655 = arith.extui %142 : i13 to i32
      %656 = arith.constant 19 : i32
      %657 = arith.shli %655, %656 : i32
      %658 = arith.constant 19 : i32
      %659 = arith.shrsi %657, %658 : i32
      %660 = arith.addi %4, %659 : i32
      %661 = arith.constant 3 : i32
      %662 = arith.andi %660, %661 : i32
      %663 = arith.constant 0 : i32
      %664 = arith.cmpi ne, %662, %663 : i32
      %665 = arith.andi %654, %664 : i1
      %666 = arith.andi %BGEU_selected, %665 : i1
      %667 = arith.constant 4 : i32
      %668 = arith.addi %4, %667 : i32
      %669 = arith.select %654, %660, %668 : i32
      %670 = arith.constant true
      %671 = arith.xori %666, %670 : i1
      %672 = arith.andi %BGEU_selected, %671 : i1
      %673 = arith.constant 0 : i32
      ohls.store %PC_1[%673], %669, %672 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %674 = arith.ori %649, %666 : i1
      %675 = arith.extui %152 : i5 to i32
      %676 = ohls.load %X_1[%675], %LB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %677 = arith.extui %151 : i12 to i32
      %678 = arith.constant 20 : i32
      %679 = arith.shli %677, %678 : i32
      %680 = arith.constant 20 : i32
      %681 = arith.shrsi %679, %680 : i32
      %682 = arith.addi %676, %681 : i32
      %683 = arith.constant 63 : i32
      %684 = arith.cmpi ule, %682, %683 : i32
      %685 = arith.constant true
      %686 = arith.xori %684, %685 : i1
      %687 = arith.andi %LB_selected, %686 : i1
      %688 = arith.andi %LB_selected, %684 : i1
      %689 = arith.constant 0 : i32
      %690 = arith.select %684, %682, %689 : i32
      %691 = ohls.load %MEM_1[%690] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %692 = arith.extui %691 : i8 to i32
      %693 = arith.constant 24 : i32
      %694 = arith.shli %692, %693 : i32
      %695 = arith.constant 24 : i32
      %696 = arith.shrsi %694, %695 : i32
      %697 = arith.extui %153 : i5 to i32
      %698 = arith.constant 0 : i32
      %699 = arith.cmpi ne, %697, %698 : i32
      %700 = arith.andi %688, %699 : i1
      ohls.store %X_1[%697], %696, %700 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %701 = arith.constant true
      %702 = arith.xori %687, %701 : i1
      %703 = arith.andi %LB_selected, %702 : i1
      %704 = arith.constant 4 : i32
      %705 = arith.addi %4, %704 : i32
      %706 = arith.constant 0 : i32
      ohls.store %PC_1[%706], %705, %703 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %707 = arith.ori %674, %687 : i1
      %708 = arith.extui %161 : i5 to i32
      %709 = ohls.load %X_1[%708], %LH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %710 = arith.extui %160 : i12 to i32
      %711 = arith.constant 20 : i32
      %712 = arith.shli %710, %711 : i32
      %713 = arith.constant 20 : i32
      %714 = arith.shrsi %712, %713 : i32
      %715 = arith.addi %709, %714 : i32
      %716 = arith.constant 62 : i32
      %717 = arith.cmpi ule, %715, %716 : i32
      %718 = arith.constant true
      %719 = arith.xori %717, %718 : i1
      %720 = arith.andi %LH_selected, %719 : i1
      %721 = arith.andi %LH_selected, %717 : i1
      %722 = arith.constant 0 : i32
      %723 = arith.select %717, %715, %722 : i32
      %724 = ohls.load %MEM_1[%723] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %725 = arith.extui %724 : i8 to i32
      %726 = arith.constant 1 : i32
      %727 = arith.addi %723, %726 : i32
      %728 = ohls.load %MEM_1[%727] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %729 = arith.extui %728 : i8 to i32
      %730 = arith.constant 8 : i32
      %731 = arith.shli %729, %730 : i32
      %732 = arith.ori %725, %731 : i32
      %733 = arith.constant 16 : i32
      %734 = arith.shli %732, %733 : i32
      %735 = arith.constant 16 : i32
      %736 = arith.shrsi %734, %735 : i32
      %737 = arith.extui %162 : i5 to i32
      %738 = arith.constant 0 : i32
      %739 = arith.cmpi ne, %737, %738 : i32
      %740 = arith.andi %721, %739 : i1
      ohls.store %X_1[%737], %736, %740 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %741 = arith.constant true
      %742 = arith.xori %720, %741 : i1
      %743 = arith.andi %LH_selected, %742 : i1
      %744 = arith.constant 4 : i32
      %745 = arith.addi %4, %744 : i32
      %746 = arith.constant 0 : i32
      ohls.store %PC_1[%746], %745, %743 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %747 = arith.ori %707, %720 : i1
      %748 = arith.extui %170 : i5 to i32
      %749 = ohls.load %X_1[%748], %LW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %750 = arith.extui %169 : i12 to i32
      %751 = arith.constant 20 : i32
      %752 = arith.shli %750, %751 : i32
      %753 = arith.constant 20 : i32
      %754 = arith.shrsi %752, %753 : i32
      %755 = arith.addi %749, %754 : i32
      %756 = arith.constant 60 : i32
      %757 = arith.cmpi ule, %755, %756 : i32
      %758 = arith.constant true
      %759 = arith.xori %757, %758 : i1
      %760 = arith.andi %LW_selected, %759 : i1
      %761 = arith.andi %LW_selected, %757 : i1
      %762 = arith.constant 0 : i32
      %763 = arith.select %757, %755, %762 : i32
      %764 = ohls.load %MEM_1[%763] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %765 = arith.extui %764 : i8 to i32
      %766 = arith.constant 1 : i32
      %767 = arith.addi %763, %766 : i32
      %768 = ohls.load %MEM_1[%767] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %769 = arith.extui %768 : i8 to i32
      %770 = arith.constant 8 : i32
      %771 = arith.shli %769, %770 : i32
      %772 = arith.ori %765, %771 : i32
      %773 = arith.constant 2 : i32
      %774 = arith.addi %763, %773 : i32
      %775 = ohls.load %MEM_1[%774] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %776 = arith.extui %775 : i8 to i32
      %777 = arith.constant 16 : i32
      %778 = arith.shli %776, %777 : i32
      %779 = arith.ori %772, %778 : i32
      %780 = arith.constant 3 : i32
      %781 = arith.addi %763, %780 : i32
      %782 = ohls.load %MEM_1[%781] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %783 = arith.extui %782 : i8 to i32
      %784 = arith.constant 24 : i32
      %785 = arith.shli %783, %784 : i32
      %786 = arith.ori %779, %785 : i32
      %787 = arith.extui %171 : i5 to i32
      %788 = arith.constant 0 : i32
      %789 = arith.cmpi ne, %787, %788 : i32
      %790 = arith.andi %761, %789 : i1
      ohls.store %X_1[%787], %786, %790 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %791 = arith.constant true
      %792 = arith.xori %760, %791 : i1
      %793 = arith.andi %LW_selected, %792 : i1
      %794 = arith.constant 4 : i32
      %795 = arith.addi %4, %794 : i32
      %796 = arith.constant 0 : i32
      ohls.store %PC_1[%796], %795, %793 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %797 = arith.ori %747, %760 : i1
      %798 = arith.extui %179 : i5 to i32
      %799 = ohls.load %X_1[%798], %LBU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %800 = arith.extui %178 : i12 to i32
      %801 = arith.constant 20 : i32
      %802 = arith.shli %800, %801 : i32
      %803 = arith.constant 20 : i32
      %804 = arith.shrsi %802, %803 : i32
      %805 = arith.addi %799, %804 : i32
      %806 = arith.constant 63 : i32
      %807 = arith.cmpi ule, %805, %806 : i32
      %808 = arith.constant true
      %809 = arith.xori %807, %808 : i1
      %810 = arith.andi %LBU_selected, %809 : i1
      %811 = arith.andi %LBU_selected, %807 : i1
      %812 = arith.constant 0 : i32
      %813 = arith.select %807, %805, %812 : i32
      %814 = ohls.load %MEM_1[%813] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %815 = arith.extui %814 : i8 to i32
      %816 = arith.extui %180 : i5 to i32
      %817 = arith.constant 0 : i32
      %818 = arith.cmpi ne, %816, %817 : i32
      %819 = arith.andi %811, %818 : i1
      ohls.store %X_1[%816], %815, %819 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %820 = arith.constant true
      %821 = arith.xori %810, %820 : i1
      %822 = arith.andi %LBU_selected, %821 : i1
      %823 = arith.constant 4 : i32
      %824 = arith.addi %4, %823 : i32
      %825 = arith.constant 0 : i32
      ohls.store %PC_1[%825], %824, %822 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %826 = arith.ori %797, %810 : i1
      %827 = arith.extui %188 : i5 to i32
      %828 = ohls.load %X_1[%827], %LHU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %829 = arith.extui %187 : i12 to i32
      %830 = arith.constant 20 : i32
      %831 = arith.shli %829, %830 : i32
      %832 = arith.constant 20 : i32
      %833 = arith.shrsi %831, %832 : i32
      %834 = arith.addi %828, %833 : i32
      %835 = arith.constant 62 : i32
      %836 = arith.cmpi ule, %834, %835 : i32
      %837 = arith.constant true
      %838 = arith.xori %836, %837 : i1
      %839 = arith.andi %LHU_selected, %838 : i1
      %840 = arith.andi %LHU_selected, %836 : i1
      %841 = arith.constant 0 : i32
      %842 = arith.select %836, %834, %841 : i32
      %843 = ohls.load %MEM_1[%842] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %844 = arith.extui %843 : i8 to i32
      %845 = arith.constant 1 : i32
      %846 = arith.addi %842, %845 : i32
      %847 = ohls.load %MEM_1[%846] {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32 -> i8
      %848 = arith.extui %847 : i8 to i32
      %849 = arith.constant 8 : i32
      %850 = arith.shli %848, %849 : i32
      %851 = arith.ori %844, %850 : i32
      %852 = arith.extui %189 : i5 to i32
      %853 = arith.constant 0 : i32
      %854 = arith.cmpi ne, %852, %853 : i32
      %855 = arith.andi %840, %854 : i1
      ohls.store %X_1[%852], %851, %855 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %856 = arith.constant true
      %857 = arith.xori %839, %856 : i1
      %858 = arith.andi %LHU_selected, %857 : i1
      %859 = arith.constant 4 : i32
      %860 = arith.addi %4, %859 : i32
      %861 = arith.constant 0 : i32
      ohls.store %PC_1[%861], %860, %858 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %862 = arith.ori %826, %839 : i1
      %863 = arith.extui %200 : i5 to i32
      %864 = ohls.load %X_1[%863], %SB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %865 = arith.extui %198 : i12 to i32
      %866 = arith.constant 20 : i32
      %867 = arith.shli %865, %866 : i32
      %868 = arith.constant 20 : i32
      %869 = arith.shrsi %867, %868 : i32
      %870 = arith.addi %864, %869 : i32
      %871 = arith.constant 63 : i32
      %872 = arith.cmpi ule, %870, %871 : i32
      %873 = arith.constant true
      %874 = arith.xori %872, %873 : i1
      %875 = arith.andi %SB_selected, %874 : i1
      %876 = arith.andi %SB_selected, %872 : i1
      %877 = arith.extui %199 : i5 to i32
      %878 = ohls.load %X_1[%877], %SB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %879 = arith.constant 0 : i32
      %880 = arith.select %872, %870, %879 : i32
      %881 = arith.constant 255 : i32
      %882 = arith.andi %878, %881 : i32
      %883 = arith.trunci %882 : i32 to i8
      ohls.store %MEM_1[%880], %883, %876 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %884 = arith.constant true
      %885 = arith.xori %875, %884 : i1
      %886 = arith.andi %SB_selected, %885 : i1
      %887 = arith.constant 4 : i32
      %888 = arith.addi %4, %887 : i32
      %889 = arith.constant 0 : i32
      ohls.store %PC_1[%889], %888, %886 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %890 = arith.ori %862, %875 : i1
      %891 = arith.extui %211 : i5 to i32
      %892 = ohls.load %X_1[%891], %SH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %893 = arith.extui %209 : i12 to i32
      %894 = arith.constant 20 : i32
      %895 = arith.shli %893, %894 : i32
      %896 = arith.constant 20 : i32
      %897 = arith.shrsi %895, %896 : i32
      %898 = arith.addi %892, %897 : i32
      %899 = arith.constant 62 : i32
      %900 = arith.cmpi ule, %898, %899 : i32
      %901 = arith.constant true
      %902 = arith.xori %900, %901 : i1
      %903 = arith.andi %SH_selected, %902 : i1
      %904 = arith.andi %SH_selected, %900 : i1
      %905 = arith.extui %210 : i5 to i32
      %906 = ohls.load %X_1[%905], %SH_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %907 = arith.constant 0 : i32
      %908 = arith.select %900, %898, %907 : i32
      %909 = arith.constant 255 : i32
      %910 = arith.andi %906, %909 : i32
      %911 = arith.trunci %910 : i32 to i8
      ohls.store %MEM_1[%908], %911, %904 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %912 = arith.constant 1 : i32
      %913 = arith.addi %908, %912 : i32
      %914 = arith.constant 8 : i32
      %915 = arith.shrui %906, %914 : i32
      %916 = arith.constant 255 : i32
      %917 = arith.andi %915, %916 : i32
      %918 = arith.trunci %917 : i32 to i8
      ohls.store %MEM_1[%913], %918, %904 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %919 = arith.constant true
      %920 = arith.xori %903, %919 : i1
      %921 = arith.andi %SH_selected, %920 : i1
      %922 = arith.constant 4 : i32
      %923 = arith.addi %4, %922 : i32
      %924 = arith.constant 0 : i32
      ohls.store %PC_1[%924], %923, %921 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %925 = arith.ori %890, %903 : i1
      %926 = arith.extui %222 : i5 to i32
      %927 = ohls.load %X_1[%926], %SW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %928 = arith.extui %220 : i12 to i32
      %929 = arith.constant 20 : i32
      %930 = arith.shli %928, %929 : i32
      %931 = arith.constant 20 : i32
      %932 = arith.shrsi %930, %931 : i32
      %933 = arith.addi %927, %932 : i32
      %934 = arith.constant 60 : i32
      %935 = arith.cmpi ule, %933, %934 : i32
      %936 = arith.constant true
      %937 = arith.xori %935, %936 : i1
      %938 = arith.andi %SW_selected, %937 : i1
      %939 = arith.andi %SW_selected, %935 : i1
      %940 = arith.extui %221 : i5 to i32
      %941 = ohls.load %X_1[%940], %SW_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %942 = arith.constant 0 : i32
      %943 = arith.select %935, %933, %942 : i32
      %944 = arith.constant 255 : i32
      %945 = arith.andi %941, %944 : i32
      %946 = arith.trunci %945 : i32 to i8
      ohls.store %MEM_1[%943], %946, %939 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %947 = arith.constant 1 : i32
      %948 = arith.addi %943, %947 : i32
      %949 = arith.constant 8 : i32
      %950 = arith.shrui %941, %949 : i32
      %951 = arith.constant 255 : i32
      %952 = arith.andi %950, %951 : i32
      %953 = arith.trunci %952 : i32 to i8
      ohls.store %MEM_1[%948], %953, %939 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %954 = arith.constant 2 : i32
      %955 = arith.addi %943, %954 : i32
      %956 = arith.constant 16 : i32
      %957 = arith.shrui %941, %956 : i32
      %958 = arith.constant 255 : i32
      %959 = arith.andi %957, %958 : i32
      %960 = arith.trunci %959 : i32 to i8
      ohls.store %MEM_1[%955], %960, %939 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %961 = arith.constant 3 : i32
      %962 = arith.addi %943, %961 : i32
      %963 = arith.constant 24 : i32
      %964 = arith.shrui %941, %963 : i32
      %965 = arith.constant 255 : i32
      %966 = arith.andi %964, %965 : i32
      %967 = arith.trunci %966 : i32 to i8
      ohls.store %MEM_1[%962], %967, %939 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=MEM,addr=i32,dataType=i8,kind=local,rd=2,wr=1,lat=1>, i32, i8, i1
      %968 = arith.constant true
      %969 = arith.xori %938, %968 : i1
      %970 = arith.andi %SW_selected, %969 : i1
      %971 = arith.constant 4 : i32
      %972 = arith.addi %4, %971 : i32
      %973 = arith.constant 0 : i32
      ohls.store %PC_1[%973], %972, %970 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %974 = arith.ori %925, %938 : i1
      %975 = arith.extui %230 : i5 to i32
      %976 = ohls.load %X_1[%975], %ADDI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %977 = arith.extui %229 : i12 to i32
      %978 = arith.constant 20 : i32
      %979 = arith.shli %977, %978 : i32
      %980 = arith.constant 20 : i32
      %981 = arith.shrsi %979, %980 : i32
      %982 = arith.addi %976, %981 : i32
      %983 = arith.extui %231 : i5 to i32
      %984 = arith.constant 0 : i32
      %985 = arith.cmpi ne, %983, %984 : i32
      %986 = arith.andi %ADDI_selected, %985 : i1
      ohls.store %X_1[%983], %982, %986 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %987 = arith.constant true
      %988 = arith.andi %ADDI_selected, %987 : i1
      %989 = arith.constant 4 : i32
      %990 = arith.addi %4, %989 : i32
      %991 = arith.constant 0 : i32
      ohls.store %PC_1[%991], %990, %988 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %992 = arith.extui %239 : i5 to i32
      %993 = ohls.load %X_1[%992], %SLTI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %994 = arith.extui %238 : i12 to i32
      %995 = arith.constant 20 : i32
      %996 = arith.shli %994, %995 : i32
      %997 = arith.constant 20 : i32
      %998 = arith.shrsi %996, %997 : i32
      %999 = arith.cmpi slt, %993, %998 : i32
      %1000 = arith.extui %999 : i1 to i32
      %1001 = arith.extui %240 : i5 to i32
      %1002 = arith.constant 0 : i32
      %1003 = arith.cmpi ne, %1001, %1002 : i32
      %1004 = arith.andi %SLTI_selected, %1003 : i1
      ohls.store %X_1[%1001], %1000, %1004 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1005 = arith.constant true
      %1006 = arith.andi %SLTI_selected, %1005 : i1
      %1007 = arith.constant 4 : i32
      %1008 = arith.addi %4, %1007 : i32
      %1009 = arith.constant 0 : i32
      ohls.store %PC_1[%1009], %1008, %1006 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1010 = arith.extui %248 : i5 to i32
      %1011 = ohls.load %X_1[%1010], %SLTIU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1012 = arith.extui %247 : i12 to i32
      %1013 = arith.constant 20 : i32
      %1014 = arith.shli %1012, %1013 : i32
      %1015 = arith.constant 20 : i32
      %1016 = arith.shrsi %1014, %1015 : i32
      %1017 = arith.cmpi ult, %1011, %1016 : i32
      %1018 = arith.extui %1017 : i1 to i32
      %1019 = arith.extui %249 : i5 to i32
      %1020 = arith.constant 0 : i32
      %1021 = arith.cmpi ne, %1019, %1020 : i32
      %1022 = arith.andi %SLTIU_selected, %1021 : i1
      ohls.store %X_1[%1019], %1018, %1022 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1023 = arith.constant true
      %1024 = arith.andi %SLTIU_selected, %1023 : i1
      %1025 = arith.constant 4 : i32
      %1026 = arith.addi %4, %1025 : i32
      %1027 = arith.constant 0 : i32
      ohls.store %PC_1[%1027], %1026, %1024 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1028 = arith.extui %257 : i5 to i32
      %1029 = ohls.load %X_1[%1028], %XORI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1030 = arith.extui %256 : i12 to i32
      %1031 = arith.constant 20 : i32
      %1032 = arith.shli %1030, %1031 : i32
      %1033 = arith.constant 20 : i32
      %1034 = arith.shrsi %1032, %1033 : i32
      %1035 = arith.xori %1029, %1034 : i32
      %1036 = arith.extui %258 : i5 to i32
      %1037 = arith.constant 0 : i32
      %1038 = arith.cmpi ne, %1036, %1037 : i32
      %1039 = arith.andi %XORI_selected, %1038 : i1
      ohls.store %X_1[%1036], %1035, %1039 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1040 = arith.constant true
      %1041 = arith.andi %XORI_selected, %1040 : i1
      %1042 = arith.constant 4 : i32
      %1043 = arith.addi %4, %1042 : i32
      %1044 = arith.constant 0 : i32
      ohls.store %PC_1[%1044], %1043, %1041 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1045 = arith.extui %266 : i5 to i32
      %1046 = ohls.load %X_1[%1045], %ORI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1047 = arith.extui %265 : i12 to i32
      %1048 = arith.constant 20 : i32
      %1049 = arith.shli %1047, %1048 : i32
      %1050 = arith.constant 20 : i32
      %1051 = arith.shrsi %1049, %1050 : i32
      %1052 = arith.ori %1046, %1051 : i32
      %1053 = arith.extui %267 : i5 to i32
      %1054 = arith.constant 0 : i32
      %1055 = arith.cmpi ne, %1053, %1054 : i32
      %1056 = arith.andi %ORI_selected, %1055 : i1
      ohls.store %X_1[%1053], %1052, %1056 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1057 = arith.constant true
      %1058 = arith.andi %ORI_selected, %1057 : i1
      %1059 = arith.constant 4 : i32
      %1060 = arith.addi %4, %1059 : i32
      %1061 = arith.constant 0 : i32
      ohls.store %PC_1[%1061], %1060, %1058 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1062 = arith.extui %275 : i5 to i32
      %1063 = ohls.load %X_1[%1062], %ANDI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1064 = arith.extui %274 : i12 to i32
      %1065 = arith.constant 20 : i32
      %1066 = arith.shli %1064, %1065 : i32
      %1067 = arith.constant 20 : i32
      %1068 = arith.shrsi %1066, %1067 : i32
      %1069 = arith.andi %1063, %1068 : i32
      %1070 = arith.extui %276 : i5 to i32
      %1071 = arith.constant 0 : i32
      %1072 = arith.cmpi ne, %1070, %1071 : i32
      %1073 = arith.andi %ANDI_selected, %1072 : i1
      ohls.store %X_1[%1070], %1069, %1073 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1074 = arith.constant true
      %1075 = arith.andi %ANDI_selected, %1074 : i1
      %1076 = arith.constant 4 : i32
      %1077 = arith.addi %4, %1076 : i32
      %1078 = arith.constant 0 : i32
      ohls.store %PC_1[%1078], %1077, %1075 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1079 = arith.extui %288 : i5 to i32
      %1080 = ohls.load %X_1[%1079], %SLLI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1081 = arith.extui %287 : i5 to i32
      %1082 = arith.shli %1080, %1081 : i32
      %1083 = arith.extui %289 : i5 to i32
      %1084 = arith.constant 0 : i32
      %1085 = arith.cmpi ne, %1083, %1084 : i32
      %1086 = arith.andi %SLLI_selected, %1085 : i1
      ohls.store %X_1[%1083], %1082, %1086 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1087 = arith.constant true
      %1088 = arith.andi %SLLI_selected, %1087 : i1
      %1089 = arith.constant 4 : i32
      %1090 = arith.addi %4, %1089 : i32
      %1091 = arith.constant 0 : i32
      ohls.store %PC_1[%1091], %1090, %1088 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1092 = arith.extui %301 : i5 to i32
      %1093 = ohls.load %X_1[%1092], %SRLI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1094 = arith.extui %300 : i5 to i32
      %1095 = arith.shrui %1093, %1094 : i32
      %1096 = arith.extui %302 : i5 to i32
      %1097 = arith.constant 0 : i32
      %1098 = arith.cmpi ne, %1096, %1097 : i32
      %1099 = arith.andi %SRLI_selected, %1098 : i1
      ohls.store %X_1[%1096], %1095, %1099 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1100 = arith.constant true
      %1101 = arith.andi %SRLI_selected, %1100 : i1
      %1102 = arith.constant 4 : i32
      %1103 = arith.addi %4, %1102 : i32
      %1104 = arith.constant 0 : i32
      ohls.store %PC_1[%1104], %1103, %1101 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1105 = arith.extui %314 : i5 to i32
      %1106 = ohls.load %X_1[%1105], %SRAI_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1107 = arith.extui %313 : i5 to i32
      %1108 = arith.shrsi %1106, %1107 : i32
      %1109 = arith.extui %315 : i5 to i32
      %1110 = arith.constant 0 : i32
      %1111 = arith.cmpi ne, %1109, %1110 : i32
      %1112 = arith.andi %SRAI_selected, %1111 : i1
      ohls.store %X_1[%1109], %1108, %1112 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1113 = arith.constant true
      %1114 = arith.andi %SRAI_selected, %1113 : i1
      %1115 = arith.constant 4 : i32
      %1116 = arith.addi %4, %1115 : i32
      %1117 = arith.constant 0 : i32
      ohls.store %PC_1[%1117], %1116, %1114 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1118 = arith.extui %327 : i5 to i32
      %1119 = ohls.load %X_1[%1118], %ADD_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1120 = arith.extui %326 : i5 to i32
      %1121 = ohls.load %X_1[%1120], %ADD_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1122 = arith.addi %1119, %1121 : i32
      %1123 = arith.extui %328 : i5 to i32
      %1124 = arith.constant 0 : i32
      %1125 = arith.cmpi ne, %1123, %1124 : i32
      %1126 = arith.andi %ADD_selected, %1125 : i1
      ohls.store %X_1[%1123], %1122, %1126 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1127 = arith.constant true
      %1128 = arith.andi %ADD_selected, %1127 : i1
      %1129 = arith.constant 4 : i32
      %1130 = arith.addi %4, %1129 : i32
      %1131 = arith.constant 0 : i32
      ohls.store %PC_1[%1131], %1130, %1128 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1132 = arith.extui %340 : i5 to i32
      %1133 = ohls.load %X_1[%1132], %SUB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1134 = arith.extui %339 : i5 to i32
      %1135 = ohls.load %X_1[%1134], %SUB_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1136 = arith.subi %1133, %1135 : i32
      %1137 = arith.extui %341 : i5 to i32
      %1138 = arith.constant 0 : i32
      %1139 = arith.cmpi ne, %1137, %1138 : i32
      %1140 = arith.andi %SUB_selected, %1139 : i1
      ohls.store %X_1[%1137], %1136, %1140 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1141 = arith.constant true
      %1142 = arith.andi %SUB_selected, %1141 : i1
      %1143 = arith.constant 4 : i32
      %1144 = arith.addi %4, %1143 : i32
      %1145 = arith.constant 0 : i32
      ohls.store %PC_1[%1145], %1144, %1142 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1146 = arith.extui %353 : i5 to i32
      %1147 = ohls.load %X_1[%1146], %SLL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1148 = arith.extui %352 : i5 to i32
      %1149 = ohls.load %X_1[%1148], %SLL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1150 = arith.constant 31 : i32
      %1151 = arith.andi %1149, %1150 : i32
      %1152 = arith.shli %1147, %1151 : i32
      %1153 = arith.extui %354 : i5 to i32
      %1154 = arith.constant 0 : i32
      %1155 = arith.cmpi ne, %1153, %1154 : i32
      %1156 = arith.andi %SLL_selected, %1155 : i1
      ohls.store %X_1[%1153], %1152, %1156 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1157 = arith.constant true
      %1158 = arith.andi %SLL_selected, %1157 : i1
      %1159 = arith.constant 4 : i32
      %1160 = arith.addi %4, %1159 : i32
      %1161 = arith.constant 0 : i32
      ohls.store %PC_1[%1161], %1160, %1158 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1162 = arith.extui %366 : i5 to i32
      %1163 = ohls.load %X_1[%1162], %SLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1164 = arith.extui %365 : i5 to i32
      %1165 = ohls.load %X_1[%1164], %SLT_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1166 = arith.cmpi slt, %1163, %1165 : i32
      %1167 = arith.extui %1166 : i1 to i32
      %1168 = arith.extui %367 : i5 to i32
      %1169 = arith.constant 0 : i32
      %1170 = arith.cmpi ne, %1168, %1169 : i32
      %1171 = arith.andi %SLT_selected, %1170 : i1
      ohls.store %X_1[%1168], %1167, %1171 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1172 = arith.constant true
      %1173 = arith.andi %SLT_selected, %1172 : i1
      %1174 = arith.constant 4 : i32
      %1175 = arith.addi %4, %1174 : i32
      %1176 = arith.constant 0 : i32
      ohls.store %PC_1[%1176], %1175, %1173 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1177 = arith.extui %379 : i5 to i32
      %1178 = ohls.load %X_1[%1177], %SLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1179 = arith.extui %378 : i5 to i32
      %1180 = ohls.load %X_1[%1179], %SLTU_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1181 = arith.cmpi ult, %1178, %1180 : i32
      %1182 = arith.extui %1181 : i1 to i32
      %1183 = arith.extui %380 : i5 to i32
      %1184 = arith.constant 0 : i32
      %1185 = arith.cmpi ne, %1183, %1184 : i32
      %1186 = arith.andi %SLTU_selected, %1185 : i1
      ohls.store %X_1[%1183], %1182, %1186 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1187 = arith.constant true
      %1188 = arith.andi %SLTU_selected, %1187 : i1
      %1189 = arith.constant 4 : i32
      %1190 = arith.addi %4, %1189 : i32
      %1191 = arith.constant 0 : i32
      ohls.store %PC_1[%1191], %1190, %1188 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1192 = arith.extui %392 : i5 to i32
      %1193 = ohls.load %X_1[%1192], %XOR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1194 = arith.extui %391 : i5 to i32
      %1195 = ohls.load %X_1[%1194], %XOR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1196 = arith.xori %1193, %1195 : i32
      %1197 = arith.extui %393 : i5 to i32
      %1198 = arith.constant 0 : i32
      %1199 = arith.cmpi ne, %1197, %1198 : i32
      %1200 = arith.andi %XOR_selected, %1199 : i1
      ohls.store %X_1[%1197], %1196, %1200 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1201 = arith.constant true
      %1202 = arith.andi %XOR_selected, %1201 : i1
      %1203 = arith.constant 4 : i32
      %1204 = arith.addi %4, %1203 : i32
      %1205 = arith.constant 0 : i32
      ohls.store %PC_1[%1205], %1204, %1202 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1206 = arith.extui %405 : i5 to i32
      %1207 = ohls.load %X_1[%1206], %SRL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1208 = arith.extui %404 : i5 to i32
      %1209 = ohls.load %X_1[%1208], %SRL_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1210 = arith.constant 31 : i32
      %1211 = arith.andi %1209, %1210 : i32
      %1212 = arith.shrui %1207, %1211 : i32
      %1213 = arith.extui %406 : i5 to i32
      %1214 = arith.constant 0 : i32
      %1215 = arith.cmpi ne, %1213, %1214 : i32
      %1216 = arith.andi %SRL_selected, %1215 : i1
      ohls.store %X_1[%1213], %1212, %1216 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1217 = arith.constant true
      %1218 = arith.andi %SRL_selected, %1217 : i1
      %1219 = arith.constant 4 : i32
      %1220 = arith.addi %4, %1219 : i32
      %1221 = arith.constant 0 : i32
      ohls.store %PC_1[%1221], %1220, %1218 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1222 = arith.extui %418 : i5 to i32
      %1223 = ohls.load %X_1[%1222], %SRA_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1224 = arith.extui %417 : i5 to i32
      %1225 = ohls.load %X_1[%1224], %SRA_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1226 = arith.constant 31 : i32
      %1227 = arith.andi %1225, %1226 : i32
      %1228 = arith.shrsi %1223, %1227 : i32
      %1229 = arith.extui %419 : i5 to i32
      %1230 = arith.constant 0 : i32
      %1231 = arith.cmpi ne, %1229, %1230 : i32
      %1232 = arith.andi %SRA_selected, %1231 : i1
      ohls.store %X_1[%1229], %1228, %1232 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1233 = arith.constant true
      %1234 = arith.andi %SRA_selected, %1233 : i1
      %1235 = arith.constant 4 : i32
      %1236 = arith.addi %4, %1235 : i32
      %1237 = arith.constant 0 : i32
      ohls.store %PC_1[%1237], %1236, %1234 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1238 = arith.extui %431 : i5 to i32
      %1239 = ohls.load %X_1[%1238], %OR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1240 = arith.extui %430 : i5 to i32
      %1241 = ohls.load %X_1[%1240], %OR_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1242 = arith.ori %1239, %1241 : i32
      %1243 = arith.extui %432 : i5 to i32
      %1244 = arith.constant 0 : i32
      %1245 = arith.cmpi ne, %1243, %1244 : i32
      %1246 = arith.andi %OR_selected, %1245 : i1
      ohls.store %X_1[%1243], %1242, %1246 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1247 = arith.constant true
      %1248 = arith.andi %OR_selected, %1247 : i1
      %1249 = arith.constant 4 : i32
      %1250 = arith.addi %4, %1249 : i32
      %1251 = arith.constant 0 : i32
      ohls.store %PC_1[%1251], %1250, %1248 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1252 = arith.extui %444 : i5 to i32
      %1253 = ohls.load %X_1[%1252], %AND_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1254 = arith.extui %443 : i5 to i32
      %1255 = ohls.load %X_1[%1254], %AND_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i1 -> i32
      %1256 = arith.andi %1253, %1255 : i32
      %1257 = arith.extui %445 : i5 to i32
      %1258 = arith.constant 0 : i32
      %1259 = arith.cmpi ne, %1257, %1258 : i32
      %1260 = arith.andi %AND_selected, %1259 : i1
      ohls.store %X_1[%1257], %1256, %1260 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=X,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1261 = arith.constant true
      %1262 = arith.andi %AND_selected, %1261 : i1
      %1263 = arith.constant 4 : i32
      %1264 = arith.addi %4, %1263 : i32
      %1265 = arith.constant 0 : i32
      ohls.store %PC_1[%1265], %1264, %1262 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1266 = arith.extui %452 : i4 to i32
      %1267 = arith.constant 4 : i32
      %1268 = arith.shli %1266, %1267 : i32
      %1269 = arith.extui %453 : i4 to i32
      %1270 = arith.ori %1268, %1269 : i32
      %1271 = arith.constant 0 : i32
      ohls.store %FENCE_1[%1271], %1270, %FENCE_selected {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=FENCE,addr=i32,dataType=i32,kind=local,rd=2,wr=1,lat=1>, i32, i32, i1
      %1272 = arith.constant true
      %1273 = arith.andi %FENCE_selected, %1272 : i1
      %1274 = arith.constant 4 : i32
      %1275 = arith.addi %4, %1274 : i32
      %1276 = arith.constant 0 : i32
      ohls.store %PC_1[%1276], %1275, %1273 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1277 = arith.ori %974, %ECALL_selected : i1
      %1278 = arith.ori %1277, %EBREAK_selected : i1
      %1279 = arith.ori %1278, %MRET_selected : i1
      %1280 = arith.constant true
      %1281 = arith.andi %WFI_selected, %1280 : i1
      %1282 = arith.constant 4 : i32
      %1283 = arith.addi %4, %1282 : i32
      %1284 = arith.constant 0 : i32
      ohls.store %PC_1[%1284], %1283, %1281 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=PC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1285 = arith.ori %1279, %decode_miss : i1
      %1286 = arith.constant 0 : i32
      ohls.store %DPC_1[%1286], %4, %1285 {latency = 1 : i32, port = 0 : i32} : !ohls.mem<name=DPC,addr=i32,dataType=i32,kind=local,rd=1024,wr=1,lat=1>, i32, i32, i1
      %1287 = arith.constant true
      %1288 = arith.xori %1285, %1287 : i1
      ohls.iter_yield%1288, %1285 : i1, i1
    }
  ^bb0:
    %1289 = arith.constant true
    ohls.output%0(%1289 : i1), %1(%2 : i1)
  }
}
