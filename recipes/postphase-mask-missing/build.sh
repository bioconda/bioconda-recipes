#!/usr/bin/env bash
set -euo pipefail

make clean
make
make install PREFIX="${PREFIX}"
