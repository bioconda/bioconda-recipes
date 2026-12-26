#!/usr/bin/env bash
set -xeo pipefail

export CARGO_PROFILE_RELEASE_STRIP=symbols

cargo-bundle-licenses \
  --format yaml \
  --output THIRDPARTY.yml

cargo install \
  --locked \
  --no-track \
  --root "${PREFIX}" \
  --path crates/samx
