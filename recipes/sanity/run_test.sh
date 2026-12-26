#!/bin/bash
# conda-build runs this script, and after it the test commands of meta.yaml, in a folder that has the
# source_files of meta.yaml. Bioconda's container test, which has only the installed package, does not run it.
set -ex

# CI has no GPU: this fits on the CPU
Sanity -f tests/count_table.tsv -d sanity_out -n 2 -e 1
test -s sanity_out/ltqs_posterior.txt
Sanity_distance -f sanity_out -n 2
