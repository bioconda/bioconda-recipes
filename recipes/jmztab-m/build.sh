#!/bin/bash
set -euo pipefail

# Shaded executable fat jar. The source tarball has no .git dir, so give
# buildnumber-maven-plugin a fallback revision (manifest metadata only).
mvn -B -DskipTests -Dmaven.buildNumber.revisionOnScmFailure="${PKG_VERSION}" package

mkdir -p "${PREFIX}/share/jmztab-m" "${PREFIX}/bin"
cp "cli/target/jmztabm-cli-${PKG_VERSION}.jar" "${PREFIX}/share/jmztab-m/jmztabm-cli.jar"

# Relocatable wrapper: noarch packages must not reference the build prefix.
# Default JVM memory flags; override via JAVA_OPTS.
cat << 'EOF' > "${PREFIX}/bin/jmztab-m"
#!/bin/bash
set -euo pipefail
dir="$(cd "$(dirname "$0")" && pwd)"
exec java ${JAVA_OPTS:--Xms512m -Xmx1g} -jar "${dir}/../share/jmztab-m/jmztabm-cli.jar" "$@"
EOF
chmod +x "${PREFIX}/bin/jmztab-m"
