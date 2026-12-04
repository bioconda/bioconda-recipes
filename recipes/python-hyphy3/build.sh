#!/bin/bash
set -euxo pipefail

# Eigen is vendored via a second source entry (meta.yaml) and pointed at
# with FETCHCONTENT_SOURCE_DIR_EIGEN3 below so the build needs no network.

# ccache refuses to cache TUs compiled against a PCH unless these sloppiness
# flags are set (documented requirement for -include pch headers).
export CCACHE_SLOPPINESS="pch_defines,time_macros"

# CMAKE_ARGS carries the conda toolchain tools as bare names
# (x86_64-conda-linux-gnu-ar etc., intended for PATH lookup). CMake always
# absolutizes a relative -D path against the source dir (verified identical
# on 3.28 and 4.4), producing e.g. $SRC_DIR/x86_64-conda-linux-gnu-ar ->
# "No such file or directory" (exit 127) at the archiver step. Re-resolve
# each tool through PATH so CMake sees absolute paths; the later -D wins.
cmake -S . -B build -G Ninja \
    ${CMAKE_ARGS} \
    -DCMAKE_AR="$(command -v "${AR}")" \
    -DCMAKE_RANLIB="$(command -v "${RANLIB}")" \
    -DCMAKE_LINKER="$(command -v "${LD}")" \
    -DCMAKE_STRIP="$(command -v "${STRIP}")" \
    -DCMAKE_C_COMPILER_AR="$(command -v "${GCC_AR:-${AR}}")" \
    -DCMAKE_CXX_COMPILER_AR="$(command -v "${GCC_AR:-${AR}}")" \
    -DCMAKE_C_COMPILER_RANLIB="$(command -v "${GCC_RANLIB:-${RANLIB}}")" \
    -DCMAKE_CXX_COMPILER_RANLIB="$(command -v "${GCC_RANLIB:-${RANLIB}}")" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
    -DHYPHY3_BUILD_TESTS=OFF \
    -DHYPHY3_STANDALONE_SYMLINKS=ON \
    -DFETCHCONTENT_SOURCE_DIR_EIGEN3="${SRC_DIR}/eigen-src" \
    -DPython_EXECUTABLE="${PYTHON}"

# Several TUs (emitters, Eigen-heavy analyses, the PCH) peak at ~3G each, so
# parallelism scales with *available* memory at ~4G/job (measured -j4 peak:
# ~11.4G). This yields -j2 on bioconda's ~8.5G-free x86 builders but
# -j3/-j4 on CircleCI's roomier arm64 executors.
# /proc/meminfo is absent on macOS: awk's exit 2 would kill the script under
# errexit via the substitution, so guard it and let the fallback run.
MEM_MB=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo 2>/dev/null) || true
if [ -z "${MEM_MB}" ]; then
    # macOS has no /proc; free+inactive vm_stat pages ≈ MemAvailable.
    PAGE_KB=$(( $(sysctl -n vm.pagesize) / 1024 ))
    MEM_MB=$(vm_stat | awk -v pkb="${PAGE_KB}" \
        '/Pages free/ {f=$3} /Pages inactive/ {i=$3} \
         END {print int((f+i)*pkb/1024)}')
fi
JOBS=$(( MEM_MB / 4096 ))
# Floor at 2 (peak ~6G, proven on the x86 builders) so hosts in the 4-8G
# free band don't regress to -j1.
MIN_JOBS=$(( CPU_COUNT < 2 ? CPU_COUNT : 2 ))
JOBS=$(( JOBS < MIN_JOBS ? MIN_JOBS : JOBS ))
JOBS=$(( JOBS > CPU_COUNT ? CPU_COUNT : JOBS ))
# Floor of 1: an unset/0 CPU_COUNT (or <1G free) would otherwise give -j0.
JOBS=$(( JOBS < 1 ? 1 : JOBS ))

# Build ONLY the nanobind module — not `ninja` (all) or `ninja install`.
# The full target set includes the hyphy3 driver + apps lib + PCH the CLI
# recipe already builds; this package needs just core + emitters + _hyphy3.
# Upstream sets LIBRARY_OUTPUT_DIRECTORY to <src>/python, so the module
# lands next to the hyphy3/ wrapper source — no install step needed.
ninja -C build _hyphy3 -j"${JOBS}"

# Python module + wrapper -> site-packages.
install -d "${SP_DIR}"
cp python/_hyphy3*.so "${SP_DIR}/"
cp -r python/hyphy3 "${SP_DIR}/"
# Do not ship build artifacts that landed next to the module.
rm -rf "${SP_DIR}/hyphy3/__pycache__" "${SP_DIR}/hyphy3/tests"
