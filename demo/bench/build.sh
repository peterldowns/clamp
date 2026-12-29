#!/bin/sh
# Build every comparison CLI with its toolchain's stock release settings.
# The builds are independent, so they run at once with capped job counts.
set -eu
cd "$(dirname "$0")"
pids=""
for d in cobra kong; do (cd "$d" && go build -p 2 -o textsize .) & pids="$pids $!"; done
for d in clap argh usage-rs; do (cd "$d" && cargo build --release --locked --quiet -j 2) & pids="$pids $!"; done
[ -d click/vendor ] || { uv pip install --quiet --target click/vendor click==8.5.1 & pids="$pids $!"; }
for p in $pids; do wait "$p"; done
cd ../..
mkdir -p demo/bin
blood build demo.main -o demo/bin/textsize
