#!/usr/bin/bash
set -e

# Download the pre-built Skia (m143 by default)
make prep

# Set flags based on the OS type
if [[ "$OSTYPE" != "darwin"* ]]; then
  SYSROOT_FLAGS="--sysroot=${BUILD_PREFIX}/${HOST}/sysroot"
  CPPFLAGS="${CPPFLAGS} -I${BUILD_PREFIX}/${HOST}/sysroot/usr/include ${SYSROOT_FLAGS}"
  LDFLAGS="${LDFLAGS} -L${PREFIX}/lib -L${BUILD_PREFIX}/${HOST}/sysroot/usr/lib -L${BUILD_PREFIX}/${HOST}/sysroot/usr/lib64 ${SYSROOT_FLAGS}"

  # Skia was built on Ubuntu 22.04, and its C++ headers reference glibc 2.32's
  # __libc_single_threaded, which conda's glibc 2.17 sysroot lacks.
  # 0 = "not single-threaded", so libstdc++ always uses atomics (correct, just slightly slower).
  echo 'char __libc_single_threaded = 0;' > glibc_compat.c
  ${CC} ${CFLAGS} ${SYSROOT_FLAGS} -c glibc_compat.c -o glibc_compat.o
  # Must be an environment variable: the Makefile appends to LDLIBS with +=
  export LDLIBS="$(pwd)/glibc_compat.o"
else
  # No sysroot settings for macOS
  LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
fi

CXXFLAGS="${CXXFLAGS} -D_LIBCPP_DISABLE_AVAILABILITY" \
CPPFLAGS="${CPPFLAGS}" \
LDFLAGS="${LDFLAGS}" \
prefix="${PREFIX}" \
make -j ${CPU_COUNT}

mkdir -p $PREFIX/bin
cp gw $PREFIX/bin/gw
cp -n .gw.ini $PREFIX/bin/.gw.ini
chmod +x $PREFIX/bin/gw
chmod +rw $PREFIX/bin/.gw.ini
