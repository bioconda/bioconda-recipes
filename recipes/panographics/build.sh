#!/bin/bash
set -euxo pipefail

# Upstream build.sh: javac --release 17 and jar, from the openjdk build dependency.
bash build.sh

# Upstream self-tests that need only the source tree (no JUnit; each exits non-zero on a failure).
# IoSelfTest and the real-data parts of the others need vgan's databases, which are not shipped.
# Only the tests that draw nothing are run here: the drawing tests (ViewSelfTest, ExportSelfTest,
# ReadsSelfTest) need fonts, which the build environment may not have.
mkdir -p test-classes
javac --release 17 -encoding UTF-8 -cp build/classes -d test-classes $(find test -name '*.java')
java -Djava.awt.headless=true -cp build/classes:test-classes panographics.model.NotationSelfTest \
  no-such-graph.gbz examples/rCRS.fa
java -Djava.awt.headless=true -jar PanOgraphics.jar --check examples/toy.gfa

install -d "${PREFIX}/share/${PKG_NAME}" "${PREFIX}/bin"
install -m 0644 PanOgraphics.jar "${PREFIX}/share/${PKG_NAME}/PanOgraphics.jar"
# the tiny example graph, also used by the package test (the container test has no source files)
install -d "${PREFIX}/share/${PKG_NAME}/examples"
install -m 0644 examples/toy.gfa "${PREFIX}/share/${PKG_NAME}/examples/toy.gfa"

# Launcher. Extra JVM options (e.g. -Xmx6g for euka's database) go in PANOGRAPHICS_JAVA_OPTS.
cat > "${PREFIX}/bin/panographics" <<'EOF'
#!/bin/sh
here=$(cd "$(dirname "$0")" && pwd)
exec java ${PANOGRAPHICS_JAVA_OPTS:-} -jar "${here}/../share/panographics/PanOgraphics.jar" "$@"
EOF
chmod 0755 "${PREFIX}/bin/panographics"
