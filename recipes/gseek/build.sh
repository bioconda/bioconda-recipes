#!/bin/bash -ex

export CARGO_HOME="${SRC_DIR}/.cargo"
export CARGO_NET_GIT_FETCH_WITH_CLI=true

if [[ "$(uname -s)" == "Linux" ]]; then
  COMPAT_ARGS=(--compatibility manylinux_2_17)
else
  COMPAT_ARGS=(--compatibility off)
fi

maturin build --release --locked --strip --interpreter "${PYTHON}" "${COMPAT_ARGS[@]}" --out "${SRC_DIR}/wheels"

${PYTHON} -m pip install "${SRC_DIR}"/wheels/*.whl --no-deps --no-build-isolation --no-cache-dir -vvv
