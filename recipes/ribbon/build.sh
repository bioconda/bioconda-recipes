#!/bin/bash

set -xe

# meta.yaml unpacks the subproject sources into subprojects/; add the meson.build
# that ribbon's wrap would have copied in (patch_directory = packagefiles/<name>)
cp subprojects/packagefiles/unordered_dense/meson.build subprojects/unordered_dense-4.8.1/

# Bioconda's osx-64 htslib.pc lists bzip2 in Requires.private, but conda-forge's
# bzip2 has no bzip2.pc, so pkg-config cannot resolve htslib; give it a minimal one
if ! pkg-config --exists bzip2; then
  mkdir -p "${SRC_DIR}/extra_pkgconfig"
  cat > "${SRC_DIR}/extra_pkgconfig/bzip2.pc" <<EOF
prefix=${PREFIX}
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: bzip2
Description: bzip2 compression library (conda-forge bzip2)
Version: 1.0.8
Libs: -L\${libdir} -lbz2
Cflags: -I\${includedir}
EOF
  export PKG_CONFIG_PATH="${SRC_DIR}/extra_pkgconfig${PKG_CONFIG_PATH:+:${PKG_CONFIG_PATH}}"
fi

# MESON_ARGS (set by the conda compilers) holds the prefix and -Dbuildtype=release;
# system_htslib: link Bioconda's htslib instead of building the bundled copy;
# nodownload: fail instead of fetching anything during the build
meson setup build ${MESON_ARGS} -Dsystem_htslib=true --wrap-mode=nodownload
ninja -C build -v -j "${CPU_COUNT}"

# ribbon's meson.build does not install the executable, so copy it
install -d "${PREFIX}/bin"
install -m 755 build/ribbon "${PREFIX}/bin/ribbon"
