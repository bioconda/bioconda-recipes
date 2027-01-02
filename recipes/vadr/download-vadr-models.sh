#! /usr/bin/env bash
set -e
set -u
MODEL_VERSIONS="${VADRMODELDIR}/MODEL-VERSIONS.txt"

# Download the list of models that go with this VADR version from
# https://github.com/nawrockie/vadr-extra. That repo is tagged per VADR
# release (vadr-<version>), so use the tag when we know our version; the
# list on master is for the newest VADR release only.
MODEL_VERSIONS_REF="master"
if [[ -n "${VADRVERSION:-}" ]]; then
    MODEL_VERSIONS_REF="vadr-${VADRVERSION}"
fi
echo "Downloading list of available VADR models (vadr-extra ${MODEL_VERSIONS_REF})..."
wget --quiet -O ${MODEL_VERSIONS} https://raw.githubusercontent.com/nawrockie/vadr-extra/${MODEL_VERSIONS_REF}/MODEL-VERSIONS.txt
# fields may be separated by tabs or spaces
AVAILABLE_MODELS=$(grep -v "^#" $MODEL_VERSIONS | awk 'NF >= 3 { print $1 }' | tr '\n' ' ')

# If no model given, print help message
if [ $# -eq 0 ]; then
    echo "usage: download-vadr-models.sh MODEL_NAME [MODEL_NAME ...]"
    echo ""
    echo "Available models: ${AVAILABLE_MODELS}"
    echo ""
    echo "Example: download-vadr-models.sh sarscov2"

    exit 0
fi

# Verify VADR version matches expected
if [[ -z "${BIOCONDA_BUILD+x}" ]]; then
    CURRENT_VERSION=$(v-annotate.pl -h | head -n 2 | tail -n 1)
    EXPECTED_VERSION=$(head -n 1 ${MODEL_VERSIONS})
    if [[ "${CURRENT_VERSION}" != "${EXPECTED_VERSION}" ]]; then
        echo "Installed VADR Version: ${CURRENT_VERSION}"
        echo "Expected VADR Version: ${EXPECTED_VERSION}"
        echo "Please update your install of VADR to use the download script. Otherwise you will need to manually install the models."
        exit 1
    fi
fi

# Download model
CURRENT_DIR=$(pwd)
mkdir -p ${VADRMODELDIR}/tmp
cd $VADRMODELDIR/tmp
for model in "$@"; do
    MODEL_FOUND="0"
    for vadr_model in $AVAILABLE_MODELS; do
        if [[ "${model}" == "${vadr_model}" ]]; then
            MODEL_FOUND="1"
        fi
    done

    if [[ "${MODEL_FOUND}" == "1" ]]; then
        # #model-set	version	ftp-path	bitbucket-tag
        # calici	1.2-1	https://ftp.ncbi.nlm.nih.gov/pub/nawrocki/vadr-models/caliciviridae/1.2-1/vadr-models-calici-1.2-1.tar.gz	vadr-models-calici-1.2-1
        MVERSION=$(awk -v m="${model}" '$1 == m { print $2 }' ${MODEL_VERSIONS})
        MURL=$(awk -v m="${model}" '$1 == m { print $3 }' ${MODEL_VERSIONS})
        echo "Downloading VADR model for ${model} (${MVERSION})..."

        wget --no-verbose -O ${model}.tar.gz ${MURL}
        # use the directory the tarball actually contains; don't assume its name
        MPREFIX=$(tar -tzf ${model}.tar.gz | head -n 1 | cut -d / -f 1)
        tar -xzf ${model}.tar.gz
        rm ${model}.tar.gz
        # rename notes/readme files that every model set has, so model sets
        # don't overwrite each other's; not every model set has all of them
        for f in 00NOTES.txt 00README.txt README.md RELEASE-NOTES.txt 00RELEASE-NOTES.txt build-info.txt; do
            if [[ -f ${MPREFIX}/${f} ]]; then
                mv ${MPREFIX}/${f} ${MPREFIX}/${model}-${f#00}
            fi
        done
        printf "%s\t%s\n" "${model}" "${MVERSION}" > ${MPREFIX}/${model}-VADR-MODEL-VERSION.txt
        # cp -R, not mv: two model sets may both have a subdirectory with
        # the same name (e.g. hmm-alignments)
        cp -R ${MPREFIX}/. ${VADRMODELDIR}/
        rm -rf $VADRMODELDIR/tmp/*
        echo "VADR model for ${model} set up in ${VADRMODELDIR}"
    else
        echo "${model} is not an available VADR model, skipping..."
    fi
done
rm -rf $VADRMODELDIR/tmp/
cd ${CURRENT_DIR}

echo "Currently installed VADR models..."
installed-vadr-models.sh
