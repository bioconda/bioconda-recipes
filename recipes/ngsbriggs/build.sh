#!/bin/bash
set -euo pipefail

# CC, CXX, CPPFLAGS, CXXFLAGS and LDFLAGS come from the conda build environment.
make -j"${CPU_COUNT}" CC="${CC}" CXX="${CXX}" HTSSRC=systemwide PACKAGE_VERSION="v${PKG_VERSION}"

install -d "${PREFIX}/bin"
install -m 755 ngsbriggs "${PREFIX}/bin/"
