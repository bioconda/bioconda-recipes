#!/bin/bash
set -eo pipefail
mv DESCRIPTION DESCRIPTION.old
grep -v '^Priority: ' DESCRIPTION.old > DESCRIPTION
mkdir -p ~/.R
echo -e "CC=$CC
FC=$FC
CXX=$CXX
CXX98=$CXX
CXX11=$CXX
CXX14=$CXX" > ~/.R/Makevars
# src/Makevars runs `blood build` for the static cache archive; Blood is in the build env.
export BLOOD="$BUILD_PREFIX/bin/blood"
$R CMD INSTALL --build .
