#!/bin/bash
set -xeuo pipefail

export CPPFLAGS="${CPPFLAGS:-} -I${PREFIX}/include"
export CFLAGS="${CFLAGS:-} -I${PREFIX}/include"
export CXXFLAGS="${CXXFLAGS:-} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS:-} -L${PREFIX}/lib"
export RUSTFLAGS="${RUSTFLAGS:-} -L native=${PREFIX}/lib"

if [[ "$(uname)" == "Linux" ]]; then
    # bwa-mem3-sys compiles bwa_shm.cpp (shm_open/shm_unlink) with +whole-archive;
    # older glibc sysroots keep those symbols in librt.
    export RUSTFLAGS="${RUSTFLAGS} -C link-arg=-lrt"
fi

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

cargo install \
    --no-track \
    --locked \
    --verbose \
    --root "${PREFIX}" \
    --path . \
    --features aligner-bwa-mem3,compare,simulate
