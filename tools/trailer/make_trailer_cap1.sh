#!/usr/bin/env bash
# Builds the recruitment trailer for the Chapter I test (F11) from real footage of each
# level, played by the bot, in two cuts: 16:9 (~70 s) and 9:16 (~30 s, for Reels/TikTok).
# Needs ffmpeg and bc.
#
# 1. Record each level (a game window opens per level, ~45 min in all):
#      O=build/trailer/cap1
#      rec() { name=$1; shift; godot --path . --resolution 1920x1080 --fixed-fps 30 \
#          --write-movie $O/$name.avi -s res://tools/scene_benchmark.gd -- \
#          --scene=res://scenes/levels/$name.tscn --playthrough --scale3d=1 \
#          --timeout=7200 --out=$O/$name.json "$@"; }
#      rec prologo; rec carmenca --chapter-flag=done_prologo; rec mision_provisiones
#      rec mision_presos; rec mision_disputa
#      rec mision_combate --support=1 --chapter-flag=disputa_quedarse; rec susurpuquio
# 2. bash tools/trailer/make_trailer_cap1.sh
#      -> build/trailer/cap1/trailer-capitulo-1.mp4 and trailer-capitulo-1-vertical.mp4
#
# The shot times fit the recordings of 2026-12-05; the bot plays the same way each run,
# but check them with a contact sheet if a level changes.
#
# Every line of text is already in the game or in docs/HISTORICAL_REFERENCES.md.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/build/trailer/cap1"
OUT="$SRC"
MUSIC="$ROOT/assets/audio/music/tozan/perustyle3.ogg"
SERIF="$(fc-match -f '%{file}' 'Liberation Serif:bold')"
SANS="$(fc-match -f '%{file}' 'DejaVu Sans')"
FPS=30
ENC=(-c:v libx264 -preset slow -crf 20 -pix_fmt yuv420p -r "$FPS"
	-c:a aac -b:a 160k -ar 48000 -ac 2)
CREDITS="Juego en desarrollo · Imágenes reales del juego · Música\: Tozan (CC0) · Pututu\: David Bolton (CC BY 2.5)"

# --- 16:9 ------------------------------------------------------------------------------
# Letterbox: keep 780 px of the frame from y=100, which hides the HUD bars and the
# dialogue box.
CROP_H="crop=1920:780:0:100,pad=1920:1080:0:150:black"
# --- 9:16 ------------------------------------------------------------------------------
# The 16:9 frame (HUD cropped) across the middle, over a blurred, zoomed copy of itself.
VERT="split[a][b];[a]crop=1440:810:240:135,scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=24:2,eq=brightness=-0.18[bg];[b]crop=1264:790:328:90,scale=1080:-2[fg];[bg][fg]overlay=0:(H-h)/2-80"

n=0
TMP=""

fade_v() { echo "fade=t=in:st=0:d=0.3,fade=t=out:st=$(echo "$1 - 0.3" | bc):d=0.3"; }
fade_a() { echo "afade=t=in:d=0.3,afade=t=out:st=$(echo "$1 - 0.3" | bc):d=0.3"; }
alpha_in() { echo "alpha='min(1,max(0,(t-$1)/0.5))*min(1,max(0,($2-0.3-t)/0.5))'"; }

