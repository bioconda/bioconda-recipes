#!/bin/bash
set -euxo pipefail

# Build for the baseline CPU of each platform (no -Ctarget-cpu tuning from the environment).
unset RUSTFLAGS || true
export CARGO_PROFILE_RELEASE_DEBUG=false
export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_NET_RETRY=5

# Record the licences of every bundled Rust crate; referenced by about/license_file.
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

$PYTHON -m pip install . -vv --no-deps --no-build-isolation
