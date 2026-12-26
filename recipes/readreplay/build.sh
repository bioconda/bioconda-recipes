#!/bin/bash
set -euo pipefail

# CPPFLAGS carries -I$PREFIX/include (zlib); the Makefile only reads CFLAGS
make -j"${CPU_COUNT:-1}" CC="${CC}" CFLAGS="${CFLAGS} ${CPPFLAGS:-}" LDFLAGS="${LDFLAGS:-}"
make install PREFIX="${PREFIX}"
