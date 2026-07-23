#!/usr/bin/env sh
# Assemble and link the checked-in SIMD128 self-checking workload.

set -eu

# shellcheck disable=SC1091
. "$(dirname "$0")/common.sh"

cd "${REPOSITORY_ROOT}"
mkdir -p "${TUTORIAL_OUTPUT}/build"
"${LLVM_BUILD_DIR}/bin/llvm-mc" -triple=riscv32 -mattr=+xsimd128 -filetype=obj "${SIMD128_ASSEMBLY}" -o "${TUTORIAL_OUTPUT}/build/simd128.o"
"$(command -v ld.lld)" -m elf32lriscv -e _start -Ttext=0 "${TUTORIAL_OUTPUT}/build/simd128.o" -o "${TUTORIAL_OUTPUT}/build/simd128.elf"
"${LLVM_BUILD_DIR}/bin/llvm-objdump" -d --mattr=+xsimd128 "${TUTORIAL_OUTPUT}/build/simd128.elf"
