#!/usr/bin/env bash
# Films the levels as they are played, with the game's camera and interface, 1080p and
# 60 fps, for the promotional video: a bot plays them (scene_benchmark.gd --playthrough).
#
#   OUT=<dir> bash tools/trailer/film_play.sh             every level (JOBS at a time)
#   OUT=<dir> bash tools/trailer/film_play.sh "carmenca mision_presos"   only these
#
# Each level stops after the seconds the video needs and is then compressed (compact.sh).
# Then: make_promo.sh. Delete the files once the video is done.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${OUT:-$ROOT/build/trailer/promo}"
JOBS="${JOBS:-4}"
ONLY="${1:-}"
mkdir -p "$OUT/play"

# A temporary override.cfg (ignored by git), as in film_promo.sh: not at the same time.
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
window/size/viewport_width=1920
window/size/viewport_height=1080
[editor]
movie_writer/video_quality=0.9
movie_writer/mjpeg_quality=0.9
EOF

# play LEVEL SECONDS ARGS...
play() {
	local level=$1 frames=$(($2 * 60))
	shift 2
	[[ -n "$ONLY" && " $ONLY " != *" $level "* ]] && return 0
	while (($(jobs -rp | wc -l) >= JOBS)); do wait -n || true; done
	{
		godot --path "$ROOT" --resolution 1920x1080 --fixed-fps 60 --quit-after "$frames" \
			--write-movie "$OUT/play/$level.avi" -s res://tools/scene_benchmark.gd -- \
			--scene="res://scenes/levels/$level.tscn" --playthrough --scale3d=1 \
			--timeout=7200 --out="$OUT/play/$level.json" "$@" \
			> "$OUT/play/$level.log" 2>&1 && compact "$OUT/play/$level" && echo "$level ok" || echo "$level FAILED"
	} &
}

play carmenca 230 --chapter-flag=done_prologo
play mision_presos 130
play mision_provisiones 120
play mision_disputa 85
wait
