builtin.module {
  coredsl.program {
    coredsl.import "RISCVEncoding.core_desc"
    coredsl.import "RISCVBase.core_desc"
    coredsl.isa<"InstructionSet", "RISCVEncoding", []> {
      coredsl.section<"architectural_state", []> {
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_FFLAGS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_FRM", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 2 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_FCSR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 3 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_UTVT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 7 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSTART", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 8 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VXSAT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 9 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VXRM", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 10 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VCSR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 15 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SEED", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 21 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_UNXTI", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 69 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_UINTSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 70 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_USCRATCHCSW", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 72 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_USCRATCHCSWL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 73 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 256 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SEDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 258 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SIDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 259 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 260 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_STVEC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 261 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SCOUNTEREN", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 262 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_STVT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 263 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SENVCFG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 266 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSTATEEN0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 268 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSTATEEN1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 269 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSTATEEN2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 270 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSTATEEN3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 271 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSCRATCH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 320 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SEPC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 321 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SCAUSE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 322 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_STVAL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 323 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 324 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SNXTI", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 325 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SINTSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 326 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSCRATCHCSW", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 328 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SSCRATCHCSWL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 329 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_STIMECMP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 333 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_STIMECMPH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 349 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SATP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 384 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 512 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 516 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSTVEC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 517 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSSCRATCH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 576 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSEPC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 577 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSCAUSE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 578 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSTVAL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 579 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 580 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSTIMECMP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 589 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSTIMECMPH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 605 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VSATP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 640 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 768 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MISA", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 769 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MEDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 770 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MIDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 771 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 772 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MTVEC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 773 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCOUNTEREN", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 774 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MTVT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 775 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MENVCFG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 778 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 780 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 781 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 782 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 783 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATUSH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 784 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MENVCFGH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 794 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN0H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 796 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN1H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 797 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN2H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 798 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSTATEEN3H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 799 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCOUNTINHIBIT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 800 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 803 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 804 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 805 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 806 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 807 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 808 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 809 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 810 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 811 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT12", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 812 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT13", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 813 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT14", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 814 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT15", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 815 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT16", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 816 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT17", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 817 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT18", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 818 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT19", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 819 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT20", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 820 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT21", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 821 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT22", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 822 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT23", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 823 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT24", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 824 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT25", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 825 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT26", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 826 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT27", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 827 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT28", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 828 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT29", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 829 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT30", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 830 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT31", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 831 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSCRATCH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 832 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MEPC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 833 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCAUSE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 834 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MTVAL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 835 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 836 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MNXTI", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 837 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MINTSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 838 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSCRATCHCSW", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 840 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSCRATCHCSWL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 841 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MTINST", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 842 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MTVAL2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 843 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 928 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 929 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 930 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 931 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 932 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 933 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 934 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 935 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 936 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 937 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 938 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 939 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG12", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 940 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG13", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 941 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG14", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 942 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPCFG15", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 943 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 944 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 945 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 946 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 947 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 948 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 949 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 950 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 951 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 952 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 953 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 954 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 955 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR12", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 956 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR13", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 957 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR14", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 958 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR15", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 959 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR16", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 960 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR17", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 961 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR18", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 962 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR19", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 963 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR20", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 964 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR21", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 965 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR22", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 966 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR23", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 967 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR24", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 968 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR25", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 969 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR26", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 970 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR27", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 971 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR28", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 972 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR29", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 973 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR30", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 974 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR31", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 975 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR32", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 976 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR33", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 977 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR34", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 978 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR35", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 979 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR36", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 980 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR37", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 981 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR38", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 982 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR39", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 983 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR40", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 984 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR41", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 985 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR42", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 986 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR43", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 987 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR44", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 988 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR45", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 989 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR46", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 990 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR47", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 991 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR48", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 992 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR49", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 993 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR50", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 994 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR51", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 995 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR52", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 996 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR53", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 997 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR54", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 998 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR55", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 999 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR56", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1000 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR57", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1001 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR58", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1002 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR59", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1003 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR60", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1004 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR61", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1005 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR62", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1006 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_PMPADDR63", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1007 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SCONTEXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1448 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATUS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1536 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HEDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1538 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HIDELEG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1539 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1540 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HTIMEDELTA", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1541 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HCOUNTEREN", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1542 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HGEIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1543 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HENVCFG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1546 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1548 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1549 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1550 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1551 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HTIMEDELTAH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1557 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HENVCFGH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1562 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN0H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1564 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN1H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1565 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN2H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1566 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HSTATEEN3H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1567 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HTVAL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1603 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1604 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HVIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1605 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HTINST", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1610 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HGATP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1664 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HCONTEXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1704 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT3H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1827 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT4H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1828 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT5H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1829 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT6H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1830 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT7H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1831 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT8H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1832 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT9H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1833 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT10H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1834 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT11H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1835 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT12H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1836 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT13H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1837 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT14H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1838 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT15H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1839 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT16H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1840 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT17H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1841 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT18H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1842 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT19H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1843 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT20H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1844 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT21H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1845 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT22H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1846 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT23H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1847 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT24H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1848 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT25H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1849 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT26H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1850 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT27H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1851 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT28H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1852 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT29H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1853 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT30H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1854 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMEVENT31H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1855 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSECCFG", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1863 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSECCFGH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1879 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TSELECT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1952 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TDATA1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1953 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TDATA2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1954 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TDATA3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1955 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TINFO", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1956 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TCONTROL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1957 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCONTEXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1960 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MSCONTEXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1962 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_DCSR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1968 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_DPC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1969 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_DSCRATCH0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1970 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_DSCRATCH1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1971 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCYCLE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1280 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MINSTRET", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1278 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1277 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1276 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1275 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1274 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1273 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1272 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1271 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1270 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1269 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER12", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1268 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER13", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1267 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER14", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1266 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER15", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1265 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER16", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1264 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER17", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1263 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER18", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1262 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER19", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1261 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER20", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1260 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER21", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1259 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER22", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1258 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER23", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1257 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER24", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1256 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER25", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1255 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER26", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1254 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER27", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1253 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER28", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1252 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER29", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1251 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER30", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1250 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER31", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1249 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCYCLEH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1152 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MINSTRETH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1150 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER3H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1149 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER4H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1148 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER5H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1147 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER6H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1146 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER7H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1145 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER8H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1144 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER9H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1143 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER10H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1142 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER11H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1141 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER12H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1140 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER13H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1139 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER14H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1138 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER15H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1137 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER16H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1136 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER17H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1135 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER18H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1134 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER19H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1133 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER20H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1132 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER21H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1131 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER22H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1130 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER23H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1129 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER24H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1128 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER25H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1127 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER26H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1126 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER27H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1125 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER28H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1124 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER29H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1123 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER30H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1122 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHPMCOUNTER31H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1121 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_CYCLE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1024 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TIME", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1023 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_INSTRET", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1022 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1021 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1020 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1019 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1018 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1017 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1016 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1015 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1014 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1013 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER12", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1012 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER13", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1011 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER14", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1010 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER15", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1009 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER16", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1008 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER17", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1007 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER18", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1006 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER19", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1005 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER20", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1004 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER21", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1003 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER22", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1002 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER23", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1001 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER24", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1000 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER25", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -999 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER26", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -998 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER27", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -997 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER28", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -996 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER29", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -995 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER30", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -994 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER31", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -993 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -992 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VTYPE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -991 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_VLENB", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -990 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_CYCLEH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -896 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_TIMEH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -895 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_INSTRETH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -894 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER3H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -893 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER4H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -892 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER5H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -891 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER6H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -890 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER7H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -889 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER8H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -888 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER9H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -887 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER10H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -886 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER11H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -885 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER12H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -884 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER13H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -883 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER14H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -882 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER15H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -881 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER16H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -880 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER17H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -879 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER18H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -878 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER19H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -877 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER20H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -876 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER21H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -875 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER22H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -874 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER23H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -873 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER24H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -872 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER25H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -871 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER26H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -870 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER27H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -869 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER28H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -868 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER29H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -867 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER30H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -866 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HPMCOUNTER31H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -865 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_SCOUNTOVF", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -608 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_HGEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -494 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MVENDORID", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -239 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MARCHID", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -238 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MIMPID", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -237 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MHARTID", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -236 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CSR_MCONFIGPTR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -235 : i12, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_MISALIGNED_FETCH", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 0 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_FETCH_ACCESS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_ILLEGAL_INSTRUCTION", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 2 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_BREAKPOINT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 3 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_MISALIGNED_LOAD", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 4 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_LOAD_ACCESS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 5 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_MISALIGNED_STORE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 6 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_STORE_ACCESS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 7 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_USER_ECALL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 8 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_SUPERVISOR_ECALL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 9 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_VIRTUAL_SUPERVISOR_ECALL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 10 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_MACHINE_ECALL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 11 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_FETCH_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 12 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_LOAD_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 13 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_STORE_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 15 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_FETCH_GUEST_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 20 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_LOAD_GUEST_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 21 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_VIRTUAL_INSTRUCTION", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 22 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_CAUSE_STORE_GUEST_PAGE_FAULT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 23 : i8, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_UIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 2 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_HIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 4 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 8 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_UPIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 16 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SPIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 32 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_UBE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 64 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MPIE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 128 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SPP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 256 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_VS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1536 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MPP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 6144 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_FS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 24576 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_XS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 98304 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MPRV", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 131072 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SUM", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 262144 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MXR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 524288 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_TVM", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 1048576 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_TW", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 2097152 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_TSR", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 4194304 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS32_SD", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -2147483648 : i32, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_UXL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 12884901888 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SXL", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 51539607552 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_SBE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 68719476736 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MBE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 137438953472 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_GVA", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 274877906944 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS_MPV", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", 549755813888 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MSTATUS64_SD", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -9223372036854775808 : i64, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_PRV_U", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", false, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_PRV_S", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", true, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_PRV_H", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -2 : i2, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_PRV_M", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1 : i2, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_U_SOFT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", false, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_S_SOFT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", true, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_VS_SOFT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -2 : i2, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_M_SOFT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1 : i2, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_U_TIMER", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -4 : i3, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_S_TIMER", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -3 : i3, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_VS_TIMER", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -2 : i3, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_M_TIMER", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1 : i3, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_U_EXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -8 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_S_EXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -7 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_VS_EXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -6 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_M_EXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -5 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_S_GEXT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -4 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_COP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -4 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_IRQ_LCOF", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -3 : i4, []>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_USIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_U_SOFT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_SSIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_S_SOFT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_VSSIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_VS_SOFT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_MSIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_M_SOFT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_UTIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_U_TIMER", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_STIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_S_TIMER", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_VSTIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_VS_TIMER", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_MTIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_M_TIMER", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_UEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_U_EXT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_SEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_S_EXT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_VSEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_VS_EXT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_MEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_M_EXT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_SGEIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_S_GEXT", []>]>]>>]>
        coredsl.declaration<[], ["const"], [], <"int", "", #builtin.int<1>, 32 : i64, "">, [#coredsl.declarator<"RV_MIP_LCOFIP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "RV_IRQ_LCOF", []>]>]>>]>
      }
    }
    coredsl.isa<"InstructionSet", "RISCVBase", ["RISCVEncoding"]> {
      coredsl.section<"architectural_state", []> {
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"XLEN", [], [], none>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"INSTR_ALIGNMENT", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -4 : i3, []>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"RFS", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -32 : i6, []>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"fence", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", false, []>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"fencei", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", true, []>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"fencevmal", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -2 : i2, []>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"fencevmau", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1 : i2, []>]>>]>
        coredsl.declaration<["register"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"X", [#coredsl.expr<"reference", "RFS", []>], [#coredsl.attribute<"is_main_reg", []>], none>]>
        coredsl.declaration<["register"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"PC", [], [#coredsl.attribute<"is_pc", []>], none>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"ZERO", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", false, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"RA", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", true, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"SP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -2 : i2, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"GP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -1 : i2, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"TP", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -4 : i3, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -3 : i3, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -2 : i3, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -1 : i3, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -8 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -7 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A0", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -6 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -5 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -4 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -3 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -2 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -1 : i4, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -16 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"A7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -15 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S2", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -14 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -13 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -12 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -11 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -10 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S7", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -9 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S8", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -8 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S9", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -7 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S10", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -6 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"S11", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -5 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T3", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -4 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T4", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -3 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T5", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -2 : i5, []>]>]>>]>
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "&">, [#coredsl.declarator<"T6", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"int", -1 : i5, []>]>]>>]>
        coredsl.declaration<["extern"], [], [], <"int", "", #builtin.int<1>, 8 : i64, "">, [#coredsl.declarator<"MEM", [#coredsl.expr<"binary", "<<", [#coredsl.expr<"int", true, []>, #coredsl.expr<"reference", "XLEN", []>]>], [#coredsl.attribute<"is_main_mem", []>], none>]>
        coredsl.declaration<["extern"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"FENCE", [#coredsl.expr<"int", -8 : i4, []>], [], none>]>
        coredsl.declaration<["extern"], [], [], <"int", "", #builtin.int<1>, 8 : i64, "">, [#coredsl.declarator<"RES", [#coredsl.expr<"int", -8 : i4, []>], [], none>]>
        coredsl.declaration<["register"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"int", -1 : i2, []>, "">, [#coredsl.declarator<"PRIV", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -1 : i2, []>]>>]>
        coredsl.declaration<["register"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"DPC", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", false, []>]>>]>
      }
      coredsl.section<"functions", []> {
        coredsl.function<#builtin.int<1>, <"void", "", #builtin.int<-1>, none, "">, "raise", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"irq", [], [], none>>, #coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"mcause", [], [], none>>], []> {
        ^bb0:
        }
        coredsl.function<#builtin.int<1>, <"void", "", #builtin.int<-1>, none, "">, "leave", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"priv_lvl", [], [], none>>], []> {
        ^bb1:
        }
        coredsl.function<#builtin.int<1>, <"void", "", #builtin.int<-1>, none, "">, "wait", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"flag", [], [], none>>], []> {
        ^bb2:
        }
        coredsl.function<#builtin.int<1>, <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, "rv32i_fetch", [], []> {
        ^bb3:
        }
      }
    }
    coredsl.isa<"InstructionSet", "RV32I", ["RISCVBase"]> {
      coredsl.section<"architectural_state", []> {
        coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "XLEN", []>, #coredsl.expr<"int", -32 : i6, []>]>
      }
      coredsl.section<"functions", []> {
        coredsl.function<#builtin.int<0>, <"void", "", #builtin.int<-1>, none, "">, "raise", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"irq", [], [], none>>, #coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"mcause", [], [], none>>], []> {
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "DPC", []>, #coredsl.expr<"reference", "PC", []>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PRIV", []>, #coredsl.expr<"int", -1 : i2, []>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "mcause", []>]>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "RES", []>, #coredsl.expr<"int", false, []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, 8 : i64, "">, [#coredsl.expr<"reference", "irq", []>]>]>
        }
        coredsl.function<#builtin.int<0>, <"void", "", #builtin.int<-1>, none, "">, "leave", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"priv_lvl", [], [], none>>], []> {
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"reference", "DPC", []>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PRIV", []>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"int", -1 : i2, []>, "">, [#coredsl.expr<"reference", "priv_lvl", []>]>]>
        }
        coredsl.function<#builtin.int<0>, <"void", "", #builtin.int<-1>, none, "">, "wait", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 32 : i64, "">, #coredsl.declarator<"flag", [], [], none>>], []> {
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "RES", []>, #coredsl.expr<"int", false, []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, 8 : i64, "">, [#coredsl.expr<"reference", "flag", []>]>]>
        }
        coredsl.function<#builtin.int<0>, <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, "rv32i_fetch", [], []> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"addr", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"reference", "PC", []>]>>]>
          coredsl.return #coredsl.expr<"binary", "|", [#coredsl.expr<"binary", "|", [#coredsl.expr<"binary", "|", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "addr", []>]>, #coredsl.expr<"int", -1 : i8, []>]>]>, #coredsl.expr<"binary", "<<", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "addr", []>, #coredsl.expr<"int", true, []>]>]>, #coredsl.expr<"int", -1 : i8, []>]>]>, #coredsl.expr<"int", -8 : i4, []>]>]>, #coredsl.expr<"binary", "<<", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "addr", []>, #coredsl.expr<"int", -2 : i2, []>]>]>, #coredsl.expr<"int", -1 : i8, []>]>]>, #coredsl.expr<"int", -16 : i5, []>]>]>, #coredsl.expr<"binary", "<<", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "addr", []>, #coredsl.expr<"int", -1 : i2, []>]>]>, #coredsl.expr<"int", -1 : i8, []>]>]>, #coredsl.expr<"int", -8 : i5, []>]>]>
        }
      }
      coredsl.section<"instructions", []> {
        coredsl.instruction<"LUI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<31>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 55 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#05x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
            }
          }
        }
        coredsl.instruction<"AUIPC", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<31>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 23 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#08x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
            }
          }
        }
        coredsl.instruction<"JAL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<20>, #builtin.int<20>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"field", none, "imm", #builtin.int<19>, #builtin.int<12>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -17 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
              coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
            }
            coredsl.else {
              coredsl.if {
                coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"int", -4 : i3, []>]>]>
                }
              }
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
            }
          }
        }
        coredsl.instruction<"JALR", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -25 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm:#0x}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"new_pc", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "&", [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>, #coredsl.expr<"unary", "prefix:~", [#coredsl.expr<"int", 1 : i4, []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "new_pc", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
              coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
            }
            coredsl.else {
              coredsl.if {
                coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"int", -4 : i3, []>]>]>
                }
              }
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "&", [#coredsl.expr<"reference", "new_pc", []>, #coredsl.expr<"unary", "prefix:~", [#coredsl.expr<"int", 1 : i4, []>]>]>]>
            }
          }
        }
        coredsl.instruction<"BEQ", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "==", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"BNE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"BLT", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "<", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"BGE", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", ">=", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"BLTU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "<", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"BGEU", [#coredsl.attribute<"no_cont", []>, #coredsl.attribute<"cond", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<12>, #builtin.int<12>>, #coredsl.encoding<"field", none, "imm", #builtin.int<10>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<11>>, #coredsl.encoding<"value", -29 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rs2)}, {imm:#0x}"> {
          coredsl.if {
            coredsl.if_branch <"binary", ">=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]> {
              coredsl.if {
                coredsl.if_branch <"binary", "%", [#coredsl.expr<"reference", "imm", []>, #coredsl.expr<"reference", "INSTR_ALIGNMENT", []>]> {
                  coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_MISALIGNED_FETCH", []>]>
                }
                coredsl.else {
                  coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"binary", "+", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
                }
              }
            }
          }
        }
        coredsl.instruction<"LB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"load_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<1>, #coredsl.expr<"int", -8 : i4, []>, "">, [#coredsl.declarator<"res", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -8 : i4, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "load_address", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "res", []>]>]>
            }
          }
        }
        coredsl.instruction<"LH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"load_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<1>, #coredsl.expr<"int", -16 : i5, []>, "">, [#coredsl.declarator<"res", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -16 : i5, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "load_address", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "res", []>]>]>
            }
          }
        }
        coredsl.instruction<"LW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"load_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<1>, #coredsl.expr<"int", -32 : i6, []>, "">, [#coredsl.declarator<"res", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -32 : i6, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "load_address", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "res", []>]>]>
            }
          }
        }
        coredsl.instruction<"LBU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"load_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"int", -8 : i4, []>, "">, [#coredsl.declarator<"res", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"int", -8 : i4, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "load_address", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "res", []>]>]>
            }
          }
        }
        coredsl.instruction<"LHU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"load_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"int", -16 : i5, []>, "">, [#coredsl.declarator<"res", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"int", -16 : i5, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "load_address", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "res", []>]>]>
            }
          }
        }
        coredsl.instruction<"SB", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"store_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "store_address", []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -8 : i4, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
        }
        coredsl.instruction<"SH", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"store_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "store_address", []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -16 : i5, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
        }
        coredsl.instruction<"SW", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<5>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "imm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 35 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs2)}, {imm}({name(rs1)})"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"store_address", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "MEM", []>, #coredsl.expr<"reference", "store_address", []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"int", -32 : i6, []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
        }
        coredsl.instruction<"ADDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>
            }
          }
        }
        coredsl.instruction<"SLTI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"conditional", none, [#coredsl.expr<"binary", "<", [#coredsl.expr<"cast", "signed", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>, #coredsl.expr<"int", true, []>, #coredsl.expr<"int", false, []>]>]>
            }
          }
        }
        coredsl.instruction<"SLTIU", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"conditional", none, [#coredsl.expr<"binary", "<", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>, #coredsl.expr<"int", true, []>, #coredsl.expr<"int", false, []>]>]>
            }
          }
        }
        coredsl.instruction<"XORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "^", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"ORI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "|", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"ANDI", [], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {imm}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"cast", "signed", [#coredsl.expr<"reference", "imm", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SLLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "<<", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "shamt", []>]>]>
            }
          }
        }
        coredsl.instruction<"SRLI", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", ">>", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "shamt", []>]>]>
            }
          }
        }
        coredsl.instruction<"SRAI", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "shamt", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 19 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {shamt}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", ">>", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<1>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"reference", "shamt", []>]>]>
            }
          }
        }
        coredsl.instruction<"ADD", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "+", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SUB", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "-", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SLL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "<<", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "-", [#coredsl.expr<"reference", "XLEN", []>, #coredsl.expr<"int", true, []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SLT", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"conditional", none, [#coredsl.expr<"binary", "<", [#coredsl.expr<"cast", "signed", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"cast", "signed", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>, #coredsl.expr<"int", true, []>, #coredsl.expr<"int", false, []>]>]>
            }
          }
        }
        coredsl.instruction<"SLTU", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"conditional", none, [#coredsl.expr<"binary", "<", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"int", true, []>, #coredsl.expr<"int", false, []>]>]>
            }
          }
        }
        coredsl.instruction<"XOR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -4 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "^", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SRL", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", ">>", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "-", [#coredsl.expr<"reference", "XLEN", []>, #coredsl.expr<"int", true, []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"SRA", [], [#coredsl.encoding<"value", 32 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", ">>", [#coredsl.expr<"cast", "signed", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "-", [#coredsl.expr<"reference", "XLEN", []>, #coredsl.expr<"int", true, []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"OR", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "|", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"AND", [], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rs2", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 51 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {name(rs1)}, {name(rs2)}"> {
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs2", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>]>
            }
          }
        }
        coredsl.instruction<"FENCE", [], [#coredsl.encoding<"field", none, "fm", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "pred", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "succ", #builtin.int<3>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 15 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{pred}, {succ} ({fm} , {name(rs1)}, {name(rd)})"> {
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "FENCE", []>, #coredsl.expr<"reference", "fence", []>]>, #coredsl.expr<"binary", "|", [#coredsl.expr<"binary", "<<", [#coredsl.expr<"reference", "pred", []>, #coredsl.expr<"int", -4 : i3, []>]>, #coredsl.expr<"reference", "succ", []>]>]>
        }
        coredsl.instruction<"ECALL", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 0 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"int", -5 : i4, []>]>
        }
        coredsl.instruction<"EBREAK", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 1 : i12, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_BREAKPOINT", []>]>
        }
        coredsl.instruction<"MRET", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 24 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 2 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "leave", [#coredsl.expr<"int", -1 : i2, []>]>
        }
        coredsl.instruction<"WFI", [], [#coredsl.encoding<"value", 8 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 5 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "wait", [#coredsl.expr<"int", true, []>]>
        }
      }
    }
    coredsl.isa<"InstructionSet", "Zicsr", ["RISCVBase"]> {
      coredsl.section<"architectural_state", []> {
        coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, 32 : i64, "">, [#coredsl.declarator<"CSR_SIZE", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"int", -4096 : i13, []>]>>]>
        coredsl.declaration<["extern"], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"CSR", [#coredsl.expr<"reference", "CSR_SIZE", []>], [], none>]>
      }
      coredsl.section<"functions", []> {
        coredsl.function<#builtin.int<0>, <"bool", "", #builtin.int<0>, 1 : i64, "">, "extension_enabled", [#coredsl.parameter<#coredsl.type<"int", "", #builtin.int<1>, 8 : i64, "">, #coredsl.declarator<"extension", [], [], none>>], []> {
          coredsl.return #coredsl.expr<"binary", "&", [#coredsl.expr<"binary", ">>", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "RV_CSR_MISA", []>]>, #coredsl.expr<"binary", "-", [#coredsl.expr<"reference", "extension", []>, #coredsl.expr<"char", 65 : i8, []>]>]>, #coredsl.expr<"int", true, []>]>
        }
      }
      coredsl.section<"instructions", []> {
        coredsl.instruction<"CSRRW", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {name(rs1)}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrs1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"reference", "xrs1", []>]>
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
            coredsl.else {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"reference", "xrs1", []>]>
            }
          }
        }
        coredsl.instruction<"CSRRS", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {name(rs1)}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrs1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"binary", "|", [#coredsl.expr<"reference", "xrd", []>, #coredsl.expr<"reference", "xrs1", []>]>]>
            }
          }
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
          }
        }
        coredsl.instruction<"CSRRC", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {name(rs1)}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrs1", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"reference", "RFS", []>]>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"reference", "rs1", []>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"reference", "xrd", []>, #coredsl.expr<"unary", "prefix:~", [#coredsl.expr<"reference", "xrs1", []>]>]>]>
            }
          }
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
          }
        }
        coredsl.instruction<"CSRRWI", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "zimm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -3 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {zimm:#0x}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "zimm", []>]>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
          }
        }
        coredsl.instruction<"CSRRSI", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "zimm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -2 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {zimm:#0x}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"reference", "zimm", []>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"binary", "|", [#coredsl.expr<"reference", "xrd", []>, #coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "zimm", []>]>]>]>
            }
          }
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
          }
        }
        coredsl.instruction<"CSRRCI", [], [#coredsl.encoding<"field", none, "csr", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "zimm", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rd)}, {csr}, {zimm:#0x}"> {
          coredsl.declaration<[], [], [], <"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.declarator<"xrd", [], [], #coredsl.initializer<"expr", none, [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>]>>]>
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"reference", "zimm", []>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "CSR", []>, #coredsl.expr<"reference", "csr", []>]>, #coredsl.expr<"binary", "&", [#coredsl.expr<"reference", "xrd", []>, #coredsl.expr<"unary", "prefix:~", [#coredsl.expr<"cast", #coredsl.type<"int", "", #builtin.int<0>, #coredsl.expr<"reference", "XLEN", []>, "">, [#coredsl.expr<"reference", "zimm", []>]>]>]>]>
            }
          }
          coredsl.if {
            coredsl.if_branch <"binary", "!=", [#coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>, #coredsl.expr<"int", false, []>]> {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "X", []>, #coredsl.expr<"binary", "%", [#coredsl.expr<"reference", "rd", []>, #coredsl.expr<"reference", "RFS", []>]>]>, #coredsl.expr<"reference", "xrd", []>]>
            }
          }
        }
      }
    }
    coredsl.isa<"InstructionSet", "Zifencei", ["RISCVBase"]> {
      coredsl.section<"instructions", []> {
        coredsl.instruction<"FENCE_I", [#coredsl.attribute<"flush", []>], [#coredsl.encoding<"field", none, "imm", #builtin.int<11>, #builtin.int<0>>, #coredsl.encoding<"field", none, "rs1", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 1 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"field", none, "rd", #builtin.int<4>, #builtin.int<0>>, #coredsl.encoding<"value", 15 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", "{name(rs1)}, {name(rd)}, {imm}"> {
          coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"index", none, [#coredsl.expr<"reference", "FENCE", []>, #coredsl.expr<"reference", "fencei", []>]>, #coredsl.expr<"reference", "imm", []>]>
        }
      }
    }
    coredsl.isa<"InstructionSet", "RVNMode", ["RISCVBase"]> {
      coredsl.section<"instructions", []> {
        coredsl.instruction<"URET", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 0 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 2 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "leave", [#coredsl.expr<"int", false, []>]>
        }
      }
    }
    coredsl.isa<"InstructionSet", "RVSMode", ["RISCVBase"]> {
      coredsl.section<"instructions", []> {
        coredsl.instruction<"SRET", [#coredsl.attribute<"no_cont", []>], [#coredsl.encoding<"value", 8 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 2 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.expr_stmt <"call", "leave", [#coredsl.expr<"int", true, []>]>
        }
      }
    }
    coredsl.isa<"InstructionSet", "RVDebug", ["RISCVBase"]> {
      coredsl.section<"instructions", []> {
        coredsl.instruction<"DRET", [], [#coredsl.encoding<"value", 61 : i7, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -14 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i3, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", 0 : i5, "", #builtin.int<-1>, #builtin.int<-1>>, #coredsl.encoding<"value", -13 : i7, "", #builtin.int<-1>, #builtin.int<-1>>], "", ""> {
          coredsl.if {
            coredsl.if_branch <"binary", "<", [#coredsl.expr<"reference", "PRIV", []>, #coredsl.expr<"int", -4 : i3, []>]> {
              coredsl.expr_stmt <"call", "raise", [#coredsl.expr<"int", false, []>, #coredsl.expr<"reference", "RV_CAUSE_ILLEGAL_INSTRUCTION", []>]>
            }
            coredsl.else {
              coredsl.expr_stmt <"assignment", "=", [#coredsl.expr<"reference", "PC", []>, #coredsl.expr<"reference", "DPC", []>]>
              coredsl.expr_stmt <"assignment", "&=", [#coredsl.expr<"reference", "PRIV", []>, #coredsl.expr<"int", 3 : i4, []>]>
            }
          }
        }
      }
    }
  }
}
