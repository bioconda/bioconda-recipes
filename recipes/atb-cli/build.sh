#!/bin/bash
set -euxo pipefail

# Dependencies are all Go-based so build with cgo can be disabled to get the same binary as the releases
export CGO_ENABLED=0

# Module and build caches in the build tree to keep things tidy.
export GOPATH="${SRC_DIR}/gopath"
export GOMODCACHE="${GOPATH}/pkg/mod"
export GOCACHE="${SRC_DIR}/gocache"
export GOFLAGS="-trimpath -mod=readonly"

# go compiler toolchain 
export GOTOOLCHAIN=local

mkdir -p "${GOMODCACHE}" "${GOCACHE}" "${PREFIX}/bin"

go build -v \
  -ldflags "-s -w -X main.version=${PKG_VERSION}" \
  -o "${PREFIX}/bin/atb" \
  ./cmd/atb

# Clean the go read-only cache 
go clean -modcache
