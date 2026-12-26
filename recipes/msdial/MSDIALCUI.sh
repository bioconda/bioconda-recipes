#!/usr/bin/env bash
set -euo pipefail

# .NET loads ICU and OpenSSL dynamically, including without Conda activation.
prefix=$(dirname "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")")
export LD_LIBRARY_PATH="$prefix/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$prefix/libexec/msdial/MSDIALCUI" "$@"
