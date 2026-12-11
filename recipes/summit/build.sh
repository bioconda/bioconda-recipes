#!/bin/bash
set -euxo pipefail

# Portable binaries: the default -march=native would tie the package to the build machine's CPU.
# OpenBLAS: SUMMIT's native modules and NumPy must load one BLAS runtime (the native GxE backend checks this).
# The release tarball has no .git, so pass the commit and tracked-source digest that a build from a git checkout
# of the same tag records; the contextual GxE reference requires both.
export CMAKE_ARGS="${CMAKE_ARGS:-} -DBLA_VENDOR=OpenBLAS -DGWLDCORE_ENABLE_NATIVE_OPT=OFF \
  -DGWLDCORE_SOURCE_COMMIT=${SUMMIT_SOURCE_COMMIT} -DGWLDCORE_SOURCE_TREE_SHA256=${SUMMIT_SOURCE_TREE_SHA256}"
if [[ "${target_platform}" == osx-* ]]; then
  # Use the OpenBLAS headers of the host environment, not Accelerate's.
  export CMAKE_ARGS="${CMAKE_ARGS} -DSUMMIT_OPENBLAS_INCLUDE_DIR=${PREFIX}/include"
fi
export CMAKE_BUILD_PARALLEL_LEVEL="${CPU_COUNT:-2}"
# conda-build sets CMAKE_GENERATOR="Unix Makefiles", which scikit-build-core follows, but the build images have
# no make. Build with ninja, which is in the build requirements.
export CMAKE_GENERATOR=Ninja

# Stop if the recipe's digest is not that of this source (for example, a version bump that left commit and
# tree_sha256 unchanged). Run before pip, which adds a build directory to the source tree.
${PYTHON} "${RECIPE_DIR}/source_tree_sha256.py" "${SRC_DIR}" "${SUMMIT_SOURCE_TREE_SHA256}"

${PYTHON} -m pip install . --no-deps --no-build-isolation --no-cache-dir -vv
