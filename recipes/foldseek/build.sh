#!/bin/bash

ARCH_BUILD=""
case $(uname -m) in
    x86_64) ARCH_BUILD="-DHAVE_AVX2=1 -DGGML_METAL=OFF" ;;
    arm64|aarch64) ARCH_BUILD="-DHAVE_ARM8=1" ;;
esac

CUDA=0
case $(uname -s) in
    Linux) CUDA=1 ;;
    Darwin) CUDA=0 ;;
esac

if [ $(uname -s) = "Darwin" ] && [ $(uname -m) = "arm64" ]; then
    export MACOSX_DEPLOYMENT_TARGET=10.15
    export MACOSX_SDK_VERSION=10.15
    # make sure MetalKit.framework is not removed
    export LDFLAGS=$(echo "${LDFLAGS}" | sed "s/-Wl,-dead_strip_dylibs//g")
fi

if [ "${CUDA}" = 1 ]; then
    # nvcc and cudart come from the build env (CUDA 12.9), cuBLAS from the host env (12.6, newer cuBLAS needs glibc 2.28).
    # The host env also has older CUDA headers, which the nvcc activation puts first with -I. Demote them to -isystem so the build env headers are found first.
    CUDA_TARGET_DIR=$(cd "${BUILD_PREFIX}" && ls -d targets/*-linux)
    HOST_CUDA_INCLUDE="${PREFIX}/${CUDA_TARGET_DIR}/include"
    export CXXFLAGS="${CXXFLAGS//-I${HOST_CUDA_INCLUDE}/-isystem ${HOST_CUDA_INCLUDE}}"
    export NVCC_APPEND_FLAGS="${NVCC_APPEND_FLAGS//-I${HOST_CUDA_INCLUDE}/-isystem ${HOST_CUDA_INCLUDE}}"
    CUDA_BUILD="-DCUDA_cudart_static_LIBRARY=${BUILD_PREFIX}/${CUDA_TARGET_DIR}/lib/libcudart_static.a -DCUDA_culibos_LIBRARY=${BUILD_PREFIX}/${CUDA_TARGET_DIR}/lib/libculibos.a"
fi

if [ -z "${ARCH_BUILD}" ]; then
    echo "Invalid architecture"
    exit 1
fi

mkdir build
cd build
cmake -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="${PREFIX}" -DHAVE_TESTS=0 -DHAVE_MPI=0 ${ARCH_BUILD} -DVERSION_OVERRIDE="${PKG_VERSION}" \
    -DCMAKE_CUDA_ARCHITECTURES="75-real;80-real;86-real;89-real;90;100-real;103-real;120-real;121-real" -DENABLE_CUDA=${CUDA} ${CUDA_BUILD} ..
make -j${CPU_COUNT} ${VERBOSE_CM}
make install
