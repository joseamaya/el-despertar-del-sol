#!/usr/bin/env bash
# Builds the promotional video (December 2026) in two cuts, 16:9 and 9:16, at 60 fps, with
# its cover images. Needs ffmpeg.
#
# 1. Film the takes (some minutes each) and the levels as they are played (~20 min):
#      bash tools/trailer/film_promo.sh h && bash tools/trailer/film_promo.sh v
#      bash tools/trailer/film_play.sh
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
# Slowed down, it is the drum under the big words.
DRUM="$ROOT/assets/audio/sfx/kenney_impact/impactSoft_heavy_000.ogg"
PUTUTU="$ROOT/assets/audio/sfx/pututu/conch_shell.ogg"
SERIF="$(fc-match -f '%{file}' 'Liberation Serif:bold')"
SANS="$(fc-match -f '%{file}' 'DejaVu Sans')"
FPS=60
# Shots made at the same time.
JOBS="${JOBS:-3}"
GOLD=0xF6D48A
CREAM=0xF6EEDC
GREY=0xA89A86
VIDEO=(-c:v libx264 -preset medium -crf 17 -pix_fmt yuv420p -r "$FPS" -colorspace bt709
	-color_primaries bt709 -color_trc bt709 -color_range tv)
# The takes are full-range JPEG frames. removegrain drops the lone bright pixels that the
# sky leaves in the seams of the far hills.
CLEAN="removegrain=2:2:2,scale=in_range=full:out_range=tv:in_color_matrix=bt601:out_color_matrix=bt709,format=yuv420p"

n=0
AT=0 HIT=0 HITS=()
SHAPE="" DIR="" W=0 H=0 TEXTS=""

calc() { awk "BEGIN { printf \"%.3f\", $1 }"; }

