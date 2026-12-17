#!/bin/bash
set -xe

# the Rust binary (the repository is the crate)
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --verbose --locked --no-track --root "${PREFIX}" --path .

# ploidyspec-plots, which draws the figures
${PYTHON} -m pip install ./plots --no-deps --no-build-isolation -vvv
