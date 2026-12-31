#!/bin/bash

set -xe

mkdir -p "${PREFIX}/bin"

# -D_FILE_OFFSET_BITS=64 and -fsigned-char: minimap2 needs them on ARM, and setting CFLAGS here overrides those of its Makefile
make -j"${CPU_COUNT}" CC="${CC}" \
    CFLAGS="${CFLAGS} -g -Wall -O2 -D_FILE_OFFSET_BITS=64 -fsigned-char -I${PREFIX}/include" \
    LIBS="${LDFLAGS} -L${PREFIX}/lib -lm -lz -lpthread"

install -m 755 bin/blend "${PREFIX}/bin/"
