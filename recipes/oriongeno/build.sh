#!/usr/bin/env bash
set -eu

"$PYTHON" -m pip install . --no-deps --no-build-isolation --no-cache-dir -v
