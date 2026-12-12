#!/bin/bash
set -euxo pipefail

# CMake builds the vendored htslib 1.24 (deps/htslib) with its own configure
# and links it statically, against zlib, bzip2 and liblzma from the host
# environment; the vendored bwa 0.7.17 files (deps/bwa) are compiled in.
# BREWERY_NATIVE stays OFF (no -march=native). BREWERY_POPCNT adds -mpopcnt
# on x86_64 only; CMakeLists.txt adds nothing on other processors.
cmake -S . -B build ${CMAKE_ARGS} \
  -DCMAKE_BUILD_TYPE=Release \
  -DBREWERY_NATIVE=OFF \
  -DBREWERY_BUILD_TESTS=ON \
  -DPython3_EXECUTABLE="${BUILD_PREFIX}/bin/python"
cmake --build build -j"${CPU_COUNT}"

# Upstream tests: unit tests, command-line tests (index, aln, streams, damage
# estimation, threads) and the benchmark helper tests.
(cd build && ctest --output-on-failure --no-tests=error -j"${CPU_COUNT}")

install -d "${PREFIX}/bin"
install -m 0755 build/brewery "${PREFIX}/bin/"
