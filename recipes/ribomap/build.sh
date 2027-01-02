#!/usr/bin/env bash
set -euo pipefail

cd "${SRC_DIR}/src"

make -j"${CPU_COUNT}" \
    CXX="${CXX}" \
    CXXFLAGS="${CXXFLAGS} ${CPPFLAGS} -std=c++11 -O2 -DSEQAN_HAS_ZLIB=1 -DSEQAN_HAS_BZIP2=1 -I${SRC_DIR}/seqan/include" \
    LDFLAGS="${LDFLAGS} -lz -lbz2"

mkdir -p "${PREFIX}/bin" "${PREFIX}/share/ribomap"

install -m 0755 riboprof "${PREFIX}/bin/riboprof"
install -m 0755 "${SRC_DIR}/scripts/run_ribomap.sh" "${PREFIX}/bin/run_ribomap.sh"
install -m 0755 "${SRC_DIR}/scripts/build_contaminant.py" "${PREFIX}/bin/build_contaminant.py"
install -m 0755 "${SRC_DIR}/scripts/filter_gencode_transcript.py" "${PREFIX}/bin/filter_gencode_transcript.py"
install -m 0644 "${SRC_DIR}/scripts/translation.py" "${PREFIX}/bin/translation.py"
install -m 0644 "${SRC_DIR}/scripts/offset.txt" "${PREFIX}/share/ribomap/offset.txt"
