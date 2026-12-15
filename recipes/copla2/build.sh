#!/bin/bash
set -euo pipefail

# Scripts (copla2.py imports psani.py from its own directory)
mkdir -p "${PREFIX}/bin"
install -m 755 bin/copla2.py bin/copla2_prepare_queries.py bin/copla2_setup_db.py \
    bin/psani.py "${PREFIX}/bin/"

# Manifests of the reference databases (with the unversioned links Copla_RS224 and
# Copla_RS200) and the test plasmids, as in the repository
mkdir -p "${PREFIX}/share/copla2"
cp -R databases test "${PREFIX}/share/copla2/"
