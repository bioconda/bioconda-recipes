#!/bin/bash
set -euxo pipefail

# Builds and runs the repository's consumers of the installed kache-hash: the
# header-only table, the C interface, and the counter, through CMake's
# find_package, with the shared libraries and, by KACHE_HASH_SHARED_LIBS=OFF,
# the static ones; and the C interface through pkg-config. On x86-64, the C
# interface's tables run their AVX-512 build on CPUs with AVX-512, and their
# AVX2 build with KACHE_HASH_ISA=avx2; on AArch64, they run NEON.
pkg-config --print-errors --exists "kache_hash = ${PKG_VERSION}" "kache_capi = ${PKG_VERSION}"
if [ "$(uname -m)" = x86_64 ]; then x86=1; else x86=0; fi

for shared in ON OFF; do
    cmake -S test/consumer -B consumer-${shared} ${CMAKE_ARGS} -DCMAKE_PREFIX_PATH="${PREFIX}" \
        -DKACHE_HASH_SHARED_LIBS=${shared}
    cmake --build consumer-${shared}
    (cd consumer-${shared} && ./table && ./capi && ./counter)
    if [ ${x86} = 1 ]; then (cd consumer-${shared} && KACHE_HASH_ISA=avx2 ./capi); fi
done

# The consumers link the type that they asked for.
if [ "$(uname)" = Darwin ]; then deps="${OTOOL:-otool} -L"; else deps=ldd; fi
[[ "$(${deps} consumer-ON/capi)" == *libkache_capi.* ]]
[[ "$(${deps} consumer-OFF/capi)" != *libkache_capi.* ]]

${CC} ${CFLAGS} -std=c99 test/consumer/capi.c -o capi-pkg-config $(pkg-config --cflags --libs kache_capi) ${LDFLAGS}
./capi-pkg-config

# The tables run the ISA that the package targets, and not the portable code
# path: AVX-512 or AVX2 on x86-64, and NEON on AArch64.
printf '#include <stdio.h>\n#include <kache_hash/kache_capi.h>\nint main(void) { puts(kache_isa()); return 0; }\n' > isa.c
${CC} ${CFLAGS} -std=c99 isa.c -o isa $(pkg-config --cflags --libs kache_capi) ${LDFLAGS}
if [ ${x86} = 1 ]; then
    [[ "$(./isa)" == avx512 || "$(./isa)" == avx2 ]]
    [[ "$(KACHE_HASH_ISA=avx2 ./isa)" == avx2 ]]
else
    [[ "$(./isa)" == neon ]]
fi
