#!/bin/bash
set -euxo pipefail

# Builds and runs the repository's consumers of the installed kache-hash: the
# header-only table, the C interface, and the counter, through CMake's
# find_package, with the shared libraries and, by KACHE_HASH_SHARED_LIBS=OFF,
# the static ones; and the C interface through pkg-config. The C interface's
# tables run their AVX-512 build on CPUs with AVX-512, and their AVX2 build
# with KACHE_HASH_ISA=avx2.
pkg-config --print-errors --exists "kache_hash = ${PKG_VERSION}" "kache_capi = ${PKG_VERSION}"

for shared in ON OFF; do
    cmake -S test/consumer -B consumer-${shared} ${CMAKE_ARGS} -DCMAKE_PREFIX_PATH="${PREFIX}" \
        -DKACHE_HASH_SHARED_LIBS=${shared}
    cmake --build consumer-${shared}
    (cd consumer-${shared} && ./table && ./capi && KACHE_HASH_ISA=avx2 ./capi && ./counter)
done

# The consumers link the type that they asked for.
if [ "$(uname)" = Darwin ]; then deps="${OTOOL:-otool} -L"; else deps=ldd; fi
[[ "$(${deps} consumer-ON/capi)" == *libkache_capi.* ]]
[[ "$(${deps} consumer-OFF/capi)" != *libkache_capi.* ]]

${CC} ${CFLAGS} -std=c99 test/consumer/capi.c -o capi-pkg-config $(pkg-config --cflags --libs kache_capi) ${LDFLAGS}
./capi-pkg-config
