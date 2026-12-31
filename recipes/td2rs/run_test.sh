#!/usr/bin/env bash
set -euo pipefail

python - <<'PY'
from pathlib import Path

Path("smoke.fa").write_text(">smoke\nATG" + "GCCGAACTG" * 60 + "TAA\n")
PY

TD2RS.LongOrfs -t smoke.fa -O orfs --complete-orfs-only -@ 1
TD2.LongOrfs -t smoke.fa -O td2_orfs --complete-orfs-only -@ 1
diff -r orfs td2_orfs
test -s orfs/longest_orfs.pep
TD2RS.Predict -t smoke.fa -O orfs -@ 1 \
  --retain-long-orfs-mode strict --retain-long-orfs-length 1
test -s orfs/psauron_score.csv
test -s smoke.fa.TD2.pep
test -s smoke.fa.TD2.cds
test -s smoke.fa.TD2.gff3
test -s smoke.fa.TD2.bed
