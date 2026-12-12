#!/bin/bash
set -euxo pipefail

# common.mk builds CXXFLAG itself (C++17, -O3, AVX2/FMA for phase on x86_64, the
# commit defines), and setting CXXFLAG on the command line would replace all of
# it, so conda's compiler flags are passed in CXX instead.
make -j"${CPU_COUNT}" system \
    CXX="${CXX} ${CXXFLAGS}" \
    LDFLAG="${LDFLAGS}" \
    HTSLIB_INC="${PREFIX}/include" \
    HTSLIB_LIB="-lhts" \
    BOOST_INC="${PREFIX}/include" \
    BOOST_LIB_IO="-lboost_iostreams" \
    BOOST_LIB_PO="-lboost_program_options" \
    BOOST_LIB_SE="-lboost_serialization" \
    DYN_LIBS="-lz -pthread" \
    COMMIT_VERS="${PKG_VERSION}" \
    COMMIT_DATE="$(date -u +%Y-%m-%d)"

for tool in chunk concordance inspect ligate phase split_reference; do
    install -v -m 0755 "${tool}/bin/GLIMPSE2_${tool}" "${PREFIX}/bin"
done
