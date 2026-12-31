#!/bin/bash
set -euo pipefail
# Installs the pipeline as $PREFIX/share/anacapa/{anacapa-nf, Example_data, Anacapa_db},
# the same layout as the repository, so the test profile finds its data.
dest="$PREFIX/share/anacapa"
mkdir -p "$dest/Anacapa_db" "$dest/Example_data/12S_example_anacapa_QC_dada2_and_BLCA_classifier" "$PREFIX/bin"

cp -R anacapa-nf "$dest/"
rm -rf "$dest/anacapa-nf/tests/data" "$dest/anacapa-nf/install/conda-recipe"
cp Anacapa_db/metabarcode_loci_min_merge_length.txt "$dest/Anacapa_db/"
cp Example_data/12S_Oct2019.zip "$dest/Example_data/"
cp -R Example_data/12S_example_anacapa_QC_dada2_and_BLCA_classifier/12S_test_data \
      "$dest/Example_data/12S_example_anacapa_QC_dada2_and_BLCA_classifier/"
cp license.txt "$dest/"

chmod +x "$dest/anacapa-nf/bin/"* "$dest/anacapa-nf/install/anacapa" "$dest/anacapa-nf/tests/run_test.sh"
ln -s ../share/anacapa/anacapa-nf/install/anacapa "$PREFIX/bin/anacapa"
# the helper scripts, so they can also be used outside the pipeline
for f in "$dest"/anacapa-nf/bin/*; do
    ln -s "../share/anacapa/anacapa-nf/bin/$(basename "$f")" "$PREFIX/bin/$(basename "$f")"
done
