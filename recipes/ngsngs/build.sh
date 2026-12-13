#!/bin/bash
set -ex

# The Makefiles take CC, CXX, CPPFLAGS, CXXFLAGS and LDFLAGS from the conda build environment
make -j"${CPU_COUNT}"
make -C misc

install -d "${PREFIX}/bin"
install -m 755 ngsngs "${PREFIX}/bin/"
install -m 755 misc/LenConvert misc/MetaMisConvert misc/MisConvert misc/QualConvert \
  misc/RandRef misc/RandVar misc/VCFtoBED "${PREFIX}/bin/"
