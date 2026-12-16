#!/bin/bash
set -euxo pipefail

export CONAN_HOME="${SRC_DIR}/.conan"

cd "${SRC_DIR}/extern/slideio"
"${PYTHON}" install.py -a install -c release \
    -bd "${SRC_DIR}/slideio-build" -pr "${SRC_DIR}/slideio-install"

export SLIDEIO_INSTALL_DIR="${SRC_DIR}/slideio-install/release"
cd "${SRC_DIR}"
"${PYTHON}" -m pip install . --no-deps --no-build-isolation -vv
