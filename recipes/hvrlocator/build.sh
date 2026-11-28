#!/bin/bash
set -euo pipefail

"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv

# Two data files are shipped with the source and are needed at runtime:
# ecoli.fa (full-length E. coli 16S rRNA reference, J01859.1) and rf_model.pkl
# (Random Forest model for primer presence prediction). Both are CC0-1.0, see
# "LICENSE for files .pkl and .fa".
DATA_DIR="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${DATA_DIR}"
cp ecoli.fa rf_model.pkl "${DATA_DIR}/"

# hvrlocator falls back to os.path.dirname(__file__)/ecoli.fa when --ecoli is
# not given, so the reference has to be next to the module as well.
cp ecoli.fa "${SP_DIR}/ecoli.fa"
