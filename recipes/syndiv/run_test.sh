#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

test "$(readlink "$PREFIX/bin/syndiv")" = SynDiv
CONDA_PREFIX=$PREFIX source "$PREFIX/etc/conda/activate.d/syndiv.sh"
complete -p SynDiv syndiv > /dev/null

same() {
    gzip -dc "$1" | grep -v -e '^##Version' -e '^##Command' -e '^##Options' > new.txt
    gzip -dc "$2" | grep -v -e '^##Version' -e '^##Command' -e '^##Options' > expected.txt
    diff new.txt expected.txt
}
T=test
SynDiv cal --reference $T/genome/refgenome.fa --genomes $T/genome/{An-1,C24,Cvi,Eri,Kyo,Ler,Sha}.fa \
    --groups $T/groups.tsv --ins --threads 2 --prefix test
for f in cal ins win fst; do
    test -s 02-result/test.$f.bed.gz.csi
    same 02-result/test.$f.bed.gz $T/expected/test.$f.bed.gz
done
test -s 02-result/test.html
