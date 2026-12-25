#!/bin/bash
set -euxo pipefail

cd "${SRC_DIR}/gargammel"

# gzstream/ is on the include path: its "version" file would shadow the C++ <version> header.
mv libgab/gzstream/version libgab/gzstream/version.txt

# bamtools from the bamtools package, in the layout the Makefiles expect
# (-I../bamtools/src, ../bamtools/build/src/libbamtools.a)
mkdir -p bamtools/build/src
ln -s "${PREFIX}/include/bamtools" bamtools/src
ln -s "${PREFIX}/lib/libbamtools.a" bamtools/build/src/libbamtools.a

# libgab, then the programs in src/ (no -j: the libgab Makefiles are not safe for parallel make).
# seqSim needs only zlib and takes CPPFLAGS, CXXFLAGS and LDFLAGS from the environment.
# ART is not built: seqSim replaces adptSim + art_illumina in gargammel.pl (--sim seqsim, the default).
make -C libgab CXX="${CXX}" BAMTOOLSINC="${PREFIX}/include/bamtools" BAMTOOLSLIB="${PREFIX}/lib"
binaries=(fragSim deamSim adptSim fasta2fastas damage_patterns2prof mapDamage2prof seqProf seqSim)
make -C src CXX="${CXX}" "${binaries[@]}"

# Upstream test suite (each tool, seqSim, the pipes and gargammel.pl), on the binaries in the
# source tree; the checks that compare with ART's art_illumina are skipped, as it is not built.
# tests/test_seqProf.sh needs samtools, which is not in the build environment: it runs in run_test.sh.
bash tests/run_tests.sh

# The upstream layout is kept in libexec/gargammel/ and the programs are linked from bin/:
# gargammel.pl runs src/<program> next to its resolved path, and deamSim finds its built-in
# matrices (-mat single|double) in matrices/ next to its own.
libexec="${PREFIX}/libexec/gargammel"
install -d "${PREFIX}/bin" "${libexec}/src/matrices"
for b in "${binaries[@]}"; do
    install -m 0755 "src/${b}" "${libexec}/src/"
    ln -s "../libexec/gargammel/src/${b}" "${PREFIX}/bin/${b}"
done
install -m 0644 src/matrices/*.dat "${libexec}/src/matrices/"
install -m 0755 src/makeTrustedBed.py "${libexec}/src/"
ln -s ../libexec/gargammel/src/makeTrustedBed.py "${PREFIX}/bin/makeTrustedBed.py"

sed -e '1 s|^#!.*perl.*$|#!/usr/bin/env perl|' gargammel.pl > "${libexec}/gargammel.pl"
chmod 0755 "${libexec}/gargammel.pl"
# "gargammel" as in earlier versions of this package, "gargammel.pl" as in the README
ln -s ../libexec/gargammel/gargammel.pl "${PREFIX}/bin/gargammel"
ln -s ../libexec/gargammel/gargammel.pl "${PREFIX}/bin/gargammel.pl"
