#!/bin/bash
# Control a Google TV over ADB: remote keys, screen text, screenshots, memory.
#
#   export TV=192.168.1.50:5555
#   tv.sh key HOME DPAD_DOWN DPAD_CENTER   send remote keys
#   tv.sh screen                           print the text on the screen (">" marks the focus)
#   tv.sh shot <name>                      save a screenshot to ./shots/<name>.png
#   tv.sh mem                              print free memory, swap, and the home app
#   tv.sh sh <command>                     run a shell command on the TV
set -u
: "${TV:?Set TV to the address of your TV, for example: export TV=192.168.1.50:5555}"
adb connect "$TV" >/dev/null 2>&1

t() { adb -s "$TV" shell "$@"; }

key() {
  local k
  for k in "$@"; do t input keyevent "KEYCODE_$k"; sleep 0.7; done
}

# uiautomator writes the screen as XML. Print each node that has text or the focus.
screen() {
  t uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  t cat /sdcard/ui.xml | python3 -c '
import re, sys
xml = sys.stdin.read()
for m in re.finditer(r"<node [^>]*>", xml):
    node = m.group(0)
    def attr(name):
        found = re.search(name + r"=\"([^\"]*)\"", node)
        return found.group(1) if found else ""
    text, desc, focused = attr("text"), attr("content-desc"), attr("focused") == "true"
    if text or desc or focused:
        label = text or ("[" + desc + "]")
        print(("> " if focused else "  ") + label + "  " + attr("bounds"))
'
  t rm -f /sdcard/ui.xml
}

shot() {
  mkdir -p shots
  adb -s "$TV" exec-out screencap -p > "shots/${1:?name}.png" && echo "shots/$1.png"
}

mem() {
  t cat /proc/meminfo | grep -E "MemTotal|MemAvailable|SwapTotal|SwapFree"
  t uptime
  local home
  home="$(t cmd package resolve-activity --brief -c android.intent.category.HOME -a android.intent.action.MAIN | tail -1 | tr -d '\r')"
  echo "home app: $home"
  t dumpsys meminfo "${home%%/*}" | grep "TOTAL PSS" | sed -E 's/ +/ /g'
}

cmd="${1:-}"; [ $# -gt 0 ] && shift
case "$cmd" in
  key) key "$@" ;;
  screen) screen ;;
  shot) shot "$@" ;;
  mem) mem ;;
  sh) t "$@" ;;
  *) sed -n 2,9p "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
