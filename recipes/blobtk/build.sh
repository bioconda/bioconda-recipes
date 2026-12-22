#!/bin/bash
set -euxo pipefail

cd rust

# Upstream's cargo config forces +crt-static on x86_64 Linux (conda's sysroot has
# no static libc) and, on macOS, overrides the rustflags set by conda's rust
# activation script (rpath, headerpad). build.rs already adds the dynamic_lookup
# flags needed by the Python extension.
rm -f .cargo/config.toml rust-toolchain.toml

# Link conda's OpenSSL instead of compiling the vendored copy.
export OPENSSL_NO_VENDOR=1
export OPENSSL_DIR="${PREFIX}"

# bindgen: use the build environment's libclang and, on Linux, conda's sysroot.
export LIBCLANG_PATH="${BUILD_PREFIX}/lib"
if [[ "$(uname -s)" == "Linux" ]]; then
  export BINDGEN_EXTRA_CLANG_ARGS="--sysroot=${CONDA_BUILD_SYSROOT}"
fi

export PYO3_PYTHON="${PYTHON}"
export PYO3_USE_ABI3_FORWARD_COMPATIBILITY=1
export CARGO_PROFILE_RELEASE_STRIP=symbols
export CARGO_BUILD_JOBS="${CPU_COUNT}"
export CARGO_NET_RETRY=5

# Let the two builds below share compiled dependencies: same target directory and
# same explicit target triple (maturin always passes one).
export CARGO_TARGET_DIR="${SRC_DIR}/target"
CARGO_BUILD_TARGET="$(rustc -vV | sed -n 's/^host: //p')"
export CARGO_BUILD_TARGET

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

# Command line tool. It only needs the rlib; dropping the cdylib avoids an extra
# fat-LTO link and keeps the dependencies reusable for the Python extension.
sed -i.bak 's/^crate-type = .*/crate-type = ["lib"]/' Cargo.toml
cargo install --no-track --locked --path . --root "${PREFIX}"
mv Cargo.toml.bak Cargo.toml

# Python extension
"${PYTHON}" -m pip install . -vv --no-deps --no-build-isolation --no-cache-dir --config-settings=build-args=--locked
