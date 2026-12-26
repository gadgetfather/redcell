#!/bin/sh
# Runs a Bloodshot command on the Redcell film: video/run.sh verify | build | render out.mp4
# BLOODSHOT is a checkout of github.com/anomalyco/bloodshot with `scripts/bloodshot setup` done.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
shot=${BLOODSHOT:?set BLOODSHOT to a bloodshot checkout}
command=$1
shift
mkdir -p "$shot/assets/redcell/voice" "$shot/assets/redcell/cell" "$shot/assets/redcell/logo" "$shot/target"
cp "$here"/assets/*.ttf "$here"/assets/*.png "$shot/assets/redcell/"
cp "$here"/assets/voice/*.wav "$shot/assets/redcell/voice/"
cp "$here"/assets/cell/*.png "$shot/assets/redcell/cell/"
cp "$here"/assets/logo/*.png "$shot/assets/redcell/logo/"
cp "$here/redcell.blood" "$shot/src/examples/flagship/redcell.blood"
for part in race tour sound; do cp "$here/$part.blood" "$shot/src/examples/flagship/redcell_$part.blood"; done
cd "$shot"

# Bloodshot 0.1.0 stops with heap_budget_exceeded when `--shutter-samples auto` meets a frame with more
# than 64 triangles or strokes, because it sets aside too little room for them.
snap=src/host/capture/shutter_snap.blood
sed -e 's/tris: Vec.with_capacity(64)/tris: Vec.with_capacity(4096)/' \
    -e 's/strokes: Vec.with_capacity(64)/strokes: Vec.with_capacity(1024)/' "$snap" >target/snap.new
cmp -s target/snap.new "$snap" || cp target/snap.new "$snap"

# The smoke is drawn once, a picture every two seconds, and again only when ink.blood changes.
ink=src/examples/flagship/redcell_ink.blood
if ! cmp -s "$here/ink.blood" "$ink" || [ ! -f assets/redcell/smoke/f4440.png ]; then
    cp "$here/ink.blood" "$ink"
    ./scripts/bloodshot build redcell_ink
    ./target/redcell_ink --stills assets/redcell/smoke --at "$(seq -s, -f 'f%g' 0 120 4440)"
fi
exec ./scripts/bloodshot "$command" redcell "$@"
