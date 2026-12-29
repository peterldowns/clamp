#!/bin/sh
# Build and run a cut of the teaser inside a Bloodshot checkout.
# Usage: BLOODSHOT_DIR=/path/to/bloodshot demo/video/render.sh [wide|tall] [verify|beats|strip|render] [args...]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
: "${BLOODSHOT_DIR:?set BLOODSHOT_DIR to a checkout of github.com/anomalyco/bloodshot after ./scripts/bloodshot setup}"
film=clamp_teaser
out=clamp-teaser
case "${1:-}" in
    wide) shift ;;
    tall) shift; film=clamp_teaser_tall; out=clamp-teaser-tall ;;
esac
cp "$here"/clamp_teaser*.blood "$BLOODSHOT_DIR/src/examples/flagship/"
mkdir -p "$BLOODSHOT_DIR/target/clamp"
cp "$here/../../assets/clamp-steel.png" "$BLOODSHOT_DIR/target/clamp/clamp.png"
cp "$here/../../assets/logo.png" "$BLOODSHOT_DIR/target/clamp/logo.png"
cd "$BLOODSHOT_DIR"
cmd=${1:-render}
[ $# -eq 0 ] || shift
if [ "$cmd" = render ] && [ $# -eq 0 ]; then
    mkdir -p "$here/out"
    # Verify reports the display type's halo as red-on-red and the menus' hard cuts as pops, both
    # intended. Run `render.sh verify` to see the full list; clip, overlap and overflow must be 0.
    set -- "$here/out/$out.mp4" --no-verify
fi
exec ./scripts/bloodshot "$cmd" "$film" "$@"
