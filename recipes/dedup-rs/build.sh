#!/bin/bash
set -euxo pipefail

export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
# rust-htslib runs bindgen on the htslib headers: pass the compiler flags on to libclang.
export BINDGEN_EXTRA_CLANG_ARGS="${CPPFLAGS} ${CFLAGS} ${LDFLAGS}"

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

export RUST_BACKTRACE=1
cargo install --no-track --locked --verbose --root "${PREFIX}" --path .
