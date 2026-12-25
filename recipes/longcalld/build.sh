#!/usr/bin/env bash
set -euo pipefail

export LC_ALL=C
case "${target_platform}" in
    linux-64|osx-64) arch=x86_64 ;;
    linux-aarch64)   arch=aarch64 ;;
    osx-arm64)       arch=arm64 ;;
    *) echo "Unsupported target: ${target_platform}" >&2; exit 1 ;;
esac

configure_flags=""
if [[ "${CONDA_BUILD_CROSS_COMPILATION:-0}" == 1 ]]; then
    configure_flags="--build=${BUILD} --host=${HOST}"
fi

# HTSlib only generates this header in a Git checkout of HTScodecs.
codecs=htslib/htscodecs
header="$codecs/htscodecs/version.h"
if ! grep -qs '^#define HTSCODECS_VERSION_TEXT ' "$header"; then
    version=$(sed -n 's/^AC_INIT(htscodecs, *\([0-9.]*\)).*/\1/p' "$codecs/configure.ac")
    : "${version:?Cannot determine bundled HTScodecs version}"
    printf '#define HTSCODECS_VERSION_TEXT "%s"\n' "$version" > "$header"
fi

make -j"${CPU_COUNT:-1}" \
    PREFIX="${PREFIX}" DEP_PREFIX="${PREFIX}" UNAME_M="${arch}" \
    EXTRA_CFLAGS="${CFLAGS:-}" EXTRA_CXXFLAGS="${CXXFLAGS:-}" \
    HTSLIB_CONFIGURE_FLAGS="${configure_flags}"
