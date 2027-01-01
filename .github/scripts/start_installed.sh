#!/usr/bin/env bash
# Checks that the installed Vellum works on a headless Sway: `vellum set` starts
# the Daemon, and the wallpaper's own colour is what the screen shows.
#
#   start_installed.sh VERSION
set -euo pipefail

[ "$(vellum --version)" = "vellum $1" ]
# shellcheck source=desktop.sh
source "$(dirname "${BASH_SOURCE[0]}")/desktop.sh"

magick -size 320x180 xc:'#3366CC' "$dir/wallpaper.png"
vellum set "$dir/wallpaper.png" --transition none
shown() {
  grim "$dir/shot.png"
  [ "$(magick "$dir/shot.png" -depth 8 -format '%[hex:p{640,360}]' info: | head -c 6)" = 3366CC ]
}
eventually shown
vellum status
pgrep -x vellumd > /dev/null
echo "vellum $1 shows the wallpaper"
vellum kill
