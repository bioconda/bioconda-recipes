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

if [[ "$(uname -s)" == "Darwin" ]]; then
    # Conan's fix_apple_shared_install_name() resolves otool and
    # install_name_tool via `xcrun --find`, which can fail when conda-forge's
    # SDKROOT points at a non-default SDK. Return the conda-forge toolchain
    # binaries already exposed through OTOOL/INSTALL_NAME_TOOL instead.
    cat > "${toolchain_dir}/xcrun" <<'SHIM'
#!/bin/bash

args=("$@")
find_mode=0
tool=""
i=0
while [[ ${i} -lt ${#args[@]} ]]; do
    arg="${args[${i}]}"
    case "${arg}" in
        -sdk|--sdk|--toolchain)
            i=$((i + 2))
            ;;
        -f|--find)
            find_mode=1
            i=$((i + 1))
            ;;
        --find=*)
            find_mode=1
            tool="${arg#--find=}"
            break
            ;;
        -*)
            i=$((i + 1))
            ;;
        *)
            if [[ ${find_mode} -eq 1 ]]; then
                tool="${arg}"
            fi
            break
            ;;
    esac
done

if [[ ${find_mode} -eq 1 && -n "${tool}" ]]; then
    case "${tool}" in
        otool) candidate="${OTOOL:-}" ;;
        install_name_tool) candidate="${INSTALL_NAME_TOOL:-}" ;;
        *) candidate="" ;;
    esac
    if [[ -n "${candidate}" ]] && command -v "${candidate}" >/dev/null 2>&1; then
        command -v "${candidate}"
        exit 0
    fi
fi

exec /usr/bin/xcrun "$@"
SHIM
    chmod +x "${toolchain_dir}/xcrun"
fi

# Store the Conan cache next to the per-variant work directory so conda-build
# does not discard compiled dependencies when it resets the work directory
# between Python variant builds.
export CONAN_HOME="$(cd "${SRC_DIR}/.." && pwd)/.conan"

cd "${SRC_DIR}/extern/slideio"
"${PYTHON}" install.py -a install -c release \
    -bd "${SRC_DIR}/slideio-build" -pr "${SRC_DIR}/slideio-install"

export SLIDEIO_INSTALL_DIR="${SRC_DIR}/slideio-install/release"
cd "${SRC_DIR}"
"${PYTHON}" -m pip install . --no-deps --no-build-isolation -vv
