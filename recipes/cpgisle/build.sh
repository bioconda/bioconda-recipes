#!/bin/bash
set -euo pipefail

# Bioconda's osx-64 CI provides only the macOS 10.9 SDK, which lacks symbols
# the Rust standard library links against (openat, unlinkat, fdopendir). Link
# against the runner's Xcode SDK instead; the deployment target (macOS 11.0,
# conda_build_config.yaml) still sets the oldest supported macOS.
if [[ "${target_platform}" == "osx-64" ]]; then
  sdk="$(xcrun --sdk macosx --show-sdk-path)"
  export SDKROOT="${sdk}" CONDA_BUILD_SYSROOT="${sdk}"
  echo "Using macOS SDK ${sdk}"
fi

# Licenses of the Rust dependencies, shipped with the package (about.license_file).
cargo-bundle-licenses --format yaml --output THIRDPARTY.yml
cargo install --no-track --locked --verbose --root "${PREFIX}" --path crates/cpgisle
