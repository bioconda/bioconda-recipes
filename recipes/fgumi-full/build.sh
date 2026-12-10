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
elif [[ "${target_platform:-}" == "osx-64" ]]; then
    # rustc invokes clang with -nodefaultlibs, omitting libclang_rt.osx.a which
    # provides ___cpu_indicator_init / ___cpu_model for bwa-mem3 x86_64 SIMD dispatch.
    CLANG_RT_LIB="$("${CC}" --print-file-name=libclang_rt.osx.a)"
    [[ -f "${CLANG_RT_LIB}" ]] || CLANG_RT_LIB="$("${CC}" --print-resource-dir)/lib/darwin/libclang_rt.osx.a"
    test -f "${CLANG_RT_LIB}"
    export RUSTFLAGS="${RUSTFLAGS} -C link-arg=${CLANG_RT_LIB}"
fi

cargo-bundle-licenses --format yaml --output THIRDPARTY.yml

cargo install \
    --no-track \
    --locked \
    --verbose \
    --root "${PREFIX}" \
    --path . \
    --features aligner-bwa-mem3,compare,simulate
