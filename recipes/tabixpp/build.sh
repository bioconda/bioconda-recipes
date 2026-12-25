#!/bin/bash

# The Makefile links the shared library with CXXFLAGS only (no LDFLAGS): on
# macOS, room for the install name and rpath rewrites made by conda-build
if [[ "$(uname)" == "Darwin" ]]; then
	export CXXFLAGS="${CXXFLAGS} -Wl,-headerpad_max_install_names"
fi

# Adding -v to make breaks compilation on Microsoft Azure CI
make prefix="${PREFIX}" -j"${CPU_COUNT}"
make install
