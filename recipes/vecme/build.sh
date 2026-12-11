#!/bin/bash
set -ex

# GPU code for compute capability 7.5 to 12.0 and PTX for newer GPUs, as in the prebuilt binary.
# VECME_CUDA=ON: fail if nvcc is missing instead of building a CPU-only vecme.
cmake -S . -B build ${CMAKE_ARGS} \
    -DVECME_CUDA=ON \
    -DCMAKE_CUDA_ARCHITECTURES="75-real;80-real;86-real;89-real;90-real;100-real;120" \
    -DBUILD_TESTING=OFF
cmake --build build --parallel ${CPU_COUNT}
cmake --install build
