#!/usr/bin/env bash
# Builds the short trailer of the target-art sample (F12 task 9): about 30 s, 16:9, only
# the opening of Carmenca, with the interface on screen. Needs ffmpeg and bc.
#
# 1. Record Carmenca, played by the bot (a game window opens, ~7 min):
#      O=build/trailer/muestra; mkdir -p $O
#      godot --path . --resolution 1920x1080 --fixed-fps 30 --write-movie $O/carmenca.avi \
#          -s res://tools/scene_benchmark.gd -- --scene=res://scenes/levels/carmenca.tscn \
#          --playthrough --scale3d=1 --timeout=7200 --chapter-flag=done_prologo \
#          --out=$O/carmenca.json
# 2. bash tools/trailer/make_trailer_muestra.sh  ->  $O/trailer-muestra.mp4
#
# The shot times fit the recording of 2026-12-21; check them with a contact sheet if the
# level changes. Every line of text is already in the game.
set -euo pipefail
export LC_ALL=C

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="$ROOT/build/trailer/muestra"
TMP="$SRC/parts"
MUSIC="$ROOT/assets/audio/music/tozan/perustyle3.ogg"
SERIF="$(fc-match -f '%{file}' 'Liberation Serif:bold')"
SANS="$(fc-match -f '%{file}' 'DejaVu Sans')"
FPS=30
ENC=(-c:v libx264 -preset slow -crf 20 -pix_fmt yuv420p -r "$FPS"
	-c:a aac -b:a 160k -ar 48000 -ac 2)
CREDITS="Juego en desarrollo · Imágenes reales del juego · Música\: Tozan (CC0)"
n=0

fade_v() { echo "fade=t=in:st=0:d=0.3,fade=t=out:st=$(echo "$1 - 0.3" | bc):d=0.3"; }
fade_a() { echo "afade=t=in:d=0.3,afade=t=out:st=$(echo "$1 - 0.3" | bc):d=0.3"; }

# clip START LENGTH GAME_VOLUME: the whole frame, HUD and dialogue included.
clip() {
	n=$((n + 1))
	ffmpeg -loglevel error -y -ss "$1" -t "$2" -i "$SRC/carmenca.avi" \
		-vf "$(fade_v "$2")" -af "volume=$3,$(fade_a "$2")" \
		"${ENC[@]}" "$TMP/$(printf %02d $n).mp4"
}

# card LENGTH TITLE SUBTITLE: the closing black card, with the credits at the foot.
card() {
	local vf
	vf="drawtext=fontfile=$SERIF:text='$2':fontsize=96:fontcolor=0xF6D48A:x=(w-tw)/2:y=h/2-120"
	vf+=",drawtext=fontfile=$SERIF:text='$3':fontsize=52:fontcolor=0xF4EAD8:x=(w-tw)/2:y=h/2+20"
	vf+=",drawtext=fontfile=$SANS:text='$CREDITS':fontsize=26:fontcolor=0xA89A86"
	vf+=":x=(w-tw)/2:y=h-90,$(fade_v "$1")"
	n=$((n + 1))
	ffmpeg -loglevel error -y -f lavfi -i "color=c=black:s=1920x1080:r=$FPS:d=$1" \
		-f lavfi -i "anullsrc=r=48000:cl=stereo" -t "$1" -vf "$vf" \
		"${ENC[@]}" "$TMP/$(printf %02d $n).mp4"
}

rm -rf "$TMP" && mkdir -p "$TMP"

clip 1.5 5 0.6   # The lookout at dawn: "Al día siguiente, en Carmenca".
clip 9 4 0.6     # Vicaquirao speaks: the dialogue box.
clip 37 5 0.9    # Training with Vicaquirao.
clip 61 4 0.8    # Down the terraces.
clip 78 7 1.0    # The first Chancas, on the stairs.
clip 102 4 1.0   # A Chanca with a club, the valley behind.
card 3.5 "PACHACÚTEC" "El Despertar del Sol"

ls "$TMP"/[0-9]*.mp4 | sed "s/.*/file '&'/" > "$TMP/list.txt"
ffmpeg -loglevel error -y -f concat -safe 0 -i "$TMP/list.txt" -c copy "$TMP/joined.mp4"
total=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$TMP/joined.mp4")
ffmpeg -loglevel error -y -i "$TMP/joined.mp4" -i "$MUSIC" -filter_complex \
	"[1:a]aresample=48000,volume=0.8,afade=t=in:d=1,afade=t=out:st=$(echo "$total - 3" | bc):d=3[m];[0:a][m]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-16:TP=-1.5[a]" \
	-map 0:v -map "[a]" -c:v copy -c:a aac -b:a 160k -ar 48000 "$SRC/trailer-muestra.mp4"
echo "trailer-muestra.mp4: $(printf %.1f "$total") s"
