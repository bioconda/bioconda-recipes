#!/bin/bash
set -xeo pipefail

# The phase HMM kernels are written with x86 AVX2/FMA intrinsics through SIMDe.
# On x86_64 enable AVX2/FMA. On arm64/aarch64 SIMDe maps them to NEON, so the
# x86 flags must not be passed (the compiler would reject them).
case "$(uname -m)" in
    x86_64) SIMD_FLAGS="-mavx2 -mfma" ;;
    *)            SIMD_FLAGS="" ;;
esac

export COMMIT_DATE="$(date -u +%Y-%m-%d)"   # portable: BSD date on macOS has no -Idate
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export CXXFLAGS="${CXXFLAGS} -O3 -std=c++17 -Wno-ignored-attributes -Wno-ignored-attributes -O3 ${SIMD_FLAGS} -I${PREFIX}/include"

for subdir in chunk concordance inspect ligate phase split_reference; do
    pushd $subdir
    # Build the binaries
    make -j"${CPU_COUNT}" \
        DYN_LIBS="-lz -pthread -lbz2 -llzma -lcurl -lhts -ldeflate -lm" \
        CXX="$CXX" \
        CXXFLAG="${CXXFLAGS} -D__COMMIT_ID__='\"${PKG_VERSION}\"' -D__COMMIT_DATE__='\"${COMMIT_DATE}\"'" \
        LDFLAG="${LDFLAGS}" \
        HTSLIB_INC="${PREFIX}/include" \
        HTSLIB_LIB="-lhts" \
        BOOST_INC="${PREFIX}/include" \
        BOOST_LIB_IO="-lboost_iostreams" \
        BOOST_LIB_PO="-lboost_program_options" \
        BOOST_LIB_SE="-lboost_serialization";
    # Install the binaries
    install -v -m 0755 "bin/GLIMPSE2_${subdir}" "${PREFIX}/bin"
    popd
done
