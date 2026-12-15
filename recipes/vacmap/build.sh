#!/bin/bash
set -ex
# main-branch CLI has a proper main() guard but no shebang; setuptools does
# not ship scripts= files inside the package dir. Install it explicitly as
# package data (same pattern as the v1.0.0 recipe) and wrap with a launcher.
$PYTHON -m pip install . -vv --no-deps --no-build-isolation
rm -f "$PREFIX/bin/vacmap"
install -m 644 src/vacmap/vacmap "$SP_DIR/vacmap/vacmap"
mkdir -p "$PREFIX/bin"
cat > "$PREFIX/bin/vacmap" <<EOF
#!/bin/bash
exec "$PYTHON" "$SP_DIR/vacmap/vacmap" "\$@"
EOF
chmod +x "$PREFIX/bin/vacmap"