# clip SOURCE START LENGTH GAME_VOLUME [TITLE] [SUBTITLE]   (uses $SHAPE: h or v)
clip() {
	local src=$1 start=$2 len=$3 vol=$4 title=${5:-} sub=${6:-} vf
	local size=96 subsize=52 ty="(h-th)/2-30" sy="(h/2)+60"
	if [[ $SHAPE == h ]]; then
		vf="$CROP_H"
	else
		vf="$VERT"
		size=110 subsize=58 ty="h*0.18" sy="h*0.18+150"
	fi
	vf+=",$(fade_v "$len")"
	if [[ -n "$title" ]]; then
		vf+=",drawtext=fontfile=$SERIF:text='$title':fontsize=$size:fontcolor=0xF6D48A"
		vf+=":x=(w-tw)/2:y=$ty:shadowcolor=black:shadowx=3:shadowy=3:$(alpha_in 0.6 "$len")"
	fi
	if [[ -n "$sub" ]]; then
		vf+=",drawtext=fontfile=$SERIF:text='$sub':fontsize=$subsize:fontcolor=0xF4EAD8"
		vf+=":x=(w-tw)/2:y=$sy:shadowcolor=black:shadowx=2:shadowy=2:$(alpha_in 1.2 "$len")"
	fi
	n=$((n + 1))
	ffmpeg -loglevel error -y -ss "$start" -t "$len" -i "$SRC/$src.avi" \
		-filter_complex "$vf" -af "volume=$vol,$(fade_a "$len")" \
		"${ENC[@]}" "$TMP/$(printf %02d $n).mp4"
}

# card LENGTH LINE1 [LINE2] [SMALL]   (black card; in 9:16 the lines wrap at |)
card() {
	local len=$1 l1=$2 l2=${3:-} small=${4:-} w=1920 h=1080 s1=72 s2=56 s3=26
	if [[ $SHAPE == v ]]; then
		w=1080 h=1920 s1=70 s2=56 s3=22
	fi
	local vf="" i=0 line
	IFS='|' read -ra parts1 <<< "$l1"
	for line in "${parts1[@]}"; do
		[[ -n "$vf" ]] && vf+=","
		vf+="drawtext=fontfile=$SERIF:text='$line':fontsize=$s1:fontcolor=0xF4EAD8"
		vf+=":x=(w-tw)/2:y=(h/2)-140+$((i * (s1 + 18))):$(alpha_in 0.3 "$len")"
		i=$((i + 1))
	done
	if [[ -n "$l2" ]]; then
		IFS='|' read -ra parts2 <<< "$l2"
		for line in "${parts2[@]}"; do
			vf+=",drawtext=fontfile=$SERIF:text='$line':fontsize=$s2:fontcolor=0xE8B04A"
			vf+=":x=(w-tw)/2:y=(h/2)-110+$((i * (s1 + 18))):$(alpha_in 0.8 "$len")"
			i=$((i + 1))
		done
	fi
	if [[ -n "$small" ]]; then
		IFS='|' read -ra parts3 <<< "$small"
		local k=0
		for line in "${parts3[@]}"; do
			vf+=",drawtext=fontfile=$SANS:text='$line':fontsize=$s3:fontcolor=0xA89A86"
			vf+=":x=(w-tw)/2:y=h-$((90 + (${#parts3[@]} - 1 - k) * (s3 + 12)))"
			k=$((k + 1))
		done
	fi
	n=$((n + 1))
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=${w}x${h}:r=$FPS:d=$len" \
		-f lavfi -i "anullsrc=r=48000:cl=stereo" -t "$len" -vf "$vf" \
		"${ENC[@]}" "$TMP/$(printf %02d $n).mp4"
}

# finish OUTPUT: joins the parts and lays the music under the game sound.
finish() {
	ls "$TMP"/[0-9]*.mp4 | sed "s/.*/file '&'/" > "$TMP/list.txt"
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$TMP/list.txt" -c copy "$TMP/joined.mp4"
	local total fade_at
	total=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$TMP/joined.mp4")
	fade_at=$(echo "$total - 3" | bc)
	ffmpeg -loglevel error -y -i "$TMP/joined.mp4" -i "$MUSIC" -filter_complex \
		"[1:a]aresample=48000,volume=0.8,afade=t=in:d=1,afade=t=out:st=$fade_at:d=3[m];[0:a][m]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-16:TP=-1.5[a]" \
		-map 0:v -map "[a]" -c:v copy -c:a aac -b:a 160k -ar 48000 "$OUT/$1"
	echo "$1: $(printf %.1f "$total") s"
}

start() {
	SHAPE=$1 n=0 TMP="$OUT/parts-$1"
	rm -rf "$TMP" && mkdir -p "$TMP"
}

# shellcheck source=/dev/null
source "$ROOT/tools/trailer/cap1_shots.sh"
