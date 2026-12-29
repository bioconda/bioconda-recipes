#!/bin/bash
set -xe

## COPY BINARIES TO ENVIRONMENT INSTALLATION BIN DIRECTORY
mkdir -p "$PREFIX/bin"
mkdir -p "$PREFIX/web"

make CPPFLAGS="${CPPFLAGS} -I$PREFIX/include" LDFLAGS="${LDFLAGS} -L$PREFIX/lib" -j"${CPU_COUNT}"

install -v -m 0755 build/ataqv src/scripts/mkarv src/scripts/srvarv "${PREFIX}/bin"

## COPY WEB DIRECTORY REQUIRED BY MKARV
cp -rf ./src/web/* $PREFIX/web/
