#!/usr/bin/env sh
# Generate the 16 MiB SIMD128 C ISS and SpecHLS simulator workspace.

set -eu

# shellcheck disable=SC1091
. "$(dirname "$0")/common.sh"

cd "${REPOSITORY_ROOT}"
coredsl-cli -simulator "${ISA_DESCRIPTION}" --isa SIMD128 --output "${TUTORIAL_OUTPUT}/sim"
cc -std=c11 -O2 "${TUTORIAL_OUTPUT}/sim/iss/iss.c" "${TUTORIAL_OUTPUT}/sim/iss/elf_harness.c" -o "${TUTORIAL_OUTPUT}/sim/iss/elf-runner"
"${TUTORIAL_OUTPUT}/sim/iss/elf-runner" "${TUTORIAL_OUTPUT}/build/simd128.elf" 100 16777216
