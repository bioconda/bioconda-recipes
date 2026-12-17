#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$PREFIX/bin"
install -m 0755 biopack "$PREFIX/bin/biopack"
install -m 0755 biounpack "$PREFIX/bin/biounpack"
