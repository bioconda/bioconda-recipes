#!/bin/bash
set -ex

# The Makefiles take CC, CXX, CPPFLAGS, CXXFLAGS and LDFLAGS from the conda build environment.
# make builds ngsngs, amplicon and the misc tools.
make -j"${CPU_COUNT}"

install -d "${PREFIX}/bin"
install -m 755 ngsngs amplicon "${PREFIX}/bin/"
install -m 755 misc/LenConvert misc/MetaMisConvert misc/MisConvert misc/QualConvert \
  misc/RandRef misc/RandVar misc/RemoveCodon "${PREFIX}/bin/"
