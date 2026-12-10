#!/bin/bash
set -euo pipefail

# Licenses of the Rust dependencies, shipped with the package (about.license_file).
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --no-track --locked --verbose --root "${PREFIX}" --path crates/cpgisle
