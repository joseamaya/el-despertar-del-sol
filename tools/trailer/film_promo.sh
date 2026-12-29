#!/usr/bin/env bash
# Films every take of the promotional video with film_shot.gd, 60 fps and no interface.
# A game window opens per take; JOBS of them run at the same time.
#
#   OUT=<dir> bash tools/trailer/film_promo.sh h          all the 16:9 takes
#   OUT=<dir> bash tools/trailer/film_promo.sh v "paso cusi"   only these 9:16 takes
#
# Then: make_promo.sh. The fights are played by a bot and may change if the levels or the
# combat do: check the cut times of promo_shots.sh with a contact sheet.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${OUT:-$ROOT/build/trailer/promo}"
JOBS="${JOBS:-4}"
SHAPE="${1:?h or v}"
ONLY="${2:-}"
SUPPORT="--support=2 --chapter-flag=disputa_quedarse"
SIZE=1920x1080
[[ $SHAPE == v ]] && SIZE=1080x1920
mkdir -p "$OUT/$SHAPE"

# The movie writer films at the project's window size: a temporary override.cfg (ignored
# by git) sets it, and the quality of the frames. Do not film both shapes at once.
CFG="$ROOT/override.cfg"
if [[ -e "$CFG" ]]; then
	echo "There is already an override.cfg: move it away first." >&2
	exit 1
fi
# shellcheck source=/dev/null
source "$ROOT/tools/trailer/compact.sh"
trap 'rm -f "$CFG"' EXIT
cat > "$CFG" <<EOF
[display]
window/size/viewport_width=${SIZE%x*}
window/size/viewport_height=${SIZE#*x}
[editor]
movie_writer/video_quality=0.96
movie_writer/mjpeg_quality=0.96
EOF

# take NAME LEVEL ARGS...
take() {
	local name=$1 level=$2
	shift 2
	[[ -n "$ONLY" && " $ONLY " != *" $name "* ]] && return 0
	while (($(jobs -rp | wc -l) >= JOBS)); do wait -n; done
	{
		godot --path "$ROOT" --resolution "$SIZE" --fixed-fps 60 \
			--write-movie "$OUT/$SHAPE/$name.avi" -s res://tools/trailer/film_shot.gd -- \
			--scene="res://scenes/levels/$level.tscn" --size="$SIZE" "$@" \
			> "$OUT/$SHAPE/$name.log" 2>&1 && compact "$OUT/$SHAPE/$name" && echo "$name ok" || echo "$name FAILED"
	} &
}

# shellcheck source=/dev/null disable=SC2086
source "$ROOT/tools/trailer/promo_takes_$SHAPE.sh"
wait
