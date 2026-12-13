#!/usr/bin/env bash
set -euo pipefail

kernel_dir="$SRC_DIR/kernel"
app_dir="$PREFIX/libexec/lia"
"$BUILD_PREFIX/bin/python" "$kernel_dir/core/build.py" --prefix "$PREFIX"

install -d "$PREFIX/bin"
install -m 0644 "$kernel_dir/lia" "$app_dir/lia"
cp -R "$kernel_dir/lib" "$kernel_dir/core/licenses" "$app_dir/"
cp -R "$kernel_dir/runtime/auto-model" "$app_dir/runtime/"

cat > "$PREFIX/bin/lia" <<'SH'
#!/bin/sh
set -eu
lia_prefix=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
exec "$lia_prefix/bin/python" "$lia_prefix/libexec/lia/lia" "$@"
SH
chmod 0755 "$PREFIX/bin/lia"
