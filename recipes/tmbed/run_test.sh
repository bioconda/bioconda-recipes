#!/bin/bash

set -euo pipefail

pip check

# Predict from the embeddings distributed with TMbed
tmbed predict \
    -f examples/sample.fasta \
    -e examples/sample.h5 \
    -p out.pred \
    --no-use-gpu \
    --threads 2

# The expected predictions have CRLF line endings
diff <(tr -d '\r' < examples/sample.pred) out.pred
