#!/bin/bash
# Reversible speed settings for a Google TV.
#
#   export TV=192.168.1.50:5555
#   tune.sh animations        set the three animation scales to 0.5
#   tune.sh animations 1.0    set them back to the default
#   tune.sh disable           disable each app in apps-to-disable.txt
#   tune.sh enable            enable each app in apps-to-disable.txt again
#   tune.sh list              show which apps are disabled now
set -u
: "${TV:?Set TV to the address of your TV, for example: export TV=192.168.1.50:5555}"
HERE="$(cd "$(dirname "$0")" && pwd)"
LIST="${APPS_FILE:-$HERE/apps-to-disable.txt}"
adb connect "$TV" >/dev/null 2>&1
t() { adb -s "$TV" shell "$@"; }

# The package names in the list, without comments and empty lines.
packages() { sed -E 's/#.*//; s/[[:space:]]+//g' "$LIST" | grep -v '^$'; }

case "${1:-}" in
  animations)
    scale="${2:-0.5}"
    for name in window_animation_scale transition_animation_scale animator_duration_scale; do
      t settings put global "$name" "$scale"
      echo "$name = $(t settings get global "$name" | tr -d '\r')"
    done ;;
  disable)
    for p in $(packages); do echo "$p: $(t pm disable-user --user 0 "$p" 2>&1 | tr -d '\r' | tail -1)"; done ;;
  enable)
    for p in $(packages); do echo "$p: $(t pm enable "$p" 2>&1 | tr -d '\r' | tail -1)"; done ;;
  list)
    t pm list packages -d | tr -d '\r' | sed 's/^package://' | sort ;;
  *) sed -n 2,10p "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
