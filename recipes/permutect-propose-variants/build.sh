#!/bin/bash
set -euxo pipefail

# bindgen, which binds htslib, loads libclang from the build environment and parses headers with the compiler's flags
export LIBCLANG_PATH="${BUILD_PREFIX}/lib"
export BINDGEN_EXTRA_CLANG_ARGS="${CPPFLAGS:-} ${CFLAGS:-}"
if [[ "${target_platform}" == linux-* ]]; then
    # with gcc as the compiler, libclang finds the C library's headers only in the compiler's sysroot
    export BINDGEN_EXTRA_CLANG_ARGS="${BINDGEN_EXTRA_CLANG_ARGS} --sysroot=${CONDA_BUILD_SYSROOT}"
fi
# openssl-src runs $PERL, which conda-build points at the host environment, to configure the OpenSSL it vendors
export PERL="${BUILD_PREFIX}/bin/perl"

cd rust/propose_variants
cargo-bundle-licenses --format yaml --output "${SRC_DIR}/THIRDPARTY.yml"
cargo install -v --locked --no-track --root "${PREFIX}" --path .
