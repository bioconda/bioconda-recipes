#!/bin/bash
set -euxo pipefail

# UNetCoreograph is a script, not a python package: install the script, its toolbox and the
# trained model (loaded relative to the script) into share/ and add a wrapper to bin.
share_dir="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${share_dir}/toolbox" "${PREFIX}/bin"
cp -r UNetCoreograph.py model "${share_dir}/"
cp toolbox/*.py "${share_dir}/toolbox/"

cat > "${PREFIX}/bin/unetcoreograph" <<'EOF'
#!/usr/bin/env bash
bin_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
exec "${bin_dir}/python" "${bin_dir}/../share/unetcoreograph/UNetCoreograph.py" "$@"
EOF
chmod 755 "${PREFIX}/bin/unetcoreograph"
