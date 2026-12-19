#!/bin/bash
set -euo pipefail

SHARE="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${SHARE}" "${PREFIX}/bin"

cp -r bin lib VERSION test_data "${SHARE}/"
chmod +x "${SHARE}/bin/breedvarpipe" "${SHARE}"/lib/breedvarpipe/*.sh "${SHARE}"/lib/breedvarpipe/*.py

# The launcher finds lib/ and VERSION relative to its real location (readlink -f),
# so a symlink in $PREFIX/bin is enough.
ln -sf "../share/${PKG_NAME}/bin/breedvarpipe" "${PREFIX}/bin/breedvarpipe"
