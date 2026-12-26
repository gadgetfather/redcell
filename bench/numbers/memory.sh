#!/bin/sh
# Prints the memory of a running app, alone and with its helper processes: memory.sh HELPERS_PROGRAM APP
set -eu
pid=$(pgrep -f "^$2/Contents/MacOS/" | head -1)
of() { footprint -p "$1" 2>/dev/null | awk '/phys_footprint:/ { print $2 * ($3 == "KB" ? 1 / 1024 : $3 == "GB" ? 1024 : 1); exit }'; }
app=$(of "$pid")
total=$app
for h in $("$1" "$pid"); do total=$(echo "$total $(of "$h")" | awk '{ print $1 + $2 }'); done
echo "$(basename "$2") memory app_mb=$app with_helpers_mb=$total"
