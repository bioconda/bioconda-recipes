#!/bin/bash
set -euo pipefail

# Build the shaded executable fat jar (cli/target/jmztabm-cli-<ver>.jar).
# -DskipTests: upstream CI runs the tests; some hit CV web services.
# revisionOnScmFailure: the tarball has no .git dir, which buildnumber-maven-plugin
# treats as an SCM failure; the value only lands in manifest metadata.
mvn -B -DskipTests \
    -Dmaven.buildNumber.revisionOnScmFailure="${PKG_VERSION}" \
    package

jar="cli/target/jmztabm-cli-${PKG_VERSION}.jar"
test -f "${jar}"   # fail loudly if the shade output is missing

share_dir="${PKG_PREFIX}/share/${PKG_NAME}-${PKG_VERSION}"
mkdir -p "${share_dir}" "${PREFIX}/bin"
cp "${jar}" "${share_dir}/jmztabm-cli.jar"

# Wrapper keeps the memory defaults of the previous bioconda wrapper.
cat << EOF > "${PREFIX}/bin/jmztab-m"
#!/bin/bash
exec java \${JAVA_OPTS:--Xms512m -Xmx1g} -jar "${share_dir}/jmztabm-cli.jar" "\$@"
EOF
chmod +x "${PREFIX}/bin/jmztab-m"
