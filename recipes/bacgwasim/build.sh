#!/bin/bash
set -euo pipefail

# Bundled, modified SimBac (third_party/simbac) -> $PREFIX/bin/bacgwasim-simbac
make -C third_party/simbac install PREFIX="${PREFIX}" CXX="${CXX}" \
    CXXFLAGS="${CXXFLAGS} -O3" CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include" \
    LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"

${PYTHON} -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv
