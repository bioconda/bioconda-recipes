#!/bin/bash
set -euxo pipefail

# Run the pretrained CNN and FFNN models and the PCA check on the HIV Zurich tree.
modeldeep -t test_data/Zurich.trees -p 0.25 -v CNN_FULL_TREE -o model_selection.csv
paramdeep -t test_data/Zurich.trees -p 0.25 -m BD -v CNN_FULL_TREE --ci_computation -o cnn_ci.csv
paramdeep -t test_data/Zurich.trees -p 0.25 -m BD -v FFNN_SUMSTATS -o ffnn.csv
checkdeep -t test_data/Zurich.trees -m BD -o checkdeep_bd.png

# setup.py installs README.md and README_PYPI.md at the site-packages root; build: script
# removes them. Check phylodeep's own file list: the phylodeep_data_* packages install a README.md too.
python -c "import glob, json, os, sys; m = json.load(open(glob.glob(os.path.join(sys.prefix, 'conda-meta', 'phylodeep-[0-9]*.json'))[0])); bad = [f for f in m['files'] if os.path.basename(f) in ('README.md', 'README_PYPI.md')]; assert not bad, bad"
