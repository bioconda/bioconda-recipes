#!/bin/bash
set -euxo pipefail

export CFLAGS="${CFLAGS} -O3"
make csa-mem CC="${CC}"
make install PREFIX="${PREFIX}"
