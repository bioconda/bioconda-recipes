#!/bin/bash
set -ex

cd cd-hit-auxtools

# Pass flags via the environment: the patched Makefile appends to them with +=
CFLAGS="${CXXFLAGS} ${CPPFLAGS}" LFLAGS="${LDFLAGS}" make -j"${CPU_COUNT}" CC="${CXX}"

mkdir -p "${PREFIX}/bin"
install -m 755 \
    cd-hit-dup \
    cd-hit-lap \
    read-linker \
    "${PREFIX}/bin/"
