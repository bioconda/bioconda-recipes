#!/bin/bash
set -euo pipefail

# eKLIPse vendors tabulate 0.7.7; use the conda package instead.
rm -f tabulate.py

chmod +x eKLIPse.py
sed -i '1s|.*|#!/usr/bin/env python\n&|' eKLIPse.py

# Keep the modules out of $PREFIX/bin: there they shadow same-named
# packages (e.g. tabulate) for every other Python script in the env.
SHARE="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${SHARE}" "${PREFIX}/bin"
cp -r data doc *.py "${SHARE}/"
ln -s "../share/${PKG_NAME}/eKLIPse.py" "${PREFIX}/bin/eKLIPse.py"
