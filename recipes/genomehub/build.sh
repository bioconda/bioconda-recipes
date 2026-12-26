#!/bin/bash

set -o xtrace -o nounset -o pipefail -o errexit

export CGO_ENABLED=0
export GOPATH="${PWD}/.gopath"
export GOCACHE="${PWD}/.cache"

mkdir -p "${GOPATH}" "${GOCACHE}" "${PREFIX}/bin"

go build \
  -trimpath \
  -o="${PREFIX}/bin/genomehub" \
  -ldflags="-s -w -X github.com/luizeduardocarvalho/genomehub/cmd.version=${PKG_VERSION}" \
  .
