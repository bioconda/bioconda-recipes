#!/usr/bin/env bash
set -euo pipefail

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo build --release --locked

cargo_target_dir=target
if [[ -n "${CARGO_BUILD_TARGET:-}" ]]; then
    cargo_target_dir="${cargo_target_dir}/${CARGO_BUILD_TARGET}"
fi

install -d "${PREFIX}/bin" "${PREFIX}/share/tdrs/presets"
install -m 0755 "${cargo_target_dir}/release/tdrs-cli" "${PREFIX}/bin/tdrs-cli"
cp -a crates/tdrs-model/presets/. "${PREFIX}/share/tdrs/presets/"

for applet in \
    tdrs \
    TDRS \
    TDRS.LongOrfs \
    TDRS.Predict \
    TransDecoder \
    TransDecoder.LongOrfs \
    TransDecoder.Predict; do
    ln -s tdrs-cli "${PREFIX}/bin/${applet}"
done
