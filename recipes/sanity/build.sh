#!/bin/bash
set -euxo pipefail

# These come after conda's own -O2 and -march, and after those of the Makefile, so they are the ones used.
# x86-64-v3 (AVX2) fits twice as fast as conda's default x86-64 baseline.
ARCH=""
if [ "$(uname -m)" = x86_64 ]; then
    ARCH="-march=x86-64-v3"
fi
export CXXFLAGS="${CXXFLAGS} -O3 ${ARCH}"

if [ "$(uname -s)" = Darwin ]; then
    # Floating-point std::to_chars and std::from_chars are in conda's libc++, which the package runs with,
    # but not in the system libc++ of the deployment target, which the headers check against.
    export CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
fi

GPU_ARGS="GPU=0"
if [ "$(uname -s)" = Linux ] && [ "$(uname -m)" = x86_64 ]; then
    CUDA_LIBDIR=$(dirname "$(find "${BUILD_PREFIX}/targets" -name libcudart_static.a | head -n 1)")
    GPU_ARGS="GPU=1 CUDA_LIBDIR=${CUDA_LIBDIR}"
fi

cd src
# Installs Sanity, Sanity_distance and Sanity_gene_correlation in ${PREFIX}/bin
make -j"${CPU_COUNT}" install ARCH_FLAG= ${GPU_ARGS}
