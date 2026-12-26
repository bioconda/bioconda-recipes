#!/usr/bin/env bash
set -euo pipefail
export TMPDIR="${SRC_DIR}/tmp"
mkdir -p "${TMPDIR}"
private="${PREFIX}/libexec/cphasing"

# Only the private C ABI and headers are needed to build the PQS-enabled fork.
cd "${SRC_DIR}/pqsio-src"
export LIBCLANG_PATH="${BUILD_PREFIX}/lib"
export CARGO_INCREMENTAL=0
rust_target="${CARGO_BUILD_TARGET:-$(rustc -vV | sed -n 's/^host: //p')}"
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo build --release --locked --lib --jobs "${CPU_COUNT:-2}" \
    --target "${rust_target}" --target-dir target
install -Dm755 "target/${rust_target}/release/libpqsio.so" "${private}/lib/libpqsio.so"

cd "${SRC_DIR}/chromap-src"
flags="${CXXFLAGS:-} -std=c++11 -O3 -fopenmp"
if [[ "${target_platform}" == linux-64 ]]; then
    flags+=" -msse4.1"
fi
make -j"${CPU_COUNT:-2}" all CXX="${CXX}" CXXFLAGS="${flags}" \
    WITH_PQSIO=1 AUTO_PQSIO=0 PQSIO_INCLUDEDIR="${SRC_DIR}/pqsio-src/include" \
    PQSIO_LIBDIR="${private}/lib"
install -Dm755 _chromap "${private}/_chromap"
patchelf --force-rpath --set-rpath '$ORIGIN/lib:$ORIGIN/../../lib' "${private}/_chromap"

cd "${SRC_DIR}/cphasing-src"
"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-index -v
