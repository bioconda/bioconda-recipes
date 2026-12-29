#!/bin/bash
set -euo pipefail

SHARE="${PREFIX}/share/${PKG_NAME}-${PKG_VERSION}"
mkdir -p "${SHARE}/model" "${SHARE}/scripts" "${PREFIX}/bin"

# Script, HMM classifier and its label map (panteraGA reads them from its own folder)
install -m 755 panteraGA "${SHARE}/panteraGA"
install -m 644 scripts/pantera_classify.R "${SHARE}/scripts/pantera_classify.R"
install -m 644 model/label_map.tsv "${SHARE}/model/label_map.tsv"
install -m 644 model/dfam_classes.tsv "${SHARE}/model/dfam_classes.tsv"
install -m 755 scripts/pantera_dfam_export.R "${SHARE}/scripts/pantera_dfam_export.R"
install -m 755 scripts/pantera_plot.R "${SHARE}/scripts/pantera_plot.R"
install -m 755 scripts/check_dfam_classes.R "${SHARE}/scripts/check_dfam_classes.R"
install -m 755 scripts/rule_coverage.R "${SHARE}/scripts/rule_coverage.R"
install -m 755 scripts/score_library.R "${SHARE}/scripts/score_library.R"
install -m 755 scripts/replay_diff.R "${SHARE}/scripts/replay_diff.R"

# HMM libraries from Zenodo -> model/hmm. conda-build may or may not strip the archive's top folder
# (pantera_hmm_v2/), so the library folder is located by its protein file.
PROT=$(find zenodo_hmm -path '*/prot/pantera_v5.cal.hmm.gz' -type f | head -n 1)
[ -n "${PROT}" ] || { echo "pantera_hmm_v2 library not found in zenodo_hmm" >&2; exit 1; }
cp -r "$(dirname "$(dirname "${PROT}")")" "${SHARE}/model/hmm"

# Relative symlink so the package stays relocatable
ln -s "../share/${PKG_NAME}-${PKG_VERSION}/panteraGA" "${PREFIX}/bin/panteraGA"
ln -s "../share/${PKG_NAME}-${PKG_VERSION}/scripts/pantera_dfam_export.R" "${PREFIX}/bin/pantera_dfam_export.R"
ln -s "../share/${PKG_NAME}-${PKG_VERSION}/scripts/pantera_plot.R" "${PREFIX}/bin/pantera_plot.R"
