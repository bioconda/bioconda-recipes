#!/usr/bin/env bash
set -euo pipefail

rm -f \
  "${PREFIX}/db/blast/mlst.fa" \
  "${PREFIX}/db/blast/mlst.comp.b" \
  "${PREFIX}/db/blast/mlst.seq.b" \
  "${PREFIX}/db/blast/mlst.name" \
  "${PREFIX}/db/blast/mlst.length.b"
