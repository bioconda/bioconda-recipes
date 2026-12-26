#!/bin/bash
set -ex
# Upstream setup.py declares scripts=['src/vacmap/vacmap'], but that file has
# no shebang and no __main__ guard (it is a top-level script). pip/setuptools
# do not ship it inside the package dir, so install it explicitly as package
# data and wrap it with a proper launcher.
$PYTHON -m pip install . -vv --no-deps --no-build-isolation
rm -f "$PREFIX/bin/vacmap"
install -m 644 src/vacmap/vacmap "$SP_DIR/vacmap/vacmap"
mkdir -p "$PREFIX/bin"
cat > "$PREFIX/bin/vacmap" <<EOF
#!/bin/bash
exec "$PYTHON" "$SP_DIR/vacmap/vacmap" "\$@"
EOF
chmod +x "$PREFIX/bin/vacmap"