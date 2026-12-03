#!/bin/bash
set -euxo pipefail

# Run the pretrained CNN and FFNN models and the PCA check on the HIV Zurich tree.
modeldeep -t test_data/Zurich.trees -p 0.25 -v CNN_FULL_TREE -o model_selection.csv
paramdeep -t test_data/Zurich.trees -p 0.25 -m BD -v CNN_FULL_TREE --ci_computation -o cnn_ci.csv
paramdeep -t test_data/Zurich.trees -p 0.25 -m BD -v FFNN_SUMSTATS -o ffnn.csv
checkdeep -t test_data/Zurich.trees -m BD -o checkdeep_bd.png

# setup.py installs README_PYPI.md at the site-packages root; build: script removes it.
python -c "import os, sysconfig; assert not os.path.exists(os.path.join(sysconfig.get_paths()['purelib'], 'README_PYPI.md'))"
