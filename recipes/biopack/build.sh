#!/usr/bin/env bash
set -euo pipefail

mkdir -p "$PREFIX/bin"
for tool in biopack biopack-hot-train biopack-pair-bucket biopack-pair-train; do
    install -m 0755 "bin/$tool" "$PREFIX/bin/$tool"
done
