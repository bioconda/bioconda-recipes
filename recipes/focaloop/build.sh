#!/usr/bin/env bash
set -euxo pipefail

export FOCALOOP_PORTABLE_ISA=1
"${PYTHON}" scripts/build_native.py \
    --prefix "${PREFIX}" \
    --target-platform "${target_platform:-}"

if [[ "$(uname -s)" == "Darwin" ]]; then
    for dylib in "${PREFIX}"/share/focaloop/native_cache/*.dylib; do
        if [[ -f "${dylib}" ]]; then
            "${INSTALL_NAME_TOOL:-install_name_tool}" -id "${dylib}" "${dylib}"
        fi
    done
fi

"${PYTHON}" -m pip install . --no-deps --no-build-isolation --no-cache-dir -vv
