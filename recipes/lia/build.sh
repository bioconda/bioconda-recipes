#!/usr/bin/env bash
set -euo pipefail

export CPATH="$PREFIX/include${CPATH:+:$CPATH}"
export LIBRARY_PATH="$PREFIX/lib${LIBRARY_PATH:+:$LIBRARY_PATH}"

"$BUILD_PREFIX/bin/python" "$SRC_DIR/kernel/core/build.py"
bash "$RECIPE_DIR/install.sh"
