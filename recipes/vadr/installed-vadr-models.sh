#! /usr/bin/env bash
set -e
set -u
MODEL_VERSIONS="${VADRMODELDIR}/MODEL-VERSIONS.txt"

if [ -f $MODEL_VERSIONS ]; then
    AVAILABLE_MODELS=$(grep -v "^#" $MODEL_VERSIONS | awk 'NF >= 3 { print $1 }' | tr '\n' ' ')
    for vadr_model in $AVAILABLE_MODELS; do
        # written by download-vadr-models.sh: <model> <tab> <version>
        VERSION_FILE="${VADRMODELDIR}/${vadr_model}-VADR-MODEL-VERSION.txt"
        README_FILE="${VADRMODELDIR}/${vadr_model}-README.txt"
        if [ -f $VERSION_FILE ]; then
            MVERSION=$(cut -f 2 ${VERSION_FILE} | head -n 1)
            MDATE="-"
            if [ -f $README_FILE ]; then
                MDATE=$(head -n 1 ${README_FILE} | tr -d '\n')
            fi
            printf "%s\t%s\t%s\n" "${vadr_model}" "${MVERSION}" "${MDATE}"
        fi
    done
else
    echo "No VADR models found."
fi
