#!/bin/bash
set -euxo pipefail

# rustc takes its macOS deployment target from MACOSX_DEPLOYMENT_TARGET and otherwise probes
# the build host, which would stamp the binary with a floor above the SDK it was built against.
if [[ "$(uname)" == "Darwin" ]]; then
  export MACOSX_DEPLOYMENT_TARGET="${MACOSX_DEPLOYMENT_TARGET:-10.15}"
fi

# Licenses of the Rust dependencies compiled into the binary.
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

RUST_BACKTRACE=1 cargo install --verbose --locked --no-track \
    --root "${PREFIX}" --path crates/isobath-cli
