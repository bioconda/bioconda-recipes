#!/usr/bin/env bash
set -ex

cd "${SRC_DIR}"

echo "CXX is: ${CXX:-'(not set)'}"
echo "PREFIX is: ${PREFIX}"
echo "CPU_COUNT is: ${CPU_COUNT:-1}"

export CFLAGS="${CFLAGS:-} -I${PREFIX}/include"
export CXXFLAGS="${CXXFLAGS:-} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS:-} -L${PREFIX}/lib"

make clean || true

make USE_CONDA=1 BUILD=release PREFIX="${PREFIX}" \
     EXTRA_CFLAGS="-I${PREFIX}/include" EXTRA_LDFLAGS="-L${PREFIX}/lib" \
     -j"${CPU_COUNT}"

mkdir -p "${PREFIX}/bin"
install -m 0755 build/svarp "${PREFIX}/bin/svarp"

# wtdbg2 and wtpoa-cns come from the wtdbg package (run requirement); svarp looks them up by these names.
