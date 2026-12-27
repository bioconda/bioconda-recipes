#!/bin/bash -ex

export CARGO_HOME="${SRC_DIR}/.cargo"
export CARGO_NET_GIT_FETCH_WITH_CLI=true

maturin build --release --locked --strip --interpreter "${PYTHON}" --compatibility manylinux_2_17 --out "${SRC_DIR}/wheels"

${PYTHON} -m pip install "${SRC_DIR}"/wheels/*.whl --no-deps --no-build-isolation --no-cache-dir -vvv
