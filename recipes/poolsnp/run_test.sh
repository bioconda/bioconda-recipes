#!/bin/bash

# stop at the first failing command, so a failed PoolSNP run fails the test
set -euo pipefail

# Ensure the script is executable
test -x ${PREFIX}/bin/PoolSNP.sh

# Check the version reported by the script
bash ${PREFIX}/bin/PoolSNP.sh --version | grep -q "PoolSNP 1.1.0"

# a fresh output directory, so a lock or output left by an earlier run cannot block the test
TEST_OUT=$(mktemp -d)

# Run PoolSNP.sh with a minimal set of parameters to ensure it executes
bash ${PREFIX}/bin/PoolSNP.sh \
  mpileup="${PREFIX}/share/PoolSNP/TestData/test.mpileup" \
  reference="${PREFIX}/share/PoolSNP/TestData/test.fa" \
  names=Sample1,Sample2 \
  max-cov=0.7 \
  min-cov=4 \
  min-count=4 \
  min-freq=0.01 \
  miss-frac=0.5 \
  jobs=4 \
  badsites=1 \
  allsites=1 \
  output=${TEST_OUT}/test

# Optionally, check the output file to ensure it was created
test -f ${TEST_OUT}/test.vcf.gz

# Check that the VCF has at least one record (an empty file is not a valid result)
test $(zcat ${TEST_OUT}/test.vcf.gz | grep -vc "^#") -ge 1
