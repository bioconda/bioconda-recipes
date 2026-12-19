#!/bin/bash
set -euo pipefail

# ---------------------------------------------------------------------------
# Build CNEX with the conda toolchain.
#
# Upstream Makefile assumptions that do not hold on conda build nodes:
#   1. -march=native is not portable across build/run CPUs.
#   2. The upstream RPATH points into the build tree; conda installs the
#      shared library into $PREFIX/lib instead.
# ---------------------------------------------------------------------------
python - <<'PY'
path = "Makefile"
text = open(path).read()

# Respect the conda toolchain exported by conda-build.
text = text.replace("CXX      := g++", "CXX      ?= g++")

text = text.replace(" -march=native", "")

text = text.replace(
    "PARASAIL_RPATH := -Wl,-rpath,$(CURDIR)/$(PARASAIL_SRC)/lib",
    "PARASAIL_RPATH := -Wl,-rpath,'$$ORIGIN/../lib'",
)

open(path, "w").write(text)
PY

grep -n "CXX\|PARASAIL_RPATH" Makefile | head

# Parasail first, library target only. Its CMake project builds test binaries
# as part of `all`, and those tests do not compile with newer C compilers.
# cmake >= 4 also rejects parasail's old cmake_minimum_required().
cmake -S src/parasail -B src/parasail/build \
    -DCMAKE_BUILD_TYPE=Release \
    -DBUILD_SHARED_LIBS=ON \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build src/parasail/build -j"${CPU_COUNT:-1}" --target parasail
mkdir -p src/parasail/lib
cp -a src/parasail/build/libparasail.so* src/parasail/lib/

# pigz and zlib-ng are not built here: the conda `pigz` package is used at
# runtime, and zlib comes from the host environment.
#
# The upstream Makefile hard-codes LDFLAGS, which hides conda's -L$PREFIX/lib
# and breaks `-lz`. Override it on the command line; conda-build rewrites the
# build-prefix RPATH to $ORIGIN/../lib in the installed binaries.
make -j"${CPU_COUNT:-1}" \
    CXX="${CXX:-g++}" \
    LDFLAGS="-L${PREFIX}/lib -Wl,-rpath,${PREFIX}/lib -lpthread -lz" \
    mertable validate assemble

# ---------------------------------------------------------------------------
# Install layout
#
#   $PREFIX/bin/{mertable,validate,assemble}   real binaries
#   $PREFIX/lib/libparasail.so*                shared library
#   $PREFIX/share/cnex/                        Python driver + config
#   $PREFIX/share/cnex/bin/*                   symlinks expected by config.py
#   $PREFIX/bin/cnex                           entry point
# ---------------------------------------------------------------------------
mkdir -p "$PREFIX/bin" "$PREFIX/lib" "$PREFIX/share/cnex/bin" "$PREFIX/share/cnex/src"

install -m 0755 mertable validate assemble "$PREFIX/bin/"
cp -a src/parasail/lib/libparasail.so* "$PREFIX/lib/"

install -m 0755 cnex "$PREFIX/share/cnex/cnex"
install -m 0644 config.example.py "$PREFIX/share/cnex/config.py"
install -m 0755 src/00.filter_msa.py "$PREFIX/share/cnex/src/"
install -m 0644 README.md LICENSE "$PREFIX/share/cnex/"

# config.py resolves these as ROOT/bin/<tool>
ln -sf ../../../bin/mertable "$PREFIX/share/cnex/bin/mertable"
ln -sf ../../../bin/validate "$PREFIX/share/cnex/bin/validate"
ln -sf ../../../bin/assemble "$PREFIX/share/cnex/bin/assemble"

# Use the conda pigz from PATH instead of the bundled submodule build.
sed -i 's|^PIGZ     = .*|PIGZ     = "pigz"|' "$PREFIX/share/cnex/config.py"
grep -n "^PIGZ" "$PREFIX/share/cnex/config.py"

cat > "$PREFIX/bin/cnex" <<'EOF'
#!/bin/bash
set -euo pipefail
SELF="$(readlink -f "${BASH_SOURCE[0]}")"
PREFIX_DIR="$(cd "$(dirname "$SELF")/.." && pwd)"
export CNEX_HOME="$PREFIX_DIR/share/cnex"
exec python "$CNEX_HOME/cnex" "$@"
EOF
chmod 0755 "$PREFIX/bin/cnex"

# ---------------------------------------------------------------------------
# Sanity checks during the build
# ---------------------------------------------------------------------------
"$PREFIX/bin/mertable" --help > /dev/null 2>&1 || test $? -eq 1
"$PREFIX/bin/validate" --help > /dev/null 2>&1 || test $? -eq 1
"$PREFIX/bin/assemble" --help > /dev/null 2>&1 || test $? -eq 1
"$PREFIX/bin/cnex" --version
