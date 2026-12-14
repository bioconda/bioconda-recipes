#!/usr/bin/env bash
set -euo pipefail

export CARGO_NET_OFFLINE="${CARGO_NET_OFFLINE:-true}"
export RUST_BACKTRACE=1
if [[ -n "${SRC_DIR:-}" ]]; then
  export CARGO_HOME="${CARGO_HOME:-${SRC_DIR}/.cargo}"
fi

# Pure-std Rust crate with zero external crate dependencies (no third-party license bundle needed)
cargo install --no-track --locked --root "${PREFIX}" --path 02_scripts/core_rust

install -d \
  "${PREFIX}/bin" \
  "${PREFIX}/share/dddh/R/models" \
  "${PREFIX}/share/dddh/workflows"

install -m 0755 02_scripts/cli/dddh "${PREFIX}/bin/dddh"

cp 02_scripts/R/*.R "${PREFIX}/share/dddh/R/"
cp 02_scripts/R/models/ggdc3_calibrated_n56.rds "${PREFIX}/share/dddh/R/models/"
cp 02_scripts/R/models/ggdc3_calibrated_n56.json "${PREFIX}/share/dddh/R/models/"
cp 02_scripts/workflows/* "${PREFIX}/share/dddh/workflows/"
