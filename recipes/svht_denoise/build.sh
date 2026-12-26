#!/bin/bash
set -euxo pipefail

# ZLIBNG=0: GitHub release tarballs omit the zlib-ng submodule, so link conda's zlib.
# ACCELERATE=0: the Accelerate path needs macOS >= 13.3 (dsytrd$NEWLAPACK) and
# conda targets older releases; it would link here and die at launch there.
# CFLAGS is deliberately left alone: the Makefile ignores the environment's, and
# conda's CPPFLAGS and LDFLAGS (include path, rpath, -L$PREFIX/lib) reach the
# compile and link lines through the Makefile's own variables.
# conda's CPPFLAGS carries -O2, and the Makefile appends CPPFLAGS after its own
# -O3, so left in it would silently downgrade the optimisation level.
export CPPFLAGS="${CPPFLAGS//-O2/}"
# One make invocation, so the binary that is tested is the binary installed.
make -C src -j"${CPU_COUNT}" CC="${CC}" ZLIBNG=0 ACCELERATE=0 test

install -d "${PREFIX}/bin"
install -m 755 src/svht_denoise "${PREFIX}/bin/svht_denoise"
