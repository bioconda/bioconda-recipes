#!/bin/bash

set -xe

mkdir -p "${PREFIX}/bin"

case "$(uname -m)" in
    x86_64)
        # The main model (-4, -5) is about 1.5 to 2 times as fast with AVX2, and its output is the same
        # either way. Build the program both with and without AVX2; dispatch.c picks one at run time.
        ${CC} ${CPPFLAGS} ${CFLAGS} -O3 -Dmain=visionc_main_base -c src/visionc.c -o visionc_base.o
        ${CC} ${CPPFLAGS} ${CFLAGS} -O3 -mavx2 -Dmain=visionc_main_avx2 -c src/visionc.c -o visionc_avx2.o
        ${CC} ${CPPFLAGS} ${CFLAGS} -O3 -c "${RECIPE_DIR}/dispatch.c" -o dispatch.o
        ${CC} ${CFLAGS} ${LDFLAGS} dispatch.o visionc_base.o visionc_avx2.o -o visionc
        ;;
    *)
        ${CC} ${CPPFLAGS} ${CFLAGS} ${LDFLAGS} -O3 src/visionc.c -o visionc
        ;;
esac

install -v -m 0755 visionc "${PREFIX}/bin"
