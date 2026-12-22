#!/bin/bash

set -xeuo pipefail

# Bundle the licenses of all statically linked Rust dependencies
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

cargo install --no-track --verbose --locked --root "${PREFIX}" --path .
