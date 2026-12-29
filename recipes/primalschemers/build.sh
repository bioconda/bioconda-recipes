#!/usr/bin/env bash
set -euxo pipefail

export RUST_BACKTRACE=1
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

export MATURIN_PEP517_ARGS="--locked"
"${PYTHON}" -m pip install . -vv --no-deps --no-build-isolation
