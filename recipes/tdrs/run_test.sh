#!/usr/bin/env bash
set -euo pipefail

for wrapper in tdrs-cli tdrs TDRS TransDecoder; do
    "${wrapper}" --version | grep -F 'TransDecoder 7.0.0'
done

check_stage_help() {
    local applet="$1"
    local marker="$2"
    local help_log
    local status
    help_log="$(mktemp)"
    set +e
    "${applet}" -h >"${help_log}" 2>&1
    status=$?
    set -e
    if [[ "${status}" -ne 255 ]]; then
        cat "${help_log}"
        echo "${applet} -h returned ${status}, expected 255" >&2
        return 1
    fi
    grep -F "${marker}" "${help_log}" >/dev/null
}

check_stage_help TDRS.LongOrfs '.LongOrfs'
check_stage_help TDRS.Predict '.Predict'
check_stage_help TransDecoder.LongOrfs '.LongOrfs'
check_stage_help TransDecoder.Predict '.Predict'

test -s "${PREFIX}/share/tdrs/presets/mammal/preset.json"
test -s "${PREFIX}/share/tdrs/presets/mammal/hexamer.scores.gz"
test -s "${PREFIX}/share/tdrs/presets/mammal/kozak.tsv"
test -s "${PREFIX}/share/tdrs/presets/mammal/thresholds.tsv.gz"
test -s "${PREFIX}/share/tdrs/presets/mammal/training_orfs.cds.gz"

test_dir="$(mktemp -d)"
result_dir="${test_dir}/result"
{
    printf '>tx1\n'
    printf 'ATG'
    for ((i = 0; i < 299; i++)); do
        printf 'GCT'
    done
    printf 'TAA\n'
} >"${test_dir}/transcripts.fa"

TransDecoder.LongOrfs -t "${test_dir}/transcripts.fa" -O "${result_dir}"
env -u TDRS_PRESET_ROOT TransDecoder.Predict \
    -t "${test_dir}/transcripts.fa" \
    -O "${result_dir}" \
    --preset mammal \
    --threads 2

for suffix in bed cds gff3 pep; do
    test -s "${result_dir}/transcripts.fa.transdecoder.${suffix}"
done
