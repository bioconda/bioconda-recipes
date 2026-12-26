#!/bin/bash
set -euxo pipefail

# The static and the shared libraries, side by side, with the headers, the
# CMake package, and the pkg-config files; the shared build installs last, so
# that its pkg-config file, which serves both types, is the one kept. On
# x86-64, the libraries compile their tables for x86-64-v3 (AVX2) and for
# x86-64-v4 (AVX-512), and run the latter on CPUs with AVX-512; on AArch64,
# they compile them for the toolchain's baseline, with NEON. The tests and the
# examples stay out of the builds.
for shared in OFF ON; do
    cmake -S . -B build-${shared} ${CMAKE_ARGS} \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
        -DCMAKE_INSTALL_LIBDIR=lib \
        -DBUILD_SHARED_LIBS=${shared} \
        -DKACHE_HASH_ARCH=dispatch \
        -DKACHE_HASH_BUILD_TESTS=OFF \
        -DKACHE_HASH_BUILD_EXAMPLES=OFF
    cmake --build build-${shared} --parallel "${CPU_COUNT}"
    cmake --install build-${shared}
done
