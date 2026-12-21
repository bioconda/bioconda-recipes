#!/bin/bash

# Needs C++17 to compile. Hopefully this won't be needed in the future
sed -i.bak 's/c++11/c++17/g' deps/libbdsg-easy/deps/DYNAMIC/CMakeLists.txt
mkdir -p deps/libbdsg-easy/deps/libbdsg/bdsg/obj
mkdir -p deps/libbdsg-easy/deps/libbdsg/lib deps/libbdsg-easy/deps/libbdsg/bin
# GNU make >=4.4 skips libbdsg-easy's phony '.pre-build' include, which created these
mkdir -p deps/libbdsg-easy/lib deps/libbdsg-easy/include
mkdir -p ${PREFIX}/bin

make cpp="h5c++"

for exe in hal2vg clip-vg halRemoveDupes halMergeChroms halUnclip filter-paf-deletions count-vg-hap-cov; do
    install -v -m 0755 ${exe} "${PREFIX}/bin"
done
