#!/bin/sh
# Build the MoonBit sky package to an ES module and copy it next to the page.
set -e
cd "$(dirname "$0")/.."
moon build --target js --release
cp _build/js/release/build/sky/sky.js demo/moonerfa_sky.js
echo "wrote demo/moonerfa_sky.js ($(wc -c < demo/moonerfa_sky.js) bytes)"
