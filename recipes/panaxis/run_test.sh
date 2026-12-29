set -eu

panaxis build --genes examples/genes.tsv --output-dir smoke-results
panaxis locate smoke-results/coordinates.tsv HOG_X HOG_Z > located.tsv
test -s smoke-results/report.html
grep -q '^HOG_X[[:space:]]' located.tsv
grep -q '^HOG_Z[[:space:]]' located.tsv
