#!/bin/bash
set -euo pipefail
# Build outside the checkout so repeated installs leave the original sources intact.
builddir=$(mktemp -d)
trap 'rm -rf -- "$builddir"' EXIT
cp -R native mitoweaver third_party pyproject.toml LICENSE README.md "$builddir/"
cd "$builddir"
# mw-build: the lossless graph builder
make -B -C native CXX="${CXX}" CXXFLAGS="${CXXFLAGS:-} -O2 -std=c++17" LDFLAGS="${LDFLAGS:-}"
install -d "${PREFIX}/bin" "${PREFIX}/share/mitoweaver"
install -m 755 native/mw-build "${PREFIX}/bin/mw-build"
# mw-oatk: the pinned Oatk fork (installed under its own name, beside any upstream oatk)
make -B -C third_party/oatk/src CC="${CC}" CFLAGS="${CFLAGS:-} -O3 -Wno-unused-function" LIBS="${LDFLAGS:-} -lm -lz -lpthread" oatk
install -m 755 third_party/oatk/src/oatk "${PREFIX}/bin/mw-oatk"
# OatkDB angiosperm profiles, checked and pressed
third_party/oatkdb/build.sh "${PREFIX}/share/mitoweaver/oatkdb"
"${PYTHON}" -m pip install . --no-deps --no-build-isolation
