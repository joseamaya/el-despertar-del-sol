# compact FILE: turns FILE.avi, the engine's MJPEG (up to 70 MB a second), into FILE.mkv, x264
# with no visible loss, and deletes the .avi. Read by film_promo.sh and film_play.sh.
# shellcheck shell=bash
compact() {
	ffmpeg -nostdin -loglevel error -y -i "$1.avi" -c:v libx264 -preset veryfast -crf 11 -g 30 \
		-color_range pc -c:a pcm_s16le "$1.part.mkv" && mv "$1.part.mkv" "$1.mkv" && rm "$1.avi"
}
