#!/bin/sh
# Fails when Redcell does the same work with clearly more effort than its last release did.
#
#   sh bench/guard.sh           compare with the last release
#   sh bench/guard.sh COMMIT    compare with another version
#
# A clock is too unsteady for this: other programs on the machine change the result by half. So this
# counts the instructions the processor runs, which come out the same every time. It needs Linux and
# valgrind. `bench/numbers/run.sh` is the one that times the real app on a Mac.
#
# If something has to get slower for a good reason, say how much and why in `bench/allowed.txt`.
set -eu
cd "$(dirname "$0")/.."
base=${1:-$(git describe --tags --abbrev=0 --match 'v*')}
limit=10
tmp=$(mktemp -d)
trap 'git worktree remove --force "$tmp/base" 2>/dev/null || true; rm -r "$tmp"' EXIT

git worktree add -q --detach "$tmp/base" "$base"
# Both versions do the work as it is described today.
cp bench/*.blood "$tmp/base/bench/"
blood build bench.main --release -o "$tmp/new" >/dev/null
(cd "$tmp/base" && blood build bench.main --release -o "$tmp/old" >/dev/null)

# count old|new WORK: millions of instructions, counted once
count() {
    kept="$tmp/$1.$(echo "$2" | tr ' ' '-')"
    if [ -e "$kept" ]; then cat "$kept"; return; fi
    valgrind --tool=cachegrind --cache-sim=no --cachegrind-out-file=/dev/null --log-file="$tmp/log" "$tmp/$1" "$2" || { echo "\"$2\" failed" >&2; return 1; }
    awk '/I *refs/ { gsub(",", "", $NF); printf "%.1f", $NF / 1e6 }' "$tmp/log" | tee "$kept"
}

echo "Millions of instructions, compared with $base:"
printf '%-12s %10s %10s %8s\n' work then now change
slower=0
# Each piece of work is counted without what comes before it.
while IFS=: read -r work before; do
    old=$(count old "$work") && old_first=$(count old "$before") && new=$(count new "$work") && new_first=$(count new "$before") || exit 1
    room=$(awk -F: -v w="$work" -v usual=$limit '$1 == w { usual = $2 } END { print usual + 0 }' bench/allowed.txt)
    if awk -v a="$old" -v a0="$old_first" -v b="$new" -v b0="$new_first" -v w="$work" -v room="$room" 'BEGIN {
        a -= a0; b -= b0
        change = (b - a) * 100 / a
        bad = change > room
        printf "%-12s %10.1f %10.1f %+7.1f%%%s\n", w, a, b, change, bad ? "  SLOWER" : ""
        exit !bad
    }'; then slower=1; fi
done <<'WORK'
open csv:text
formulas:open csv
calculate:formulas
edit:formulas
undo:edit
sort:formulas
find:formulas
show:formulas
save json:formulas
open json:save json
save xlsx:formulas
open xlsx:save xlsx
WORK
if [ $slower = 1 ]; then echo "Something takes over $limit% more work than in $base." >&2; exit 1; fi
