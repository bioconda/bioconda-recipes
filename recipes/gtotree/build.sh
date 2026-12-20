#!/usr/bin/env bash
set -euo pipefail

## setting up directories
mkdir -p ${PREFIX}/share/gtotree/ncbi_assembly_summaries/
mkdir -p ${PREFIX}/share/gtotree/hmm_sets/
mkdir -p ${PREFIX}/share/gtotree/gtdb_tax_info/
mkdir -p ${PREFIX}/share/gtotree/kofamscan_data/
mkdir -p ${PREFIX}/share/gtotree/pfam_data/

# ncbi assembly summaries added when used, placeholder so location not deleted on creation
touch ${PREFIX}/share/gtotree/ncbi_assembly_summaries/date-retrieved.txt

# hmms are added when used, we copy a file into that location below, so it won't be deleted upon creation

# gtdb info added when used, placeholder so location not deleted on creation
touch ${PREFIX}/share/gtotree/gtdb_tax_info/gtdb-data.parquet

# kofamscan data is added when used, placeholder so the dir is not deleted on creation
touch ${PREFIX}/share/gtotree/kofamscan_data/README

# pfam data is added when used, placeholder so the dir is not deleted on creation
touch ${PREFIX}/share/gtotree/pfam_data/pfam-version.txt

## add database paths in variables to activation script
mkdir -p ${PREFIX}/etc/conda/activate.d/
echo 'export NCBI_ASSEMBLY_DATA_DIR=${CONDA_PREFIX}/share/gtotree/ncbi_assembly_summaries/' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh
echo 'export GToTree_HMM_dir=${CONDA_PREFIX}/share/gtotree/hmm_sets/' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh
echo 'export GTDB_DIR=${CONDA_PREFIX}/share/gtotree/gtdb_tax_info/' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh
echo 'export KO_data_dir=${CONDA_PREFIX}/share/gtotree/kofamscan_data/' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh
echo 'export Pfam_data_dir=${CONDA_PREFIX}/share/gtotree/pfam_data/' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh

## adding variables to the conda environment so localization matches what the program expects
echo 'export LC_ALL="en_US.UTF-8"' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh
echo 'export LANG="en_US.UTF-8"' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh

cp hmm_sets/*.tsv ${PREFIX}/share/gtotree/hmm_sets/
cp LICENSE ${PREFIX}

## this is intended to help with users who don't have write access in the conda environment location
## it's managed by `gtt data locations`
echo '
if [ -f ~/.config/gtotree/gtotree.sh ] && [ ! -w ${CONDA_PREFIX}/etc/conda/activate.d/gtotree.sh ]; then
    . ~/.config/gtotree/gtotree.sh
fi
' >> ${PREFIX}/etc/conda/activate.d/gtotree.sh

# installing the gtotree python package (dependencies come from the recipe)
"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vv

# tab completion for the `gtt` command (registers argcomplete in interactive shells)
cp "${RECIPE_DIR}/gtotree-tab-completion.sh" ${PREFIX}/etc/conda/activate.d/
