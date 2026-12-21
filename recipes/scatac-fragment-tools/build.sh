#!/bin/bash
set -euxo pipefail

# rust-htslib 1.0.0 forces the hts-sys "bindgen" feature. With CI's libclang,
# bindgen emits opaque (_address-only) sam_hdr_t/BGZF structs, so rust-htslib
# fails to compile. hts-sys 2.2.1 ships prebuilt bindings that match
# rust-htslib 1.0.0, so update hts-sys, vendor the dependency tree, and strip
# the forced bindgen feature to use those prebuilt bindings instead.
cargo update --manifest-path rust/Cargo.toml -p hts-sys --precise 2.2.1
cargo vendor rust/vendor --manifest-path rust/Cargo.toml > .cargo-vendor-config.txt
mkdir -p .cargo
mv .cargo-vendor-config.txt .cargo/config.toml

python3 - <<'PY'
from pathlib import Path
import hashlib
import json

cargo_toml = Path("rust/vendor/rust-htslib/Cargo.toml")
text = cargo_toml.read_bytes()
stripped = text.replace(b'features = ["bindgen"]\n', b'')
if stripped == text:
    raise SystemExit("failed to strip bindgen feature from vendored rust-htslib")
cargo_toml.write_bytes(stripped)

checksums = Path("rust/vendor/rust-htslib/.cargo-checksum.json")
data = json.loads(checksums.read_text())
data["files"]["Cargo.toml"] = hashlib.sha256(stripped).hexdigest()
checksums.write_text(json.dumps(data))
PY

${PYTHON} -m pip install . --no-deps --no-build-isolation --no-cache-dir -vvv
