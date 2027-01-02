#!/bin/bash

set -euo pipefail

mkdir -p "${PREFIX}/bin"

export C_INCLUDE_PATH="${PREFIX}/include:${PREFIX}/include/bam"
export INCLUDE_PATH="${PREFIX}/include"
export LIBRARY_PATH="${PREFIX}/lib"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export CFLAGS="${CFLAGS} -O3 -I${PREFIX}/include"

#./install_deps.sh

make CC="${CC}" HTS_PATH="${PREFIX}" ZLIB_PATH="${PREFIX}" -j"${CPU_COUNT}"
make install CC="${CC}" HTS_PATH="${PREFIX}" ZLIB_PATH="${PREFIX}"
install -v -m 0755 bin/* "${PREFIX}/bin"
