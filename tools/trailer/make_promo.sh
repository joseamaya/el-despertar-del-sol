#!/usr/bin/env bash
# Builds the promotional video (December 2026) in two cuts, 16:9 (~51 s) and 9:16 (~30 s),
# at 60 fps, with its cover images. Needs ffmpeg and bc.
#
# 1. Film the takes (film_promo.sh; a few minutes each shape):
#      bash tools/trailer/film_promo.sh h && bash tools/trailer/film_promo.sh v
# 2. bash tools/trailer/make_promo.sh [h|v]   (both by default)
#      -> build/trailer/promo/promo-horizontal.mp4, promo-vertical.mp4 and portada-*.png
#
# The shots, their times and the texts are in promo_shots.sh. OUT changes the folder, as in
# film_promo.sh.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
OUT="${OUT:-$ROOT/build/trailer/promo}"
MUSIC="$ROOT/assets/audio/music/tozan/perustyle3.ogg"
PUTUTU="$ROOT/assets/audio/sfx/pututu/conch_shell.ogg"
SERIF="$(fc-match -f '%{file}' 'Liberation Serif:bold')"
SANS="$(fc-match -f '%{file}' 'DejaVu Sans')"
FPS=60
GOLD=0xF6D48A
CREAM=0xF6EEDC
GREY=0xA89A86
VIDEO=(-c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p -r "$FPS" -colorspace bt709
	-color_primaries bt709 -color_trc bt709 -color_range tv)
# The takes are full-range JPEG frames. removegrain drops the lone bright pixels that the
# sky leaves in the seams of the far hills.
CLEAN="removegrain=2:2:2,scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p"

n=0
SHAPE="" DIR="" W=0 H=0 TEXTS=""

calc() { echo "scale=3; $1" | bc; }

# start h|v
start() {
	SHAPE=$1 n=0 DIR="$OUT/parts-$1" TEXTS=""
	if [[ $SHAPE == h ]]; then W=1920 H=1080; else W=1080 H=1920; fi
	rm -rf "$DIR" && mkdir -p "$DIR"
}

# text FONT SIZE COLOUR Y IN TEXT: a line for the next clip or card, centred, that fades in
# at second IN and out with the shot.
text() {
	local file
	file="$DIR/text-$n-$(tr -cd ',' <<< "$TEXTS" | wc -c).txt"
	printf '%s' "$6" > "$file"
	TEXTS+=",drawtext=fontfile=$1:textfile=$file:fontsize=$2:fontcolor=$3:x=(w-tw)/2:y=$4"
	TEXTS+=":shadowcolor=black@0.7:shadowx=2:shadowy=3"
	TEXTS+=":alpha='min(1,max(0,(t-$5)/0.35))"
	[[ $KEEP == 1 ]] || TEXTS+="*min(1,max(0,(LEN-0.1-t)/0.25))"
	TEXTS+="'"
}

# say TEXT [SECOND LINE]: the caption, in the lower third (the upper one in 9:16, where the
# apps cover the bottom), over a soft shade.
# SINCE is when it fades in: below zero, it is there from the first frame. With KEEP=1 it
# does not fade out: it goes on in the next shot.
say() {
	local size=64 y=$((H - 220))
	[[ -n "${2:-}" ]] && y=$((H - 260))
	[[ $SHAPE == v ]] && size=58 y=300
	SHADE=low
	[[ $SHAPE == v ]] && SHADE=high
	text "$SERIF" $size $CREAM $y "$SINCE" "$1"
	[[ -n "${2:-}" ]] && text "$SERIF" $size $CREAM $((y + size * 5 / 4)) "$SINCE" "$2"
	SINCE=0.25 KEEP=0
}
# The shade under the texts of the next clip or cover: none, low or high in the frame.
SHADE=none SINCE=0.25 KEEP=0

# One frame of that shade, laid over the whole clip.
make_shade() {
	local dir="(Y-H*0.62)/(H*0.38)" strength=150
	[[ $SHADE == high ]] && dir="(H*0.42-Y)/(H*0.26)" strength=115
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=${W}x$H:d=0.04:r=25,format=rgba" \
		-vf "geq=r=0:g=0:b=0:a='$strength*max(0,min(1,$dir))'" -frames:v 1 "$DIR/shade.png"
}

