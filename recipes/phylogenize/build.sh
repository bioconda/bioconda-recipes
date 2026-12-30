#!/bin/bash
set -euo pipefail

export DISABLE_AUTOBREW=1
export R_LIBS_USER="${PREFIX}/lib/R/library"
export R_LIBS="${PREFIX}/lib/R/library"

cd package/phylogenize

# Avoid byte code tied to the build machine's R installation in this noarch package.
${R} CMD INSTALL --no-byte-compile --library="${PREFIX}/lib/R/library" . ${R_ARGS:-}
