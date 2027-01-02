#!/bin/bash
set -euo pipefail

mkdir -p "${PREFIX}/bin"
install -v -m 0755 admixture "${PREFIX}/bin/admixture"
