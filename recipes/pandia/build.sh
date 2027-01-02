#!/bin/bash
set -euxo pipefail

# Self-contained C++17 program: the standard library and zlib only.
# std::filesystem is marked unavailable by libc++ for the default osx-64 deployment target (10.13);
# the conda-forge workaround is to turn the availability annotations off.
if [[ "${target_platform:-}" == osx-* ]]; then
  export CXXFLAGS="${CXXFLAGS:-} -D_LIBCPP_DISABLE_AVAILABILITY"
fi

# -DPANDIA_BUILD_TESTS=ON (the default) builds the unit tests, which are run
# below together with the end-to-end test on examples/apes6.fasta.
cmake -S . -B build \
  -DCMAKE_BUILD_TYPE=Release \
  -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
  -DCMAKE_PREFIX_PATH="${PREFIX}" \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DPANDIA_BUILD_TESTS=ON
cmake --build build -j"${CPU_COUNT:-2}"

# unit tests of the aligner, the graph and the pipeline, the apes6 run against
# its truth table, the 1-thread/4-thread byte-identity check, and the version
if [[ "${CONDA_BUILD_CROSS_COMPILATION:-}" != "1" ]]; then
  ctest --test-dir build --output-on-failure
fi

cmake --install build
