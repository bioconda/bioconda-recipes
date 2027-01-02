#!/usr/bin/env bash
set -euo pipefail

export CARGO_HOME="${BUILD_PREFIX}/.cargo"
export RUST_BACKTRACE=1

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --verbose --locked --no-track --root "${PREFIX}" --path .
