#!/usr/bin/env bash
set -eux

mkdir -p "${PREFIX}/bin"
install -m 755 iupak "${PREFIX}/bin/"
