#!/bin/bash
set -eu -o pipefail

export CPPFLAGS="${CPPFLAGS} -I${PREFIX}/include"
export LDFLAGS="${LDFLAGS} -L${PREFIX}/lib"
export CXXFLAGS="${CXXFLAGS} -O3"

mkdir -p "${PREFIX}/bin"
TGT="$PREFIX/share/$PKG_NAME-$PKG_VERSION-$PKG_BUILDNUM"
[ -d "$TGT" ] || mkdir -p "$TGT"

case $(uname -m) in
    aarch64)
	# VerifyBamID stores missing genotypes as -1 in a plain char, which is
	# unsigned on Linux aarch64: https://github.com/Griffan/VerifyBamID/issues/104
	export CXXFLAGS="${CXXFLAGS} -march=armv8-a -fsigned-char"
	;;
    arm64)
	export CXXFLAGS="${CXXFLAGS} -march=armv8.4-a"
	;;
    x86_64)
	export CXXFLAGS="${CXXFLAGS} -march=x86-64-v3"
	;;
esac

CONFIG_ARGS=()
if [[ `uname -s` == "Darwin" ]]; then
	CONFIG_ARGS+=(-DCMAKE_FIND_FRAMEWORK=NEVER -DCMAKE_FIND_APPBUNDLE=NEVER)
fi

# CMAKE_ARGS points CMake at the conda toolchain's ar and ranlib, which it
# passes on to the htslib and libdeflate builds.
cmake -S . -B build -G Ninja ${CMAKE_ARGS} -DCMAKE_INSTALL_PREFIX="${PREFIX}" \
	-DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_COMPILER="${CXX}" \
	-DCMAKE_CXX_FLAGS="${CXXFLAGS}" \
	-Wno-dev -Wno-deprecated --no-warn-unused-cli \
	"${CONFIG_ARGS[@]+"${CONFIG_ARGS[@]}"}"

ninja -C build -j"${CPU_COUNT}"
ctest --test-dir build --output-on-failure -j"${CPU_COUNT}"

install -v -m 0755 bin/VerifyBamID "$TGT"
mkdir -p $TGT/resource $TGT/resource/exome
mv resource/1000g* $TGT/resource
mv resource/hgdp* $TGT/resource
mv resource/exome/1000g* $TGT/resource/exome
cp -f $RECIPE_DIR/verifybamid2.sh $TGT/verifybamid2
chmod a+x $TGT/verifybamid2
ln -s $TGT/verifybamid2 $PREFIX/bin/verifybamid2
