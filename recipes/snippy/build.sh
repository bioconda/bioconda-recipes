#!/bin/bash
set -euo pipefail

mkdir -p "${PREFIX}/bin" "${PREFIX}/etc" "${PREFIX}/perl5"
cp -r bin/* "${PREFIX}/bin/"
cp -r etc/* "${PREFIX}/etc/"
cp -r perl5/* "${PREFIX}/perl5/"
