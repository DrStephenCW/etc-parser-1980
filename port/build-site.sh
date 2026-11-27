#!/bin/sh
# Build the web version (WebAssembly) into site/. Serve site/ as static files.
set -e
cd "$(dirname "$0")"
GOOS=js GOARCH=wasm go build -ldflags=-s -o site/etc.wasm .
cp "$(go env GOROOT)/lib/wasm/wasm_exec.js" site/ 2>/dev/null || cp "$(go env GOROOT)/misc/wasm/wasm_exec.js" site/
ls -l site/

# deploy/: the same page as a standalone file for any static web server
# (site/index.html leaves out <!doctype html> and <head> because the
# Claude artifact host adds them).
mkdir -p deploy
{ printf '<!doctype html>\n<html lang="en">\n<head>\n<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">\n'
  sed -n '1,/^<\/style>/p' site/index.html
  printf '</head>\n<body>\n'
  sed '1,/^<\/style>/d' site/index.html
  printf '</body>\n</html>\n'; } > deploy/index.html
cp site/etc.wasm site/wasm_exec.js deploy/
ls -l deploy/
