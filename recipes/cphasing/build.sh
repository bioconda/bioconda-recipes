#!/usr/bin/env bash
set -euo pipefail
export TMPDIR="${SRC_DIR}/tmp"
mkdir -p "${TMPDIR}"

# The release ships the compiled CPython extension. Use pyproject.toml only.
mv setup.py setup.py.disabled
"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-index -v

private="${PREFIX}/libexec/cphasing"
install -Dm755 bin/_chromap "${private}/_chromap"
install -Dm755 lib/libpqsio.so "${private}/lib/libpqsio.so"
patchelf --force-rpath --set-rpath '$ORIGIN/lib:$ORIGIN/../../lib' "${private}/_chromap"
