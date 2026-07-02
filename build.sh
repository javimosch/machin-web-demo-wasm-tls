#!/usr/bin/env bash
# Build the demo: the wasm client + the TLS-serving native binary.
# Needs machin v0.92.0+ (serve_tls) and zig (the C->wasm compiler, for --target wasm).
set -e
cd "$(dirname "$0")"
MACHIN="${MACHIN:-machin}"

"$MACHIN" encode framework/reactive.src client.src > client.mfl
"$MACHIN" build client.mfl --target wasm -o app.wasm

"$MACHIN" encode framework/machweb.src server.src > server.mfl
"$MACHIN" build server.mfl -o app

echo "built ./app.wasm ($(wc -c < app.wasm) bytes) and ./app"
