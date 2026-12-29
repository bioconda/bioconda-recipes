#!/usr/bin/env bash
# Source from a CI step to run commands in the pinned environment.
export PATH="$PWD/.ci-pixi/bin:$PATH"
export PIXI_PROJECT_MANIFEST="$PWD/bioconda-utils/pixi.toml"
bioconda_pixi_hook=$(pixi shell-hook --locked --shell bash) || return
eval "$bioconda_pixi_hook"
unset bioconda_pixi_hook

# conda-forge-ci-setup falls back to the 10.9 SDK when this is unset, which
# cannot link against the 10.13 deployment target used by bioconda's
# conda-build configuration. Keep the default previously set by
# bioconda-common/common.sh, while respecting explicit overrides.
if [[ "$(uname -s)" == "Darwin" ]]; then
    export MACOSX_SDK_VERSION="${MACOSX_SDK_VERSION:-11.3}"
fi
