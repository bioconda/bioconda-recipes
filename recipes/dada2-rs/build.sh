#!/bin/bash
set -xeuo pipefail

# Bundle the licenses of every vendored Rust dependency.
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

# Portable build: no target-cpu flags, so the binary runs on any CPU of the
# platform. The GitHub release binaries are tuned (x86-64-v3) and faster.
export CARGO_PROFILE_RELEASE_STRIP=true

# build.rs reads the version from git; on the macOS runners the work dir sits
# inside the bioconda-recipes checkout, so git would find that repo instead.
export DADA2_RS_VERSION_FULL="${PKG_VERSION}"

cargo install --no-track --locked --verbose --root "${PREFIX}" --path .
