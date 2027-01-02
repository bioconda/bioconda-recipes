#!/usr/bin/env bash
set -xeo pipefail

export RUST_BACKTRACE=1
export CARGO_NET_GIT_FETCH_WITH_CLI=true
export CARGO_PROFILE_RELEASE_STRIP=symbols

cargo-bundle-licenses \
  --format yaml \
  --output THIRDPARTY.yml

"${PYTHON}" -m pip install . -vv --no-deps --no-build-isolation --no-cache-dir
