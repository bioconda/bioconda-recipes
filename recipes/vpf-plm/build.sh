
#!/usr/bin/env bash

set -euo pipefail

INSTALL_DIR="${PREFIX}/share/vpf-plm"

mkdir -p "${INSTALL_DIR}"
mkdir -p "${PREFIX}/bin"

cp -r scripts "${INSTALL_DIR}/"
cp -r model "${INSTALL_DIR}/"
cp "${RECIPE_DIR}/NOTICE" .
cp "${RECIPE_DIR}/CC-BY-4.0.txt" .

cp LICENSE "${INSTALL_DIR}/"
cp NOTICE "${INSTALL_DIR}/"
cp CC-BY-4.0.txt "${INSTALL_DIR}/"
cp README.md "${INSTALL_DIR}/"

install -m 755 "${RECIPE_DIR}/vpf-plm" "${PREFIX}/bin/vpf-plm"
