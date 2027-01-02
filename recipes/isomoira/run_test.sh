#!/bin/bash
set -euo pipefail
# Reconstruct the two isoforms of the small test gene in test.fa (8 reads,
# one exon skipped in half of them).
isomoira predict test.fa --min-iso 2 -o out
test "$(grep -c '>' out/isoforms.fasta)" -eq 2
