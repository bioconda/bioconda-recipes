#!/bin/bash
set -euxo pipefail

pandia --version | grep -qx "pandia ${PKG_VERSION}"
pandia --help > /dev/null

# six great-ape mitogenomes, rotated to random starts, three reverse-complemented
pandia -i examples/apes6.fasta -o out/apes6 -t 2 2> pandia.log
cat pandia.log
grep -q "6 sequences, 3 reverse-complemented, 0 unplaced" pandia.log
test "$(grep -c '^>' out/apes6.fasta)" = 6
test "$(grep -c '^P' out/apes6.gfa)" = 6

# the strand of every genome matches the truth table (rc = 1 <=> strand '-';
# the seed is never flipped), and every one is placed
while IFS=$'\t' read -r name length offset rc inv; do
  [[ "${name}" == "name" ]] && continue
  strand=$(awk -F'\t' -v n="${name}" '$1 == n {print $6}' out/apes6.report.tsv)
  placed=$(awk -F'\t' -v n="${name}" '$1 == n {print $5}' out/apes6.report.tsv)
  test "${placed}" = "True"
  if [[ "${rc}" == "1" ]]; then test "${strand}" = "-"; else test "${strand}" = "+"; fi
done < examples/apes6.truth.tsv
