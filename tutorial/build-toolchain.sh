#!/usr/bin/env sh
# Generate and build the LLVM assembler/disassembler extension for SIMD128.

set -eu

# shellcheck disable=SC1091
. "$(dirname "$0")/common.sh"

cd "${REPOSITORY_ROOT}"
coredsl-cli -toolchain "${ISA_DESCRIPTION}" --isa SIMD128 --jobs "${JOBS:-2}" \
  --output "${TUTORIAL_OUTPUT}/toolchain"
