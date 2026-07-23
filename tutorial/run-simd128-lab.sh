#!/usr/bin/env sh
# Run the complete SIMD128 tutorial flow and profile its self-checking ELF.

set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
"${SCRIPT_DIR}/build-toolchain.sh"
"${SCRIPT_DIR}/build-simd128-elf.sh"
"${SCRIPT_DIR}/build-simulator.sh"
"${SCRIPT_DIR}/profile-workload.sh" "${SCRIPT_DIR}/output/build/simd128.elf" simd128-self-check
