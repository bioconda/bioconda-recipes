#!/bin/bash

export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export CFLAGS="${CFLAGS} -O3"

mkdir -p "${PREFIX}/bin"

tar -xvzf squid.tar.gz

cd squid-1.9g

cp -f ${BUILD_PREFIX}/share/gnuconfig/config.* .

./configure --prefix="${PREFIX}"

make clean

make
make install

cd ..

# The Makefile compiles the folding code with $(CC) alone and uses CFLAGS only when linking
make CC="${CC} ${CFLAGS}" CFLAGS="${CFLAGS}" INCLUDE="-I. -I${PREFIX}/include" LIBS="${LDFLAGS} -lm -lsquid"

install -v -m 0755 randfold "${PREFIX}/bin"
