#!/usr/bin/env sh
# Shared environment and path definitions for the executable SIMD128 tutorial.

set -eu

TUTORIAL_DIR=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE:-$0}")" && pwd)
REPOSITORY_ROOT=$(CDPATH= cd -- "${TUTORIAL_DIR}/.." && pwd)
TUTORIAL_OUTPUT="${TUTORIAL_DIR}/output"
COREDSL_ROOT=${REPOSITORY_ROOT}
export COREDSL_ROOT TUTORIAL_OUTPUT

# Keep the tutorial's generated LLVM build separate from normal project builds.
LLVM_BUILD_DIR=${LLVM_BUILD_DIR:-${TUTORIAL_OUTPUT}/llvm-build}
export LLVM_BUILD_DIR
mkdir -p "${TUTORIAL_OUTPUT}"

# shellcheck disable=SC1091
. "${REPOSITORY_ROOT}/settings.sh"

ISA_DESCRIPTION="${REPOSITORY_ROOT}/test/inputs/rv32i/SIMD128.core_desc"
SIMD128_ASSEMBLY="${REPOSITORY_ROOT}/test/inputs/rv32i/SIMD128_program.s"
export SPECHLS_OPT="${SPECHLS_OPT:-${HOME}/LOTR/setup/spechls-circt/build/bin/spechls-opt}"
export SPECHLS_TRANSLATE="${SPECHLS_TRANSLATE:-${HOME}/LOTR/setup/spechls-circt/build/bin/spechls-translate}"
CLANGXX="${CLANGXX:-${HOME}/.local/bin/clang++}"
AP_INT_INCLUDE="${AP_INT_INCLUDE:-${HOME}/OpenHLS/library/include}"
SPECHLS_SUPPORT_INCLUDE="${SPECHLS_SUPPORT_INCLUDE:-${HOME}/LOTR/setup/spechls-circt/codegen}"
