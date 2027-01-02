#!/usr/bin/env bash
set -e

install -d "$PREFIX/bin" "$PREFIX/share/scdenofuse/data"
cp -R scDenoFuse.py bin scripts "$PREFIX/share/scdenofuse/"
install -m 644 data/blacklist_hg38_GRCh38_v2.5.1.tsv.gz data/README.md \
    "$PREFIX/share/scdenofuse/data/"

cat > "$PREFIX/bin/scdenofuse" <<'WRAPPER'
#!/bin/sh
bin_dir=$(dirname "$0")
exec "$bin_dir/python" "$bin_dir/../share/scdenofuse/scDenoFuse.py" "$@"
WRAPPER
chmod 755 "$PREFIX/bin/scdenofuse"
