.text
.globl _start
_start:
    # The data block begins at 0x80 in this small flat executable image.
    addi x10, x0, 128
    vload q1, 0(x10)
    vload q2, 16(x10)
    vadd.b q3, q1, q2
    vamsk.b x5, q3
    addi x6, x0, -1
    srli x6, x6, 16
    bne x5, x6, fail

    # shufps-style 0x1b selects q1 lanes 3, 2 then q2 lanes 1, 0.
    vshuffle q4, q1, q2, 0x1b
    vamsk.w x5, q4
    addi x6, x0, 3
    bne x5, x6, fail
    vstore q4, 32(x10)

    addi x10, x0, 0
    ecall
fail:
    addi x10, x0, 1
    ecall

.org 128
input_q1:
    .byte 128, 128, 128, 128, 128, 128, 128, 128
    .byte 128, 128, 128, 128, 128, 128, 128, 128
input_q2:
    .zero 16
