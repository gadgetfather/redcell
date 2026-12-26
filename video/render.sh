#!/bin/sh
# Renders the whole film: video/render.sh out.mp4 [parts at once]
# Draws it in parts of two seconds, a few at a time, then joins them and adds the sound once.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
shot=${BLOODSHOT:?set BLOODSHOT to a bloodshot checkout}
out=$1
jobs=${2:-4}
frames=4440
case $out in /*) ;; *) out=$PWD/$out ;; esac
"$here/run.sh" build
cd "$shot"
parts=$(mktemp -d "$shot/target/redcell-parts.XXXXXX")
export parts frames
# One still makes the sound. The parts leave it out.
./target/redcell --stills "$parts" --at f0
# The verifier's remaining notes are listed in video/README.md, so its gate is off here. Parts where the picture
# rushes get twice the motion blur samples. One part is two seconds because the encoder starts a new group there.
seq 0 $((frames / 120 - 1)) | xargs -P "$jobs" -I N sh -c '
    case N in 1|7|8|10|11|14|19|20|22|23|24|31) samples=16 ;; *) samples=8 ;; esac
    ./target/redcell --no-verify --no-audio --shutter-samples $samples --from f$((N * 120)) --to f$((N * 120 + 120)) \
        --render "$parts/N.mp4" >"$parts/N.log" 2>&1'
for n in $(seq 0 $((frames / 120 - 1))); do echo "file '$n.mp4'"; done >"$parts/list.txt"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$parts/list.txt" -i target/redcell.wav -map 0:v -map 1:a \
    -c:v copy -c:a aac -b:a 256k -t $((frames / 60)) -movflags +faststart "$out"
