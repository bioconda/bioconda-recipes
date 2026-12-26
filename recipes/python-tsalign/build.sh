#!/bin/bash
set -euxo pipefail

# Bundle the licenses of all Rust dependencies (required by Bioconda for Rust packages).
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

# The repository pins a rustup toolchain in rust-toolchain.toml; use the conda Rust compiler instead.
rm -f rust-toolchain.toml

export CARGO_PROFILE_RELEASE_DEBUG=0
export CARGO_PROFILE_RELEASE_STRIP=debuginfo
cd python_bindings
${PYTHON} -m pip install . -vv --no-deps --no-build-isolation
