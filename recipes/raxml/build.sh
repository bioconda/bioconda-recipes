#!/bin/bash

set -exo pipefail

case $(uname) in
Darwin) SUF=.mac ;;
Linux) SUF=.gcc ;;
*)
  echo "Unknown architecture"
  exit 1
  ;;
esac

ARCH=$(uname -m)

# The .mac makefiles hardcode x86-only flags (-msse/-msse3), so on arm64
# macOS use the .gcc makefiles instead, with no x86 flags.
EXTRA_MAKE_ARGS=()
if [[ "$(uname)" == "Darwin" && "${ARCH}" == "arm64" ]]; then
  SUF=.gcc
  EXTRA_MAKE_ARGS=(ARCH_CFLAGS=)
fi

mkdir -p "$PREFIX"/bin

for PTHREADS in "" .PTHREADS; do
  for OPT in "" .SSE3 .AVX2; do

    if [[ ("${ARCH}" == "aarch64" || "${ARCH}" == "arm64") && "${OPT}" == ".AVX2" ]]; then
      continue
    fi

    echo "######## Building Flags opt=$OPT pthread=$PTHREADS os=$SUF ######"
    MAKEFILE=Makefile${OPT}${PTHREADS}
    if [ -e ${MAKEFILE}${SUF} ]; then
      MAKEFILE=${MAKEFILE}$SUF
    else
      MAKEFILE=${MAKEFILE}.gcc
    fi
    make -f ${MAKEFILE} CC=$CC "${EXTRA_MAKE_ARGS[@]}"
    mv raxmlHPC* "$PREFIX"/bin
    make -f ${MAKEFILE} clean
  done
done