# clip TAKE START LENGTH GAME_VOLUME [FADE_IN] [FADE_OUT]
clip() {
	local take=$1 from=$2 len=$3 vol=$4 fin=${5:-0} fout=${6:-0} vf="$CLEAN" graph
	[[ $SHADE == none ]] || make_shade
	[[ $fin != 0 ]] && TEXTS+=",fade=t=in:st=0:d=$fin"
	[[ $fout != 0 ]] && TEXTS+=",fade=t=out:st=$(calc "$len-$fout"):d=$fout"
	graph="[0:v]$vf[v0];"
	if [[ $SHADE != none ]]; then
		graph+="[1:v]loop=-1:1,fps=$FPS,trim=duration=$len,format=rgba[s];"
		graph+="[v0][s]overlay=shortest=1,format=yuv420p${TEXTS//LEN/$len}[v]"
	else
		graph+="[v0]null${TEXTS//LEN/$len}[v]"
	fi
	n=$((n + 1))
	local shade=()
	[[ $SHADE != none ]] && shade=(-i "$DIR/shade.png")
	ffmpeg -loglevel error -y -ss "$from" -t "$len" -i "$OUT/$SHAPE/$take.avi" "${shade[@]}" \
		-filter_complex "$graph;[0:a]volume=$vol,afade=t=in:d=0.04,afade=t=out:st=$(calc "$len-0.06"):d=0.06,aresample=48000,aformat=channel_layouts=stereo[a]" \
		-map "[v]" -map "[a]" -t "$len" "${VIDEO[@]}" -c:a pcm_s16le "$DIR/$(printf %02d $n).mkv"
	TEXTS="" SHADE=none
}

# card LENGTH: black, with the texts asked for before it.
card() {
	n=$((n + 1))
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=${W}x$H:r=$FPS:d=$1" \
		-f lavfi -i "anullsrc=r=48000:cl=stereo" -t "$1" \
		-vf "format=yuv420p${TEXTS//LEN/$1}" "${VIDEO[@]}" -c:a pcm_s16le \
		"$DIR/$(printf %02d $n).mkv"
	TEXTS=""
}

# finish NAME PUTUTU_AT QUIET_FROM QUIET_TO: joins the parts and mixes the game, the music
# (almost silent during the vision, between the two QUIET times) and the pututu.
finish() {
	local total quiet
	printf "file '%s'\n" "$DIR"/[0-9]*.mkv > "$DIR/list.txt"
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$DIR/list.txt" -c copy "$DIR/joined.mkv"
	total=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$DIR/joined.mkv")
	quiet="1-0.9*min(1,max(0,(t-$3)/0.8))*min(1,max(0,($4-t)/0.5))"
	ffmpeg -loglevel error -y -i "$DIR/joined.mkv" -i "$MUSIC" -i "$PUTUTU" -filter_complex \
		"[1:a]aresample=48000,volume='2.6*($quiet)':eval=frame,afade=t=in:d=0.6,afade=t=out:st=$(calc "$total-2.5"):d=2.5[m];[2:a]aresample=48000,aformat=channel_layouts=stereo,volume=0.55,atrim=0:3.5,afade=t=out:st=2.3:d=1.2,adelay=$(calc "$2*1000" | cut -d. -f1):all=1[p];[0:a][m][p]amix=inputs=3:duration=first:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=9[a]" \
		-map 0:v -map "[a]" -c:v copy -c:a aac -b:a 256k -ar 48000 -movflags +faststart "$OUT/$1.mp4"
	echo "$1.mp4: $total s"
}

# cover NAME TAKE SECOND: a still of a take with the title, for the video's page.
cover() {
	TEXTS=$(sed "s/:alpha='[^']*'//g" <<< "$TEXTS")
	local shade=() graph="[0:v]removegrain=2:2:2,format=rgb24"
	if [[ $SHADE != none ]]; then
		make_shade
		shade=(-i "$DIR/shade.png") graph+="[v];[v][1:v]overlay=format=rgb"
	fi
	ffmpeg -loglevel error -y -ss "$3" -i "$OUT/$SHAPE/$2.avi" "${shade[@]}" -frames:v 1 \
		-filter_complex "$graph$TEXTS" "$OUT/$1.png"
	SHADE=none
	TEXTS=""
	echo "$1.png"
}

# shellcheck source=/dev/null
source "$ROOT/tools/trailer/promo_shots.sh" "${1:-}"
