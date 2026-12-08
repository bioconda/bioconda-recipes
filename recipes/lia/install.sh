#!/usr/bin/env bash
set -euo pipefail

kernel_dir="$SRC_DIR/kernel"
app_dir="$PREFIX/libexec/lia"
runtime_platform=$("$BUILD_PREFIX/bin/python" - <<'PY'
import platform
import sys

machine = platform.machine().lower()
arch = {"x86_64": "x64", "aarch64": "arm64", "arm64": "arm64"}[machine]
print(f"{sys.platform}-{arch}")
PY
)
workers="$app_dir/runtime/$runtime_platform"
install -d "$PREFIX/bin" "$workers"
install -m 0644 "$kernel_dir/lia" "$app_dir/lia"
cp -R "$kernel_dir/lib" "$kernel_dir/core/licenses" "$app_dir/"
cp -R "$kernel_dir/runtime/auto-model" "$app_dir/runtime/"
cp -p "$kernel_dir/runtime/$runtime_platform/"* "$workers/"

"$BUILD_PREFIX/bin/python" - "$workers" <<'PY'
import hashlib
import json
from pathlib import Path
import subprocess
import sys

root = Path(sys.argv[1])
prefix_lib = root.parents[3] / "lib"
manifest_path = root / "sha256.json"
manifest = json.loads(manifest_path.read_text())
for name, expected in manifest.items():
    if Path(name).name != name:
        raise ValueError(f"Invalid worker name: {name}")
    worker = root / name
    if hashlib.sha256(worker.read_bytes()).hexdigest() != expected:
        raise ValueError(f"Worker checksum mismatch: {name}")
    if sys.platform == "darwin":
        dependencies = subprocess.check_output(["otool", "-L", worker], text=True)
        for line in dependencies.splitlines()[1:]:
            dependency = line.strip().split(" (", 1)[0]
            if dependency.startswith(f"{prefix_lib}/"):
                relocated = "@rpath/" + dependency[len(str(prefix_lib)) + 1:]
                subprocess.run(
                    ["install_name_tool", "-change", dependency, relocated, worker],
                    check=True,
                )
        subprocess.run(["codesign", "--force", "--sign", "-", worker], check=True)
    else:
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
