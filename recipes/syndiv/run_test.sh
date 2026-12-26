#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

test "$(readlink "$PREFIX/bin/syndiv")" = SynDiv
CONDA_PREFIX=$PREFIX source "$PREFIX/etc/conda/activate.d/syndiv.sh"
complete -p SynDiv syndiv > /dev/null

T=test
SynDiv cal --reference $T/genome/refgenome.fa --genomes $T/genome/{An-1,C24,Cvi,Eri,Kyo,Ler,Sha}.fa \
    --groups $T/groups.tsv --ins --threads 2 --prefix test
for f in cal ins win fst; do
    test -s 02-result/test.$f.bed.gz.csi
done
test -s 02-result/test.html
