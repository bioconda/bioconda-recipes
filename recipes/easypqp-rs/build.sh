#!/bin/bash
set -euxo pipefail

# Upstream ships `debug = true` and fat LTO in the workspace release profile.
# Keeping debug info makes the final fat-LTO link of this large dependency tree
# (candle, arrow/parquet, ...) need >6 GB of RAM and it gets OOM-killed, so
# build without debug info.
export CARGO_PROFILE_RELEASE_DEBUG=false

# Collect license information for the (large) Rust dependency tree.
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

# Command line tool from the workspace's `easypqp-cli` crate. Built first so
# that the Python extension below reuses the compiled dependencies. The binary
# does not necessarily end up in ./target/release (e.g. in the bioconda build
# container it did not), so ask cargo where it actually put it.
cargo build --release --bin easypqp-insilico -j "${CPU_COUNT}" \
    --message-format=json-render-diagnostics > cargo-build.json

BIN="$("${PYTHON}" - <<'EOF'
import json

for line in open("cargo-build.json"):
    if not line.startswith("{"):
        continue
    message = json.loads(line)
    if message.get("reason") == "compiler-artifact" and message.get("executable"):
        print(message["executable"])
EOF
)"
test -x "${BIN}"

mkdir -p "${PREFIX}/bin"
install -m 755 "${BIN}" "${PREFIX}/bin/easypqp-insilico"

# PyO3 extension module `easypqp_rs` (maturin, see pyproject.toml at the root).
"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv
