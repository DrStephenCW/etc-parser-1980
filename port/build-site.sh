#!/bin/sh
# Build the web version (WebAssembly) into site/. Serve site/ as static files.
set -e
cd "$(dirname "$0")"
GOOS=js GOARCH=wasm go build -ldflags=-s -o site/etc.wasm .
cp "$(go env GOROOT)/lib/wasm/wasm_exec.js" site/ 2>/dev/null || cp "$(go env GOROOT)/misc/wasm/wasm_exec.js" site/
ls -l site/
