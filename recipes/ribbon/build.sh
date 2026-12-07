#!/bin/bash

set -xe

# meta.yaml unpacks the subproject sources into subprojects/; add the meson.build
# files that ribbon's wraps would have copied in (patch_directory = packagefiles/<name>)
cp subprojects/packagefiles/htslib/meson.build subprojects/htslib-1.22/
cp subprojects/packagefiles/unordered_dense/meson.build subprojects/unordered_dense-4.8.1/

# MESON_ARGS (set by the conda compilers) holds the prefix and -Dbuildtype=release;
# nodownload: fail instead of fetching anything during the build
meson setup build ${MESON_ARGS} --wrap-mode=nodownload
ninja -C build -v -j "${CPU_COUNT}"

# ribbon's meson.build does not install the executable, so copy it
install -d "${PREFIX}/bin"
install -m 755 build/ribbon "${PREFIX}/bin/ribbon"
