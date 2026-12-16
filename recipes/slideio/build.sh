#!/bin/bash
set -euxo pipefail

# Conan's profiles expect unprefixed compiler tools (e.g. gcc/g++), but
# conda-forge only provides prefixed toolchain names exposed via $CC/$CXX/etc.
# Add small symlink shims so Conan's Meson/CMake toolchains can find them.
toolchain_dir="${SRC_DIR}/conda-toolchain"
mkdir -p "${toolchain_dir}"
link_tool() {
    local name="$1"
    local target="${2:-}"
    if [[ -n "${target}" ]] && command -v "${target}" >/dev/null 2>&1; then
        ln -sf "$(command -v "${target}")" "${toolchain_dir}/${name}"
    fi
}
link_tool cc "${CC:-}"
link_tool c++ "${CXX:-}"
link_tool gcc "${CC:-}"
link_tool g++ "${CXX:-}"
link_tool ar "${AR:-}"
link_tool ranlib "${RANLIB:-}"
link_tool ld "${LD:-}"
link_tool nm "${NM:-}"
link_tool objcopy "${OBJCOPY:-}"
link_tool objdump "${OBJDUMP:-}"
link_tool strip "${STRIP:-}"
export PATH="${toolchain_dir}:${PATH}"

export CONAN_HOME="${SRC_DIR}/.conan"

cd "${SRC_DIR}/extern/slideio"
"${PYTHON}" install.py -a install -c release \
    -bd "${SRC_DIR}/slideio-build" -pr "${SRC_DIR}/slideio-install"

export SLIDEIO_INSTALL_DIR="${SRC_DIR}/slideio-install/release"
cd "${SRC_DIR}"
"${PYTHON}" -m pip install . --no-deps --no-build-isolation -vv
