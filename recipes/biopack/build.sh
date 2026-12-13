#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$PREFIX/bin"
install -m 0755 bin/biopack "$PREFIX/bin/biopack"
install -m 0755 bin/biounpack "$PREFIX/bin/biounpack"
