#!/bin/bash
set -euo pipefail

DATA_DIR="${PREFIX}/share/${PKG_NAME}"
mkdir -p "${PREFIX}/bin" "${DATA_DIR}/hmmdbs" "${DATA_DIR}/diamond_refdbs"

# Install the Python sources and only the data the packaged tools read, under
# $PREFIX/share/palm_annot/ (palm_annot.py resolves files relative to RepoDir).
cp -r py "${DATA_DIR}/"
# palm_nuc_search.py is a standalone tool and the only reader of hmmdbs/palm;
# neither is packaged.
rm -f "${DATA_DIR}/py/palm_nuc_search.py"
cp -r motif_hmms motif_stos pssms "${DATA_DIR}/"
cp diamond_refdbs/rdrp_plus_abc.dmnd "${DATA_DIR}/diamond_refdbs/"

# Only the plain-text HMM databases are needed: they are read by hmmsearch,
# which does not use the pressed .h3* files (those are for hmmscan).
cp hmmdbs/rdrp_plus hmmdbs/rdrp_minus hmmdbs/motifs "${DATA_DIR}/hmmdbs/"

chmod -R u+w "${DATA_DIR}"
find "${DATA_DIR}/py" -name '*.py' -exec chmod 0755 {} +
# Two of the exposed scripts hard-code /usr/bin/python3; use the conda python.
sed -i.bak '1s|^#!/usr/bin/python3$|#!/usr/bin/env python3|' "${DATA_DIR}"/py/*.py
rm -f "${DATA_DIR}"/py/*.bak

# Patch palm_annot.py so:
#   1. RepoDir is pinned to DATA_DIR (and respects PALM_ANNOT_DIR override,
#      matching the convention already used by the helper scripts).
#   2. palmscan2 is invoked from PATH instead of "${RepoDir}/bin/palmscan2",
#      because the binary now ships in the separate palmscan conda package.
python - "${DATA_DIR}/py/palm_annot.py" "${DATA_DIR}/" <<'PY'
import sys, pathlib
script, data_dir = sys.argv[1], sys.argv[2]
p = pathlib.Path(script)
text = p.read_text()
old = 'RepoDir = os.path.dirname(os.path.realpath(__file__ + "/..")) + "/"\nassert os.path.isdir(RepoDir)\n'
new = (
    'RepoDir = os.environ.get("PALM_ANNOT_DIR", "%s")\n'
    'if not RepoDir.endswith("/"):\n'
    '\tRepoDir += "/"\n'
    'assert os.path.isdir(RepoDir)\n'
) % data_dir
if old not in text:
    sys.exit("RepoDir block not found in palm_annot.py; recipe needs update")
text = text.replace(old, new)
text = text.replace('RepoDir + "bin/palmscan2"', '"palmscan2"')
p.write_text(text)
PY

# Expose user-facing CLIs in $PREFIX/bin via symlinks.
for s in palm_annot.py fev2tsv.py \
         palm_annot_fasta_select_intact_pp.py \
         palm_annot_fasta_trim_intact_palmcore.py; do
  ln -sf "${DATA_DIR}/py/${s}" "${PREFIX}/bin/${s}"
done
