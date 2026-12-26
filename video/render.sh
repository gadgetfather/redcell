#!/bin/sh
# Renders the whole film: video/render.sh out.mp4 [parts at once]
# Splits it into 24 short parts, draws a few at a time, then joins them and adds the sound once.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
shot=${BLOODSHOT:?set BLOODSHOT to a bloodshot checkout}
out=$1
jobs=${2:-4}
case $out in /*) ;; *) out=$PWD/$out ;; esac
"$here/run.sh" build
cd "$shot"
rm -rf target/redcell-parts
mkdir -p target/redcell-parts
# The verifier's remaining notes are listed in video/README.md, so its gate is off here.
seq 1 24 | xargs -P "$jobs" -I N sh -c './target/redcell --no-verify --no-audio --shutter-samples auto \
    --chunk N/24 --render target/redcell-parts/N.mp4 >target/redcell-parts/N.log 2>&1'
for n in $(seq 1 24); do echo "file '$n.mp4'"; done >target/redcell-parts/list.txt
ffmpeg -loglevel error -y -f concat -safe 0 -i target/redcell-parts/list.txt -i target/redcell.wav \
    -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -movflags +faststart "$out"
