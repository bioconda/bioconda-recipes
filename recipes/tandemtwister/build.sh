#!/bin/bash

export CXXFLAGS="-std=c++23 -funroll-loops -ftree-vectorize -fopenmp -Wall -Wextra -O3 -g -mtune=native -Wno-unknown-pragmas -I${PREFIX}/include -Isrc/include/abpoa -Wno-error=deprecated-declarations -Wno-error=unused-function -Wno-error=type-limits -fpermissive -Wno-error"
export LDFLAGS="-lhts -lfmt -larmadillo -Wl,-rpath=${PREFIX}/lib -L${PREFIX}/lib ${PREFIX}/lib/libabpoa.a -lz -lpthread -lm"
export CXX=${CXX:-g++}

# Update CONDA_PREFIX for the Makefile
export CONDA_PREFIX="${PREFIX}"


# Build the project - use make -e to prefer environment variables over Makefile settings
make -e -j ${CPU_COUNT:-2}

# Install the binary
mkdir -p ${PREFIX}/bin
install -m 755 tandemtwister ${PREFIX}/bin/