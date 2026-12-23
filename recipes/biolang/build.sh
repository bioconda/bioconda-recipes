#!/bin/bash
set -euxo pipefail
export CARGO_PROFILE_RELEASE_STRIP=symbols
cargo install --no-track --path crates/bl-cli --bin bl --root "${PREFIX}"
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
