#!/usr/bin/env bash
set -euo pipefail

cp "${RECIPE_DIR}/LICENSE-TD2" .
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --locked --no-track --root "${PREFIX}" --path crates/td2rs-cli

mv "${PREFIX}/bin/td2rs-cli" "${PREFIX}/bin/td2rs"
ln -s td2rs "${PREFIX}/bin/TD2RS.LongOrfs"
ln -s td2rs "${PREFIX}/bin/TD2RS.Predict"
ln -s td2rs "${PREFIX}/bin/TD2"
ln -s td2rs "${PREFIX}/bin/TD2.LongOrfs"
ln -s td2rs "${PREFIX}/bin/TD2.Predict"
