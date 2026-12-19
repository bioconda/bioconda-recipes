#!/bin/bash
set -xe

cd src_2.0
make bin
make CXX="${CXX}" CXXFLAGS="${CXXFLAGS} -O3" CPPFLAGS="${CPPFLAGS}" LDFLAGS="${LDFLAGS}" -j"${CPU_COUNT}"

install -d "${PREFIX}/bin"
install -m 755 ../bin/Red "${PREFIX}/bin/"
