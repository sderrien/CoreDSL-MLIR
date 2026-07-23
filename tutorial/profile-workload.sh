#!/usr/bin/env sh
# Profile one ELF workload and write JSON, Markdown, and HTML gamma reports.

set -eu

if [ "$#" -ne 2 ]; then
  echo "usage: $0 <program.elf> <report-name>" >&2
  exit 2
fi

# shellcheck disable=SC1091
. "$(dirname "$0")/common.sh"

ELF=$(CDPATH= cd -- "$(dirname -- "$1")" && pwd)/$(basename -- "$1")
REPORT_NAME=$2
cd "${REPOSITORY_ROOT}"

make -C "${TUTORIAL_OUTPUT}/sim/iss" profile-run \
  PROFILE_ELF="${ELF}" \
  SPECHLS_OPT="${SPECHLS_OPT}" \
  SPECHLS_TRANSLATE="${SPECHLS_TRANSLATE}" \
  CXX="${CLANGXX}" \
  AP_INT_INCLUDE="${AP_INT_INCLUDE}" \
  SPECHLS_SUPPORT_INCLUDE="${SPECHLS_SUPPORT_INCLUDE}"
coredsl-cli -synthesis "${ISA_DESCRIPTION}" --isa SIMD128 \
  --simulator "${TUTORIAL_OUTPUT}/sim" \
  --output "${TUTORIAL_OUTPUT}/synthesis/${REPORT_NAME}"
