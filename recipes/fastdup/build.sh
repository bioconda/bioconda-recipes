#!/bin/bash
set -ex

export LIBRARY_PATH="${PREFIX}/lib"
export CPATH="${PREFIX}/include"
export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export CXXFLAGS="${CXXFLAGS} -O3"

osx_cmake_args=()
if [[ "${target_platform}" == "osx-64" ]]; then
    export CXXFLAGS="${CXXFLAGS} -fno-sized-deallocation"
    osx_cmake_args=("-DCMAKE_OSX_SYSROOT=$(xcrun --sdk macosx --show-sdk-path)"
                    "-DCMAKE_OSX_DEPLOYMENT_TARGET=11.0")
fi

mkdir -p "$PREFIX/bin"

cmake -S . -B build -DCMAKE_INSTALL_PREFIX="${PREFIX}" -DCMAKE_BUILD_TYPE=Release \
	-DEXTRA_FLAGS="${EXTRA_FLAGS}" -DCMAKE_CXX_COMPILER="${CXX}" \
	-DCMAKE_CXX_FLAGS="${CXXFLAGS}" -DCMAKE_C_COMPILER="${CC}" \
	-DCMAKE_C_FLAGS="${CFLAGS}" -Wno-dev -Wno-deprecated --no-warn-unused-cli \
	"${CONFIG_ARGS}" "${osx_cmake_args[@]}"
cmake --build build --clean-first --target install -j "${CPU_COUNT}"

install -v -m 0755 build/bin/* "$PREFIX/bin"
