#!/usr/bin/env bash
set -euo pipefail

export PATH="${PREFIX}/bin:${PATH}"

rm -f "${PREFIX}/db/blast/mlst.fa".n*

"${PREFIX}/bin/mlst" --setupdb \
  --datadir "${PREFIX}/db/pubmlst" \
  --blastdb "${PREFIX}/db/blast/mlst.fa" \
  >> "${PREFIX}/.messages.txt" 2>&1
