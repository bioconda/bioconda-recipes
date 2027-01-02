#!/bin/bash
set -xe

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --verbose --locked --no-track --root "${PREFIX}" --path .
