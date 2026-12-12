#!/usr/bin/env bash

export CFLAGS="${CFLAGS//-march=nocona/}"
export CFLAGS="${CFLAGS//-mtune=haswell/}"
export CXXFLAGS="${CXXFLAGS//-march=nocona/}"
export CXXFLAGS="${CXXFLAGS//-mtune=haswell/}"

if [[ `uname -s` == "Darwin" ]]; then
	export CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY"
else
	export CXXFLAGS="${CXXFLAGS}"
fi

# The GitLab API archive URLs carry a query string, so conda-build cannot
# derive a filename it recognizes as an archive and copies the download
# into the work directory as-is. Extract and hoist manually.
if ls archive.zip* >/dev/null 2>&1; then
    unzip -q archive.zip* -d mogs_src
    cp -a mogs_src/MOGS-*/. .
    rm -rf mogs_src
fi

if ls eigenstats/archive.zip* >/dev/null 2>&1; then
    unzip -q eigenstats/archive.zip* -d eigenstats/es_src
    cp -a eigenstats/es_src/eigenstats-*/. eigenstats/
    rm -rf eigenstats/es_src
fi

mkdir -p "$PREFIX/bin"

mkdir build
cd build

cmake -S .. -B . -DCMAKE_BUILD_TYPE=Release \
         -DNATIVE=OFF \
         -DCONDA_BUILD=ON \
         -DWITH_MODULES=ON

make -j"${CPU_COUNT}" && make test

install -v -m 0755 mogs "$PREFIX/bin"
