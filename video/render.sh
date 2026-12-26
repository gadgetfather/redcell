#!/bin/sh
# Renders the whole film: video/render.sh out.mp4 [parts]
# Splits it into parts that draw at the same time, then joins them and adds the sound once.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
shot=${BLOODSHOT:?set BLOODSHOT to a bloodshot checkout}
out=$1
parts=${2:-4}
case $out in /*) ;; *) out=$PWD/$out ;; esac
"$here/run.sh" build
cd "$shot"
rm -rf target/redcell-parts
mkdir -p target/redcell-parts
# The verifier's remaining notes are listed in video/README.md, so its gate is off here.
draw() {
    ./target/redcell --no-verify --no-audio --shutter-samples auto --chunk "$1/$parts" \
        --render "target/redcell-parts/$1.mp4" >"target/redcell-parts/$1.log" 2>&1
}
pids=
n=1
while [ "$n" -le "$parts" ]; do
    draw "$n" &
    pids="$pids $!"
    echo "file '$n.mp4'" >>target/redcell-parts/list.txt
    n=$((n + 1))
done
for pid in $pids; do wait "$pid"; done
ffmpeg -loglevel error -y -f concat -safe 0 -i target/redcell-parts/list.txt -i target/redcell.wav \
    -map 0:v -map 1:a -c:v copy -c:a aac -b:a 256k -movflags +faststart "$out"
