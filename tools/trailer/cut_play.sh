#!/usr/bin/env bash
# Keeps, without loss, the seconds of the played levels (film_play.sh) that the promotional
# video uses, as play/NAME.avi: whole levels take tens of gigabytes. Once the pieces are
# checked, the whole levels can be deleted. The seconds are the ones filmed on 2026-12-24;
# ofrenda is from a second take of carmenca, with the mist of MistVeil and nobody in the way.
#
#   tools/trailer/cut_play.sh          (OUT as in film_play.sh)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
PLAY="${OUT:-$ROOT/build/trailer/promo}/play"

# piece LEVEL NAME FROM LENGTH: reads from the start, since seeking fails past 4 GB.
piece() {
	ffmpeg -loglevel error -y -i "$PLAY/$1.avi" -ss "$3" -t "$4" -c copy "$PLAY/$2.avi"
	echo "$2 ok"
}

piece carmenca entrena 42 8
piece carmenca ofrenda 94.5 9
piece carmenca llamas 168 7
piece mision_provisiones valle 65 12
piece mision_provisiones carga 86 6
piece mision_presos desata 98 9
piece mision_disputa decide 53.5 5
