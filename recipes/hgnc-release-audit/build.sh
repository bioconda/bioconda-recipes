#!/usr/bin/env bash
set -euo pipefail

export CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOPROXY=off GOSUMDB=off

mkdir -p "${PREFIX}/bin"
go build -mod=readonly -trimpath -buildvcs=false -ldflags="-s -w" \
    -o "${PREFIX}/bin/hgnc-release-audit" ./cmd/hgnc-release-audit
# The release module depends only on the Go standard library.
cp "$(go env GOROOT)/LICENSE" GO-LICENSE
