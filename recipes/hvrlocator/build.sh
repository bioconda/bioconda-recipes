#!/bin/bash
set -euo pipefail

"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv

# setup.py lists the data files twice: into share/hvrlocator, which is where
# data_file_path() looks for them and where conda packages keep shared data, and
# into the prefix root (a data_files entry with an empty destination). Keep only
# the former.
rm -f "${PREFIX}/ecoli.fa" "${PREFIX}/ecoli.tsv" "${PREFIX}/ecoli_rf_model.npz"

for data_file in ecoli.fa ecoli.tsv ecoli_rf_model.npz; do
    test -s "${PREFIX}/share/hvrlocator/${data_file}"
done
