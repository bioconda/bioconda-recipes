#!/bin/bash
set -ex

# bioconda's CMAKE_ARGS hands CMake bare tool names; CMake absolutizes
# relative -D paths against SRC_DIR -> "No such file" (exit 127) at the
# archiver step. Re-resolve through PATH so the overrides win.
# HYPHY3_STANDALONE_SYMLINKS: install the 18 hyphy3-* names as symlinks to
# the driver (argv[0] dispatch) instead of separate executables.
# Eigen comes from the conda eigen package (headers-only); Python bindings
# are disabled here — they build in the python-hyphy3 recipe.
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
    -DHYPHY3_BUILD_TESTS=OFF \
    -DHYPHY3_STANDALONE_SYMLINKS=ON \
    -DCMAKE_DISABLE_FIND_PACKAGE_Python=ON \
    -DFETCHCONTENT_SOURCE_DIR_EIGEN3="${PREFIX}/include/eigen3"

# Several TUs peak at ~3G, so jobs scale with available memory (~4G/job):
# -j2 on the ~8.5G-free x86 containers, more on arm64 executors. OOM kills
# present as silent stalls — the CI "timeout" this prevents.
MEM_MB=$(awk '/MemAvailable/ {print int($2/1024)}' /proc/meminfo 2>/dev/null) || true
if [ -z "${MEM_MB}" ]; then
    # macOS has no /proc; free+inactive vm_stat pages ≈ MemAvailable.
    PAGE_KB=$(( $(sysctl -n vm.pagesize) / 1024 ))
    MEM_MB=$(vm_stat | awk -v pkb="${PAGE_KB}" \
        '/Pages free/ {f=$3} /Pages inactive/ {i=$3} \
         END {print int((f+i)*pkb/1024)}')
fi
JOBS=$(( MEM_MB / 4096 ))
# Floor at 2 (proven on x86), cap at CPU_COUNT, never below 1.
MIN_JOBS=$(( CPU_COUNT < 2 ? CPU_COUNT : 2 ))
JOBS=$(( JOBS < MIN_JOBS ? MIN_JOBS : JOBS ))
JOBS=$(( JOBS > CPU_COUNT ? CPU_COUNT : JOBS ))
JOBS=$(( JOBS < 1 ? 1 : JOBS ))

cmake --build build --parallel "${JOBS}"
cmake --install build
