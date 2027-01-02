#!/bin/bash
set -euxo pipefail

# src/ir/<platform> is the LLVM IR Blood emitted for this target
# (scripts/package-source.sh); its bootstrap.sh compiles and links it with $CC
# and the flags recorded in MANIFEST.txt.
cc="$SRC_DIR/ir-cc"
if [[ "${target_platform}" == osx-* ]]; then
    # The IR flags name --target=arm64-apple-macosx*, under which clang no longer
    # finds the conda linker and falls back to Apple's ld, which rejects conda's
    # libLTO.
    printf '#!/bin/sh\nexec "%s" --ld-path="%s" "$@"\n' \
        "$BUILD_PREFIX/bin/$CC" "$BUILD_PREFIX/bin/$LD" > "$cc"
else
    # glibc 2.17 has no getentropy and keeps pthreads, dlsym and timers in other
    # libraries.
    "$CC" $CFLAGS -c "$RECIPE_DIR/getentropy.c" -o "$SRC_DIR/getentropy.o"
    # The IR flags name --target=*-unknown-linux-gnu; the last --target wins, so
    # put conda's triple back, or clang misses its sysroot.
    cat > "$cc" <<WRAPPER
#!/bin/sh
case " \$* " in
    *" -c "*) exec "$BUILD_PREFIX/bin/$CC" "\$@" --target="$HOST" ;;
    *) exec "$BUILD_PREFIX/bin/$CC" "\$@" --target="$HOST" -fuse-ld=lld \\
        "$SRC_DIR/getentropy.o" -pthread -ldl -lrt -lm ;;
esac
WRAPPER
fi
chmod +x "$cc"

CC="$cc" JOBS="${CPU_COUNT}" sh "$SRC_DIR/src/ir/${target_platform}/bootstrap.sh"
install -d "$PREFIX/bin"
install -m 755 "$SRC_DIR/src/ir/${target_platform}/blood0" "$PREFIX/bin/bloodpints"
ln -s bloodpints "$PREFIX/bin/pints_caller"

# Replay one golden case against the installed binary. This runs here rather than in test:,
# because bioconda's mulled container test has no access to the source files.
if [ "${build_platform}" = "${target_platform}" ]; then
    work=$(mktemp -d)
    (cd "$work" && "$PREFIX/bin/pints_caller" --bam-file "$SRC_DIR/src/golden/inputs/multi.bam" --file-prefix p \
        --thread 1 --dont-check-updates --exp-type GROseq >/dev/null)
    for k in bidirectional divergent unidirectional; do
        cmp "$work/p_1_${k}_peaks.bed" "$SRC_DIR/src/golden/multi/out/p_1_${k}_peaks.bed"
    done
    rm -rf "$work"
fi
