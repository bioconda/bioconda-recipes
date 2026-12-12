#!/bin/bash
set -euxo pipefail

# setup.py hardcodes VERSION = "0.1"; use the recipe version so --version and the package metadata are right
sed -i.bak "s/^VERSION = .*/VERSION = \"${PKG_VERSION}\"/" setup.py

${PYTHON} -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv
