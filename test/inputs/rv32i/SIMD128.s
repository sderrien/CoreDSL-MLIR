# Packed byte, halfword, and word SIMD operations over q0-q31.
vload q1, 0(x10)
vload q2, 16(x10)
vadd.b q3, q1, q2
vadd.h q4, q3, q2
vadd.w q5, q4, q1
vmul.b q6, q5, q1
vmul.h q7, q6, q2
vmul.w q8, q7, q1
# SSE shufps control 0x1b: a[3], a[2], b[1], b[0].
vshuffle q9, q7, q8, 0x1b
vamsk.b x11, q9
vamsk.h x12, q9
vamsk.w x13, q9
vstore q9, 32(x10)
