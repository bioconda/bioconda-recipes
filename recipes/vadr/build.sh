#!/bin/bash

# Add scripts
mkdir -p ${PREFIX}/bin ${PREFIX}/share
cp *.pl ${PREFIX}/bin
cp miniscripts/*.pl ${PREFIX}/bin
chmod 755 ${PREFIX}/bin/*.pl

# Custom build of Fasta3
# patch Makefile with vadr specific changes and copy to expected name so 'build' step is linux/osx agnostic
if [ "$(uname)" == "Linux" ]; then
    patch fasta/make/Makefile.linux fasta-mods/vadr-fasta-Makefile.linux.patch
    cp fasta/make/Makefile.linux fasta/make/Makefile.vadr_install
else 
    patch fasta/make/Makefile.os_x86_64 fasta-mods/vadr-fasta-Makefile.os_x86_64.patch
    cp fasta/make/Makefile.os_x86_64 fasta/make/Makefile.vadr_install
fi
# patch defs.h with vadr specific changes
patch fasta/src/defs.h fasta-mods/vadr-fasta-defs.patch

# build fasta specific to vadr
cd fasta/src
# FASTA uses pre-C23 function declarations; GCC 15 defaults to C23
# On macOS, FASTA's link rule does not use LDFLAGS, so add the header padding
# that conda-build's install_name_tool rewrite needs to the compiler command
FASTA_CC="${CC} ${CPPFLAGS} ${CFLAGS} -std=gnu17"
if [ "$(uname)" == "Darwin" ]; then
    FASTA_CC="${FASTA_CC} -Wl,-headerpad_max_install_names"
fi
make -f ../make/Makefile.vadr_install all CC="${FASTA_CC}" LDFLAGS="${LDFLAGS}" LIB_M='-lm'
cd ../
cp {bin/*36,bin/map_db,scripts/*.pl,misc/*.pl} ${PREFIX}/bin
cp -R {doc,data,seq} ${PREFIX}/share
cd ../

# copy script to download database
chmod 755 ${RECIPE_DIR}/download-vadr-models.sh ${RECIPE_DIR}/installed-vadr-models.sh ${RECIPE_DIR}/run-vadr-local-tests.sh
cp ${RECIPE_DIR}/download-vadr-models.sh ${RECIPE_DIR}/installed-vadr-models.sh ${RECIPE_DIR}/run-vadr-local-tests.sh ${PREFIX}/bin/

# Setup shared directory
SHARE_DIR="${PREFIX}/share/${PKG_NAME}-${PKG_VERSION}"
VADR_DIR="${SHARE_DIR}/vadr"
VADRMODELDIR="${SHARE_DIR}/vadr-models"
mkdir -p ${VADR_DIR} ${VADRMODELDIR}
cp -r ./ ${VADR_DIR}/

# Install SARS-CoV-2 model (~15mb)
VADRMODELDIR="${VADRMODELDIR}" VADRVERSION="${PKG_VERSION}" BIOCONDA_BUILD=1 bash -c '${PREFIX}/bin/download-vadr-models.sh sarscov2'

# Setup the VADR env variables
mkdir -p ${PREFIX}/etc/conda/activate.d ${PREFIX}/etc/conda/deactivate.d
echo "export VADRVERSION=${PKG_VERSION}" > ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRINSTALLDIR=${PREFIX}" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRSCRIPTSDIR=${VADR_DIR}" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRMODELDIR=${VADRMODELDIR}" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRINFERNALDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADREASELDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRHMMERDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRBIOEASELDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRSEQUIPDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRBLASTDIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRFASTADIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export VADRMINIMAP2DIR=${PREFIX}/bin" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
echo "export PERL5LIB=${VADR_DIR}:${PERL5LIB}" >> ${PREFIX}/etc/conda/activate.d/vadr.sh
chmod a+x ${PREFIX}/etc/conda/activate.d/vadr.sh

# Unset them
echo "unset VADRVERSION" > ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRINSTALLDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRSCRIPTSDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRMODELDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRINFERNALDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADREASELDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRHMMERDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRBIOEASELDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRSEQUIPDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRBLASTDIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRFASTADIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset VADRMINIMAP2DIR" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
echo "unset PERL5LIB" >> ${PREFIX}/etc/conda/deactivate.d/vadr.sh
chmod a+x ${PREFIX}/etc/conda/deactivate.d/vadr.sh

# Play nicely with Docker's --entrypoint
echo "#!/usr/bin/env bash" > ${PREFIX}/bin/vadr-run.sh
echo "for f in ${PREFIX}/etc/conda/activate.d/*; do source \${f}; done" >> ${PREFIX}/bin/vadr-run.sh
echo '"$@"' >> ${PREFIX}/bin/vadr-run.sh
chmod 755 ${PREFIX}/bin/vadr-run.sh
