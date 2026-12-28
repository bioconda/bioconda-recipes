#!/bin/bash
# Upstream test suites on the installed programs: they expect the layout of the
# source tree, so give them one made of links to the installed programs, and a
# copy of the installed gargammel.pl (which runs the programs in src/ next to
# its resolved path).
set -eu

G="${PWD}/gargammel"
mkdir -p "${G}/src"
for b in fragSim deamSim adptSim fasta2fastas damage_patterns2prof mapDamage2prof seqSim seqProf; do
    ln -sf "${PREFIX}/bin/${b}" "${G}/src/${b}"
done
ln -sf "${PREFIX}/libexec/gargammel/src/matrices" "${G}/src/matrices"
cp "${PREFIX}/libexec/gargammel/gargammel.pl" "${G}/gargammel.pl"
bash "${G}/tests/run_tests.sh"
bash "${G}/tests/test_seqProf.sh"
