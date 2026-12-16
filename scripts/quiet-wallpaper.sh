#!/bin/bash
# Make a blurred, darker 1080p copy of a picture and send it to Plume on the TV.
# A soft background keeps the app tiles easy to read.
#
#   export TV=192.168.1.50:5555
#   quiet-wallpaper.sh <picture> <Name> [blur] [darken]
#
#   blur    strength of the blur, default 38
#   darken  0.00 to 0.30, default 0.14
#
# Then select the picture on the TV: Plume settings, Wallpaper, My Photos, My uploads.
set -eu
SRC="${1:?picture file}"; NAME="${2:?name without spaces}"
BLUR="${3:-38}"; DARK="${4:-0.14}"
OUT="${TMPDIR:-/tmp}/$NAME.jpg"

ffmpeg -loglevel error -y -i "$SRC" \
  -vf "scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080,gblur=sigma=$BLUR,eq=brightness=-$DARK:saturation=0.85" \
  -frames:v 1 -q:v 2 "$OUT"
echo "made $OUT"

if [ -n "${TV:-}" ]; then
  adb connect "$TV" >/dev/null 2>&1
  DIR=/sdcard/Android/data/dev.plume/files/wallpapers
  adb -s "$TV" shell mkdir -p "$DIR"
  adb -s "$TV" push "$OUT" "$DIR/" | tail -1
else
  echo "TV is not set, so the picture stays on this computer."
fi
