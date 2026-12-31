#!/usr/bin/env bash
set -euo pipefail

export PATH="${PREFIX}/bin:${PATH}"

"${PREFIX}/bin/mlst" --setupdb \
  --datadir "${PREFIX}/db/pubmlst" \
  --blastdb "${PREFIX}/db/blast/mlst.fa" \
  >> "${PREFIX}/.messages.txt" 2>&1
