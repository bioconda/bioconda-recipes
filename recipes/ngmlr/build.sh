#!/bin/bash
set -xe

export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"

mkdir -p "${PREFIX}/bin"

if [[ "$(uname -m)" == "aarch64" ]]; then
	cp -rf ${RECIPE_DIR}/Logging.cpp src/Logging.cpp
fi

if [[ `uname -s` == "Darwin" ]]; then
	export CONFIG_ARGS="-DCMAKE_FIND_FRAMEWORK=NEVER -DCMAKE_FIND_APPBUNDLE=NEVER"
	# {{ stdlib('c') }} pulls in conda-forge's macosx_deployment_target package,
	# whose activation forces MACOSX_DEPLOYMENT_TARGET=10.13. That enables sized
	# deallocation, i.e. calls to operator delete(void*, size_t), which the 10.9 SDK
	# used by the bioconda build hosts does not provide (its libc++abi.dylib only
	# exports the unsized forms), so linking fails with undefined __ZdlPvm/__ZdaPvm.
	# Stay at the deployment target conda-build itself sets (see CMAKE_ARGS/CPPFLAGS).
	if [[ "${target_platform}" == "osx-64" ]]; then
		export MACOSX_DEPLOYMENT_TARGET=10.9
	fi
else
	export CONFIG_ARGS=""
fi

cmake -S . -B build -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
	-DCMAKE_BUILD_TYPE=RELEASE -DSTATIC=OFF \
	-DCMAKE_EXE_LINKER_FLAGS="-L${PREFIX}/lib" \
	-DCMAKE_CXX_COMPILER="${CXX}" -DCMAKE_CXX_FLAGS="${CXXFLAGS}" \
	-DCMAKE_C_COMPILER="${CC}" -DCMAKE_C_FLAGS="${CFLAGS}" \
	-Wno-dev -Wno-deprecated --no-warn-unused-cli \
	"${CONFIG_ARGS}"

cmake --build build --clean-first --target install -j "${CPU_COUNT}"
