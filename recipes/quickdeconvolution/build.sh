#!/bin/bash
set -ex

cmake -S . -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_PREFIX_PATH="${PREFIX}" \
    -DCMAKE_INSTALL_PREFIX="${PREFIX}"
cmake --build build --parallel ${CPU_COUNT}

mkdir -p "${PREFIX}/bin"
cp build/QuickDeconvolution "${PREFIX}/bin/"