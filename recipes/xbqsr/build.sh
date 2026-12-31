#!/bin/bash
set -exo pipefail

# Filter out GCC-only flags injected by conda's gcc activation when driving Clang via acpp
CLEAN_CXXFLAGS="${CXXFLAGS//-fno-merge-constants/}"

# Cap parallel Clang/SSCP jobs to avoid OOM on memory-constrained CI runners
JOBS="${CPU_COUNT:-2}"
if [ "${JOBS}" -gt 4 ]; then
    JOBS=4
fi

cmake -S . -B build -G Ninja \
    ${CMAKE_ARGS} \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_COMPILER="${CC}" \
    -DCMAKE_CXX_COMPILER="${PREFIX}/bin/acpp" \
    -DCMAKE_CXX_FLAGS="${CLEAN_CXXFLAGS} --gcc-toolchain=${BUILD_PREFIX}" \
    -DBQSR_USE_ADAPTIVECPP=ON \
    -DBQSR_USE_ONEAPI_SYCL_FLAGS=OFF \
    -DACPP_TARGETS=generic \
    -DAdaptiveCpp_DIR="${PREFIX}/lib/cmake/AdaptiveCpp"

cmake --build build --parallel "${JOBS}"

mkdir -p "${PREFIX}/bin"
install -Dm755 build/bqsr "${PREFIX}/bin/bqsr"
ln -sf bqsr "${PREFIX}/bin/xbqsr"
