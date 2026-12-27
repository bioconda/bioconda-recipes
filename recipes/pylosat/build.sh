#!/bin/bash
set -euxo pipefail

# LOSAT's loop alignment for x86-64, as in the published wheels: cargo does not read
# python/.cargo/config.toml when the build starts from the root of the source package.
if [[ "${target_platform}" == *-64 ]]; then
    export CARGO_BUILD_RUSTFLAGS="${CARGO_BUILD_RUSTFLAGS:-} -C llvm-args=-align-loops=64 -C llvm-args=-max-bytes-for-alignment=63"
fi

export CARGO_TERM_VERBOSE=true
# The crate versions of the published wheels (python/Cargo.lock in the source package).
export MATURIN_PEP517_ARGS="--locked"

"${PYTHON}" -m pip install . -vv --no-deps --no-build-isolation --no-cache-dir
