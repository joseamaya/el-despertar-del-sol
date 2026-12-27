#!/usr/bin/env bash
# Films the whole chapter in one go, from the title menu to the credits, 1080p and FPS (30) frames a second,
# with sound (tools/chapter_playthrough.gd plays it). The player's saved game and settings
# are not touched: the game runs with a data folder of its own.
#
#   OUT=<dir> bash tools/trailer/film_chapter.sh                the whole chapter
#   OUT=<dir> bash tools/trailer/film_chapter.sh --until=120    a trial
#
# Leaves chapter.avi (some 12 GB for the whole chapter at 30 fps) and chapter.log, with the time
# each part starts.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${OUT:-$ROOT/build/trailer/chapter}"
mkdir -p "$OUT"

# A temporary override.cfg (ignored by git), as in film_play.sh: not at the same time.
CFG="$ROOT/override.cfg"
if [[ -e "$CFG" ]]; then
	echo "There is already an override.cfg: move it away first." >&2
	exit 1
fi
DATA="$(mktemp -d)"
trap 'rm -rf "$CFG" "$DATA"' EXIT
cat > "$CFG" <<EOF
[display]
window/size/viewport_width=1920
window/size/viewport_height=1080
[editor]
movie_writer/video_quality=0.85
movie_writer/mjpeg_quality=0.85
EOF
USER_DIR="$DATA/godot/app_userdata/$(sed -n 's/^config\/name="\(.*\)"/\1/p' "$ROOT/project.godot" | tr ':' '-')"
mkdir -p "$USER_DIR"
printf '[settings]\n\nvolume=0.8\nlook_sensitivity=1.0\nscale_3d=1.0\n' > "$USER_DIR/settings.cfg"

XDG_DATA_HOME="$DATA" godot --path "$ROOT" --language es --resolution 1920x1080 --fixed-fps "${FPS:-30}" \
	--disable-vsync --write-movie "$OUT/chapter.avi" \
	-s res://tools/chapter_playthrough.gd -- "$@" > "$OUT/chapter.log" 2>&1
grep "^CHAPTER" "$OUT/chapter.log"
