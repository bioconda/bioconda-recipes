#!/usr/bin/env bash
set -euo pipefail

python -m pip check

# The Cython extensions must be built and picked up by the codec shim, and must
# produce exactly the same bytes as the pure-Python fallback.
python -c 'from eggnogmapper.annotator.codec import _BACKEND; assert _BACKEND == "cython", _BACKEND'
python -m pytest -q -p no:cacheprovider --pyargs eggnogmapper.annotator.tests.test_codec_backend

# --data_dir and EGGNOG_DATA_DIR must be honoured (fix-data-dir-precedence.patch).
# Simulate mode with --no-verify downloads nothing and does not contact the server.
mkdir -p eggnog_data
download_eggnog_data.py -s --no-verify --data_dir eggnog_data
EGGNOG_DATA_DIR=eggnog_data download_eggnog_data.py -s --no-verify
