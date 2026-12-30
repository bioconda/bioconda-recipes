#!/bin/bash
set -euxo pipefail

cmake -S . -B build ${CMAKE_ARGS} \
    -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
    -DCMAKE_BUILD_TYPE=Release \
    -DGXZ_TOOLS=OFF \
    -DBUILD_TESTING=OFF
cmake --build build -j "${CPU_COUNT}"
cmake --install build