# start h|v
start() {
	SHAPE=$1 n=0 DIR="$OUT/parts-$1" TEXTS="" AT=0 HIT=0 HITS=()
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
	TEXTS+=":alpha='min(1,max(0,(t-$5)/$FADE))"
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
# How long a text takes to fade in.
FADE=0.35

# shout TEXT [SMALLER LINE]: the big words that sell, in the lower third (upper in 9:16).
shout() {
	local size=104 small=46 y=$((H - 250))
	[[ -n "${2:-}" ]] && y=$((H - 285))
	[[ $SHAPE == v ]] && size=${SHOUT:-88} small=46 y=250
	SHADE=low
	[[ $SHAPE == v ]] && SHADE=high
	# It comes in at once and stays until the cut.
	FADE=0.12 KEEP=1
	[[ $SINCE == -* ]] || SINCE=0.05
	[[ $SINCE == -* ]] || HIT=1
	text "$SERIF" $size $GOLD $y "$SINCE" "$1"
	[[ -n "${2:-}" ]] && text "$SERIF" $small $CREAM $((y + size * 6 / 5)) "$SINCE" "$2"
	FADE=0.35 SINCE=0.25 KEEP=0
}

# The shade under the texts of the next clip or cover: none, low or high in the frame.
SHADE=none SINCE=0.25 KEEP=0

# One frame of that shade, laid over the whole clip.
make_shade() {
	local dir="(Y-H*0.62)/(H*0.38)" strength=150
	[[ $SHADE == high ]] && dir="(H*0.42-Y)/(H*0.26)" strength=115
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=${W}x$H:d=0.04:r=25,format=rgba" \
		-vf "geq=r=0:g=0:b=0:a='$strength*max(0,min(1,$dir))'" -frames:v 1 "$DIR/shade-$n.png"
}

# clip TAKE START LENGTH GAME_VOLUME [FADE_IN] [FADE_OUT]
# TAKE is a take of this shape, or FOLDER/TAKE: "play/carmenca" is a level as it is played.
# In 9:16 a frame from another folder goes across the middle, over a blurred copy of itself;
# CROP (ffmpeg's crop, in pixels of the 16:9 frame) picks the part that is shown.
clip() {
	local take=$1 from=$2 len=$3 vol=$4 fin=${5:-0} fout=${6:-0} vf="$CLEAN" graph
	[[ $SHADE == none ]] || make_shade
	[[ $take == */* ]] || take="$SHAPE/$take"
	[[ -n "$CROP" ]] && vf+=",crop=$CROP"
	if [[ $SHAPE == v && $take != v/* ]]; then
		vf+=",split[a][b];[a]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920"
		vf+=",boxblur=30:2,eq=brightness=-0.15[bg];[b]scale=1080:-2:flags=lanczos[fg]"
		vf+=";[bg][fg]overlay=0:(H-h)/2,format=yuv420p"
	elif [[ -n "$CROP" ]]; then
		vf+=",scale=$W:$H:flags=lanczos"
	fi
	[[ $fin != 0 ]] && TEXTS+=",fade=t=in:st=0:d=$fin"
	[[ $fout != 0 ]] && TEXTS+=",fade=t=out:st=$(calc "$len-$fout"):d=$fout"
	graph="[0:v]$vf[v0];"
	if [[ $SHADE != none ]]; then
		graph+="[1:v]loop=-1:1,fps=$FPS,trim=duration=$len,format=rgba[s];"
		graph+="[v0][s]overlay=shortest=1,format=yuv420p${TEXTS//LEN/$len}[v]"
	else
		graph+="[v0]null${TEXTS//LEN/$len}[v]"
	fi
	local shade=()
	[[ $SHADE != none ]] && shade=(-i "$DIR/shade-$n.png")
	n=$((n + 1))
	while (($(jobs -rp | wc -l) >= JOBS)); do wait -n; done
	ffmpeg -loglevel error -y -ss "$from" -t "$len" -i "$(footage "$take")" "${shade[@]}" \
		-filter_complex "$graph;[0:a]volume=$vol,afade=t=in:d=0.04,afade=t=out:st=$(calc "$len-0.06"):d=0.06,aresample=48000,aformat=channel_layouts=stereo[a]" \
		-map "[v]" -map "[a]" -t "$len" "${VIDEO[@]}" -c:a pcm_s16le "$DIR/$(printf %02d $n).mkv" &
	TEXTS="" SHADE=none CROP=""
	mark "$len"
}
CROP=""

# The levels that were played may be .mkv (an .avi over 4 GB has to be rewrapped).
footage() {
	if [[ -e "$OUT/$1.mkv" ]]; then echo "$OUT/$1.mkv"; else echo "$OUT/$1.avi"; fi
}

# card LENGTH: black, with the texts asked for before it.
card() {
	n=$((n + 1))
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=${W}x$H:r=$FPS:d=$1" \
		-f lavfi -i "anullsrc=r=48000:cl=stereo" -t "$1" \
		-vf "format=yuv420p${TEXTS//LEN/$1}" "${VIDEO[@]}" -c:a pcm_s16le \
		"$DIR/$(printf %02d $n).mkv"
	TEXTS=""
	mark "$1"
}

# mark LENGTH: moves on to the end of the part just made, noting a drum hit at its start.
mark() {
	[[ $HIT == 1 ]] && HITS+=("$AT")
	HIT=0 AT=$(calc "$AT+$1")
}

# finish NAME PUTUTU_AT QUIET_FROM QUIET_TO [MUSIC_FROM]: joins the parts and mixes the
# game, the music from its second MUSIC_FROM (almost silent during the vision, between the two QUIET times) and the pututu.
finish() {
	local total quiet drums="" names="" k=0 at
	while (($(jobs -p | wc -l))); do wait -n; done
	printf "file '%s'\n" "$DIR"/[0-9]*.mkv > "$DIR/list.txt"
	ffmpeg -loglevel error -y -f concat -safe 0 -i "$DIR/list.txt" -c copy "$DIR/joined.mkv"
	total=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$DIR/joined.mkv")
	quiet="1-0.9*min(1,max(0,(t-$3)/0.8))*min(1,max(0,($4-t)/0.5))"
	drums="[3:a]asetrate=22050,aresample=48000,aformat=channel_layouts=stereo,lowpass=f=900"
	drums+=",volume=1.6,asplit=${#HITS[@]}"
	for k in "${!HITS[@]}"; do drums+="[x$k]"; done
	for k in "${!HITS[@]}"; do
		at=$(calc "${HITS[$k]}*1000" | cut -d. -f1)
		drums+=";[x$k]adelay=${at:-0}:all=1[d$k]" names+="[d$k]"
	done
	ffmpeg -loglevel error -y -i "$DIR/joined.mkv" -ss "${5:-0}" -i "$MUSIC" -i "$PUTUTU" -i "$DRUM" -filter_complex \
		"[1:a]aresample=48000,volume='2.6*($quiet)':eval=frame,afade=t=in:d=0.6,afade=t=out:st=$(calc "$total-2.5"):d=2.5[m];[2:a]aresample=48000,aformat=channel_layouts=stereo,volume=0.55,atrim=0:3.5,afade=t=out:st=2.3:d=1.2,adelay=$(calc "$2*1000" | cut -d. -f1):all=1[p];$drums;[0:a][m][p]${names}amix=inputs=$((3 + ${#HITS[@]})):duration=first:normalize=0,acompressor=threshold=-20dB:ratio=3:attack=8:release=150:makeup=2,loudnorm=I=-14:TP=-1.5:LRA=7[a]" \
		-map 0:v -map "[a]" -c:v copy -c:a aac -b:a 256k -ar 48000 -movflags +faststart "$OUT/$1.mp4"
	echo "$1.mp4: $total s"
}

# cover NAME TAKE SECOND: a still of a take with the title, for the video's page.
cover() {
	TEXTS=$(sed "s/:alpha='[^']*'//g" <<< "$TEXTS")
	local shade=() graph="[0:v]removegrain=2:2:2,format=rgb24"
	if [[ $SHADE != none ]]; then
		make_shade
		shade=(-i "$DIR/shade-$n.png") graph+="[v];[v][1:v]overlay=format=rgb"
	fi
	ffmpeg -loglevel error -y -ss "$3" -i "$OUT/$SHAPE/$2.avi" "${shade[@]}" -frames:v 1 \
		-filter_complex "$graph$TEXTS" "$OUT/$1.png"
	SHADE=none
	TEXTS=""
	echo "$1.png"
}

# shellcheck source=/dev/null
source "$ROOT/tools/trailer/promo_shots.sh" "${1:-}"
