#!/usr/bin/env bash
set -euo pipefail
bash .github/bioconda/test_trio.sh
python .github/bioconda/check_workers.py
