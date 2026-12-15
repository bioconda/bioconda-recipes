#!/bin/bash
set -euxo pipefail

# rust-htslib 1.0.0 enables hts-sys bindgen, which can bind against an
# incompatible system HTSlib header and replace structs with opaque
# _address-only types. Use hts-sys's bundled prebuilt bindings instead.
mkdir -p rust/.cargo
cargo fetch --manifest-path rust/Cargo.toml
cargo vendor --manifest-path rust/Cargo.toml rust/vendor > rust/.cargo/config.toml

python3 - <<'PY'
from pathlib import Path

cargo_toml = Path("rust/vendor/rust-htslib/Cargo.toml")
text = cargo_toml.read_text()
text = text.replace('features = ["bindgen"]\n', '')
cargo_toml.write_text(text)
PY

${PYTHON} -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv
