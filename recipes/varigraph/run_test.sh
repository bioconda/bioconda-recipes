#!/usr/bin/env bash
set -euo pipefail

cd test
varigraph construct -r test.fa -v test.vcf.gz -t 2
varigraph genotype -s samples.cfg -t 2
for vcf in test1.varigraph.vcf.gz test2.varigraph.vcf.gz; do
    gzip -dc "$vcf" | awk '!/^#/ { records++ } END { exit !records }'
done
