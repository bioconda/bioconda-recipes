#!/bin/bash
set -euxo pipefail

CFLAGS="${CFLAGS} -O3 -I${PREFIX}/include"
LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"

make -C external/FASTAN CC="${CC}" \
  CFLAGS="${CFLAGS} ${LDFLAGS} -Wall -Wextra -Wno-unused-result -fno-strict-aliasing" \
  FasTAN FastLTR

make -C external/alntools CC="${CC}" CFLAGS="${CFLAGS}" \
  LIBS="${LDFLAGS} -lpthread -lz" taco

# Helper objects for seq/extract_ltrs and seq/aln_info
SU=external/ONEcode/SEQUENCE_UTILITIES
make -C "${SU}" CC="${CC}" CFLAGS="${CFLAGS}" \
  ONElib.o seqio.o utils.o array.o dict.o hash.o

${CC} ${CFLAGS} -Wall -I"${SU}" -DONEIO -o seq/extract_ltrs seq/extract_ltrs.c \
  "${SU}/seqio.o" "${SU}/ONElib.o" "${SU}/utils.o" "${SU}/array.o" \
  "${SU}/dict.o" "${SU}/hash.o" ${LDFLAGS} -lm -lz -lpthread
${CC} ${CFLAGS} -Wall -I"${SU}" -DONEIO -o seq/aln_info seq/aln_info.c \
  "${SU}/ONElib.o" "${SU}/utils.o" "${SU}/array.o" \
  "${SU}/dict.o" "${SU}/hash.o" ${LDFLAGS} -lm -lz -lpthread

${CC} ${CFLAGS} -Wall -shared -fPIC -o algorithms/kmer_seed.so algorithms/kmer_seed.c ${LDFLAGS}
${CC} ${CFLAGS} -Wall -fopenmp -shared -fPIC -o algorithms/wfa_align.so algorithms/wfa_align.c ${LDFLAGS}

HIREPEAT_HOME="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${HIREPEAT_HOME}/external/FASTAN" "${HIREPEAT_HOME}/external/alntools" "${PREFIX}/bin"

for pkg in engine algorithms utilities seq; do
  mkdir -p "${HIREPEAT_HOME}/${pkg}"
  cp ${pkg}/*.py "${HIREPEAT_HOME}/${pkg}/"
done
install -m 755 seq/extract_ltrs seq/aln_info "${HIREPEAT_HOME}/seq/"
install -m 755 algorithms/kmer_seed.so algorithms/wfa_align.so "${HIREPEAT_HOME}/algorithms/"
install -m 755 external/FASTAN/FasTAN external/FASTAN/FastLTR "${HIREPEAT_HOME}/external/FASTAN/"
install -m 755 external/alntools/taco "${HIREPEAT_HOME}/external/alntools/"

cat > "${PREFIX}/bin/HiRepEat" <<EOF
#!/bin/bash
export PYTHONPATH="${HIREPEAT_HOME}\${PYTHONPATH:+:\${PYTHONPATH}}"
export HIREPEAT_VERSION="\${HIREPEAT_VERSION:-${PKG_VERSION}}"
exec "${PREFIX}/bin/python" -m engine.detect "\$@"
EOF
chmod 755 "${PREFIX}/bin/HiRepEat"
