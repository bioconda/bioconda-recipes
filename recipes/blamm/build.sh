#!/bin/bash
set -eo pipefail

# CMAKE_ARGS is a list of options provided by the Conda toolchain.
# shellcheck disable=SC2086
cmake -S . -B build ${CMAKE_ARGS:-} \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX="$PREFIX" \
    -DBLA_VENDOR=OpenBLAS -DBLAMM_CUDA=OFF -DBUILD_TESTING=OFF
cmake --build build --parallel "${CPU_COUNT:-1}"
cmake --install build
