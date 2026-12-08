#!/usr/bin/env bash
set -euo pipefail

kernel_dir="$SRC_DIR/kernel"
app_dir="$PREFIX/libexec/lia"
workers="$app_dir/runtime/linux-x64"
install -d "$PREFIX/bin" "$workers"
install -m 0644 "$kernel_dir/lia" "$app_dir/lia"
cp -R "$kernel_dir/lib" "$kernel_dir/core/licenses" "$app_dir/"
cp -R "$kernel_dir/runtime/auto-model" "$app_dir/runtime/"
cp -p "$kernel_dir"/runtime/linux-x64/* "$workers/"

"$BUILD_PREFIX/bin/python" - "$workers" <<'PY'
import hashlib
import json
from pathlib import Path
import subprocess
import sys

root = Path(sys.argv[1])
manifest_path = root / "sha256.json"
manifest = json.loads(manifest_path.read_text())
for name, expected in manifest.items():
    if Path(name).name != name:
        raise ValueError(f"Invalid worker name: {name}")
    worker = root / name
    if hashlib.sha256(worker.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Worker checksum mismatch: {name}")
    subprocess.run(
        ["patchelf", "--set-rpath", "$ORIGIN/../../../../lib", worker],
        check=True,
    )
    manifest[name] = hashlib.sha256(worker.read_bytes()).hexdigest()
manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")
PY

cat > "$PREFIX/bin/lia" <<'SH'
#!/bin/sh
set -eu
lia_prefix=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
exec "$lia_prefix/bin/python" "$lia_prefix/libexec/lia/lia" "$@"
SH
chmod 0755 "$PREFIX/bin/lia"
