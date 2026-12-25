#!/bin/bash

set -e

staphsum \
    --sample-name test \
    --amrfinder test-data/amrfinder_small.tabular \
    --spatyper test-data/spatyper_small.tabular \
    --agrvate test-data/agrvate_small.tabular \
    --sccmec test-data/sccmec_small.tabular \
    --output test.xlsx

test -s test.xlsx
