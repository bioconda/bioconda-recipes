#!/bin/bash

set -xe

export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"

# fix error because of gnu++17 features. Suggested by https://conda-forge.org/docs/maintainer/knowledge_base.html#newer-c-features-with-old-sdk
CXXFLAGS="${CXXFLAGS} -O3 -D_LIBCPP_DISABLE_AVAILABILITY"
export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"

case $(uname -m) in
    aarch64 | arm64)
        CXXFLAGS="${CXXFLAGS} -fsigned-char"
        ;;
    *)
        ;;
esac

make -j"${CPU_COUNT}" CXX="$CXX $LDFLAGS" CPPFLAGS="$CXXFLAGS -I${PREFIX}/include" PREFIX="$PREFIX"

# Install into $PREFIX/bin/stx so amrfinder finds $PREFIX/bin/stx/stxtyper
# and helper binaries (fasta_check, fasta_extract) do not clash with ncbi-amrfinderplus.
make install bindir="${PREFIX}/bin/stx"
ln -s stx/stxtyper "${PREFIX}/bin/stxtyper"
