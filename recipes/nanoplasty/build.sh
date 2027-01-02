#!/bin/bash
set -euo pipefail

# The script, under its versioned name and as NANOPlasty.pl. It finds resources/ through FindBin ($RealBin) in
# ../share/nanoplasty/resources, so the seed panels, gene set and mito_plant BLAST database go there.
script=$(ls NANOPlasty[0-9]*.pl | sort -V | tail -n 1)
mkdir -p "${PREFIX}/bin" "${PREFIX}/share/nanoplasty"
cp "${script}" "${PREFIX}/bin/"
chmod 755 "${PREFIX}/bin/${script}"
ln -s "${script}" "${PREFIX}/bin/NANOPlasty.pl"
cp -r resources "${PREFIX}/share/nanoplasty/"
cp config_nanoplasty.txt "${PREFIX}/share/nanoplasty/"
