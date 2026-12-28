#!/bin/bash
set -euxo pipefail

# The pipeline scripts find delplot.R and VERSION next to themselves,
# so all of them go together in share/mitosalt; bin/ gets only wrappers.
TGT="${PREFIX}/share/mitosalt"
mkdir -p "${TGT}" "${PREFIX}/bin"

install -m 755 MitoSAlt.pl MitoSAlt_SE.pl "${TGT}/"
install -m 644 delplot.R VERSION config_human.txt config_mouse.txt "${TGT}/"

# Wrappers locate share/ relative to themselves, so they work in conda envs
# and Biocontainers alike. MITOSALT_DATA set by the user takes precedence.
for pair in mitosalt:MitoSAlt.pl mitosalt_se:MitoSAlt_SE.pl; do
  cat > "${PREFIX}/bin/${pair%%:*}" <<WRAPPER
#!/bin/bash
SHARE_DIR="\$(dirname "\$(readlink -f "\$0")")/../share/mitosalt"
export MITOSALT_DATA="\${MITOSALT_DATA:-\${SHARE_DIR}/db}"
exec perl "\${SHARE_DIR}/${pair#*:}" "\$@"
WRAPPER
  chmod 755 "${PREFIX}/bin/${pair%%:*}"
done

install -m 755 "${RECIPE_DIR}/download-mitosalt-db.sh" "${PREFIX}/bin/"

mkdir -p "${TGT}/db/genome"
touch "${TGT}/db/genome/.tmp"
