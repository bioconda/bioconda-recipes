#!/usr/bin/env bash
set -euo pipefail

export RUST_BACKTRACE=1
export CARGO_PROFILE_RELEASE_STRIP=symbols
export PKG_CONFIG_ALLOW_CROSS=1
export PKG_CONFIG_PATH="${PREFIX}/lib/pkgconfig:${PREFIX}/share/pkgconfig"
export CFLAGS="${CFLAGS:-} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS:-} -L${PREFIX}/lib"

# Bundle third-party crate licenses for Bioconda compliance
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

# Build and install the langur CLI binary into $PREFIX/bin
cargo install --no-track --locked --verbose --root "${PREFIX}" --path crates/langur-cli
