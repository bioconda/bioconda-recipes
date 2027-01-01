#!/bin/bash

mkdir -p "${PREFIX}/bin"
ln -sf $PREFIX/lib/libz.so.1 $PREFIX/lib/libz.so

export C_INCLUDE_PATH="${PREFIX}/include"
export CPLUS_INCLUDE_PATH="${PREFIX}/include"
export LIBPATH="-L${PREFIX}/lib"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export LINKER="${CXX}"
export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"
export CFLAGS="${CFLAGS} -O3"
export CXXFLAGS="${CXXFLAGS} -O3"

case $(uname -m) in
    aarch64)
	export CXXFLAGS="${CXXFLAGS} -march=armv8-a"
	;;
    arm64)
	export CXXFLAGS="${CXXFLAGS} -march=armv8.4-a"
	;;
    x86_64)
	export CXXFLAGS="${CXXFLAGS} -march=x86-64-v3"
	;;
esac

cd SuperReads_RNA/global-1
autoreconf -if
./configure CC="${CC}" CFLAGS="${CFLAGS}" CXX="${CXX}" CXXFLAGS="${CXXFLAGS}" CPPFLAGS="${CPPFLAGS}" LDFLAGS="${LDFLAGS}"
cd ../../

make release CXX="${CXX}" LINKER="${CXX}" -j"${CPU_COUNT}"
install -v -m 0755 stringtie "${PREFIX}/bin"

# Install the Python 3 helper shipped in the checksummed release archive.
install -v -m 0755 prepDE.py3 "${PREFIX}/bin/prepDE.py"
