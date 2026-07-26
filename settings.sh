#!/usr/bin/env sh
# Source this file to use the CoreDSL source-tree command-line tools.

_coredsl_root=${COREDSL_ROOT:-$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE:-$0}")" && pwd)}
case ":${PATH}:" in
  *":${_coredsl_root}/tools:"*) ;;
  *) export PATH="${_coredsl_root}/tools:${PATH}" ;;
esac
export LLVM_SOURCE_DIR="${LLVM_SOURCE_DIR:-${_coredsl_root}/../llvm-20.0/llvm}"
export LLVM_BUILD_DIR="${LLVM_BUILD_DIR:-${_coredsl_root}/build}"
# Keep generated SpecHLS optimization on the tested CIRCT build instead of a
# potentially incompatible system or user-local spechls-opt installation.
export SPECHLS_OPT="${SPECHLS_OPT:-${HOME}/LOTR/setup/spechls-circt/build/bin/spechls-opt}"
# The LOTR package is the single SpecHLS xDSL implementation; place it before
# OpenHLS so CoreDSL and task extraction construct the same operation classes.
export PYTHONPATH="${_coredsl_root}/../LOTR/spechls-circt/xdsl:${_coredsl_root}/..:${_coredsl_root}/../OpenHLS${PYTHONPATH:+:${PYTHONPATH}}"
unset _coredsl_root
