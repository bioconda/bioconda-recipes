#!/bin/bash
set -euo pipefail

# Ship the licenses of the Rust crates Isomoira is built from with the package.
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

RUST_BACKTRACE=1 cargo install --verbose --locked --no-track --path . --root "${PREFIX}"
