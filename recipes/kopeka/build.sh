#!/usr/bin/env bash
set -xeuo pipefail

# Handle native and cross-compiled ARM64 builds for vendored libminimap2
MM2_ARCH_FLAGS=""
case "${target_platform:-$(uname -m)}" in
    linux-aarch64|osx-arm64|aarch64|arm64)
        MM2_ARCH_FLAGS="arm_neon=1 aarch64=1"
        ;;
esac

# Build vendored libminimap2 with conda's C compiler and archiver
make -C third_party/minimap2 -j"${CPU_COUNT}" \
    CC="${CC}" \
    AR="${AR}" \
    CFLAGS="${CFLAGS} -g -Wall -O2 -Wc++-compat -I${PREFIX}/include" \
    ${MM2_ARCH_FLAGS} \
    libminimap2.a

# Allow C++17 std::filesystem on older osx-64 deployment targets (conda-forge KB)
if [[ "${target_platform:-}" == osx-* ]]; then
    CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
fi

# Build and install kopeka
export CONDA_PREFIX="${PREFIX}"
make -j"${CPU_COUNT}" \
    CXX="${CXX}" \
    PREFIX="${PREFIX}" \
    EXTRA_CXXFLAGS="${CXXFLAGS} -I${PREFIX}/include" \
    EXTRA_LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"

make install PREFIX="${PREFIX}"
