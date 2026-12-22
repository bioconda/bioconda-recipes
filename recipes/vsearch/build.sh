#!/bin/bash
set -xe

# vsearch 2.33.0 replaced autotools with plain GNU Makefiles: no autogen.sh,
# no configure. CPPFLAGS must name ${PREFIX}/include, where conda keeps
# zlib.h and bzlib.h: vsearch probes for them at build time and builds
# without gzip/bzip2 support if it cannot find them.
#
# vsearch sets a macOS deployment target of 11.0 in src/Makefile; a value
# given on the make command line overrides it, so conda's own target is used.
extra_args=()
if [[ "$(uname)" == "Darwin" ]]; then
    extra_args+=(MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET}")
fi

make -j"${CPU_COUNT}" \
    CXX="${CXX}" \
    CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include" \
    LDFLAGS="${LDFLAGS} -L${PREFIX}/lib" \
    "${extra_args[@]}"
make install PREFIX="${PREFIX}" CXX="${CXX}" "${extra_args[@]}"
