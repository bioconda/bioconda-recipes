#!/usr/bin/env bash
set -exo pipefail

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
RUST_BACKTRACE=1 cargo install --verbose --locked --no-track --root "${PREFIX}" --path .
