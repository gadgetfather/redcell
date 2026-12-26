#!/bin/sh
# Times Redcell and Apple Numbers opening the same files, as docs/benchmarks.md describes.
#
#   sh mac/bundle.sh                     # builds dist/Redcell.app
#   sh bench/numbers/run.sh [FOLDER]     # makes the files, then five rounds, about half an hour
#
# Needs a Mac with Numbers and the Xcode command line tools. Quit both apps first: this starts and quits them, and
# stops if Numbers holds any document but the one it opened. macOS asks once whether your terminal may control Numbers.
# ROUNDS=1 makes a quick try, and NUMBERS=/path/to/Numbers.app and REDCELL=/path/to/Redcell.app say where the apps are.
# Workbooks that Excel saved are timed too if they are in FOLDER as E.xlsx and F.xlsx: docs/benchmarks.md says which. Results go to FOLDER/results.txt.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd -P)
out=${1:-/tmp/redcell-bench}
redcell=${REDCELL:-$root/dist/Redcell.app}
numbers=${NUMBERS:-/Applications/Numbers.app}
[ -d "$redcell" ] || { echo "Build Redcell first: sh mac/bundle.sh"; exit 1; }
[ -d "$numbers" ] || { echo "No Numbers at $numbers"; exit 1; }
mkdir -p "$out"
out=$(cd "$out" && pwd)
swiftc -O "$here/time_open.swift" -o "$out/time_open"
swiftc -O "$here/helpers.swift" -o "$out/helpers"

# Keeps what a measurement prints, and stops if it fails.
note() { line=$("$@"); echo "$line" | tee -a "$results"; }

quit_numbers() { osascript "$here/quit_numbers.applescript" "$1"; while pgrep -qf "^$numbers/Contents/MacOS/"; do sleep 0.2; done; }

if [ ! -f "$out/C.numbers" ]; then
  (cd "$root" && blood build --release cli_app.main -o "$out/redcell")
  python3 "$here/make_files.py" "$out"
  "$out/redcell" convert "$out/A.redcell" "$out/A.xlsx"
  "$out/redcell" convert "$out/B.csv" "$out/B.xlsx"
  "$out/redcell" convert "$out/C.redcell" "$out/C.xlsx"
  "$out/redcell" convert "$out/B.csv" "$out/B.redcell"
  python3 "$here/without_results.py" "$out/C.xlsx" "$out/D.xlsx"
  # Only Numbers writes its own format.
  for name in A B C E F; do
    [ -f "$out/$name.xlsx" ] || continue
    "$out/time_open" "$numbers" "$out/$name.xlsx" "making $name.numbers" keep
    osascript "$here/save_numbers.applescript" "$name" "$out/$name.numbers"
    quit_numbers "$name"
  done
fi

results=$out/results.txt
{ sw_vers -productVersion; sysctl -n machdep.cpu.brand_string; pmset -g batt | head -1; } > "$results"
for round in $(seq "${ROUNDS:-5}"); do
  for file in A.numbers B.numbers C.numbers E.numbers F.numbers A.redcell B.redcell C.redcell A.xlsx B.csv B.xlsx C.xlsx D.xlsx E.xlsx F.xlsx; do
    [ -f "$out/$file" ] || continue
    sleep 2
    note "$out/time_open" "$redcell" "$out/$file" "$file#$round"
    sleep 2
    case "$file" in *.redcell) continue ;; esac
    note "$out/time_open" "$numbers" "$out/$file" "$file#$round" keep
    if [ "$file" = C.numbers ]; then
      sleep 5
      note sh "$here/memory.sh" "$out/helpers" "$numbers"
    fi
    quit_numbers "${file%%.*}"
  done
  # Redcell's memory, with the same file open for as long.
  "$out/time_open" "$redcell" "$out/C.numbers" "memory#$round" keep > /dev/null
  sleep 5
  note sh "$here/memory.sh" "$out/helpers" "$redcell"
  pkill -f "^$redcell/Contents/MacOS/"
done
python3 "$here/medians.py" "$results"
