# The shots, texts and sound of the promotional video, read by make_promo.sh. The times fit
# the takes filmed on 2026-12-23.
#
# Text sources: CTX_SHOT_1, CTX_SHOT_2, CTX_PROLOGUE_2 and 3 (shortened),
# NOTICE_ALLIES_CURACAS, TITLE_NAME and TITLE_SUBTITLE (localization/ui.csv) and «Curacas
# vecinos» (docs/HISTORICAL_REFERENCES.md, Según los cronistas, Betanzos VII). Nothing is
# written over the figure of Susurpuquio (docs/DECISIONS/0017).
# shellcheck shell=bash disable=SC2154

CREDITS=("Juego en desarrollo · Imágenes reales del juego, con cámara de vídeo"
	"Música: Tozan (CC0) · Pututu: David Bolton (CC BY 2.5)")
LINK="github.com/joseamaya/el-despertar-del-sol/releases"

# --- 16:9, ~51 s ---------------------------------------------------------------------------
if [[ -z "${1:-}" || "${1:-}" == h ]]; then
start h
say "Cusco, hacia 1438"
clip plaza 3.4 4 0.5 0.6
say "El Inca Viracocha deja la ciudad."
clip huida 7.4 4 0.8
say "Cusi Yupanqui se queda."
clip cusi 8 3.3 0.6
say "Los chancas de Uscovilca" "han llegado para tomar la ciudad."
clip valle 2.6 3.7 0.5 0 0.25
clip paso 1.35 2.5 1.0
clip terrazas 2.6 2.4 1.0
clip pueblo 4.3 2 1.0
clip pueblo 8.6 1.1 1.0
# No text over Apo Mayta: not one of the curacas.
clip apo 1.6 1.4 0.4
KEEP=1 && say "Los curacas vecinos esperan a ver quién gana."
clip curaca_valle 2 1.1 0.4
KEEP=1 SINCE=-1 && say "Los curacas vecinos esperan a ver quién gana."
clip curaca_quilescachis 2 1.1 0.4
SINCE=-1 && say "Los curacas vecinos esperan a ver quién gana."
clip curaca_camino 2 1.4 0.4
clip presos 1.6 1.9 0.7
clip disputa 1.1 2 0.7
KEEP=1 && say "¡Los hombres de los curacas pelean a tu lado!"
clip aliados 5.5 2.5 1.0
SINCE=-1 && say "¡Los hombres de los curacas pelean a tu lado!"
clip aliados 9.6 2 1.0 0 0.3
clip vision 2 5.2 1.0 0.5 0.4
text "$SERIF" 150 $GOLD 210 0.3 "PACHACÚTEC"
text "$SERIF" 62 $CREAM 390 0.9 "El Despertar del Sol"
SHADE=high
clip titulo 2.6 4.3 0.5 0.3 0.3
text "$SERIF" 68 $CREAM 330 0.2 "Capítulo I · Demo gratuita"
text "$SERIF" 50 $CREAM 430 0.4 "Windows y Linux"
text "$SERIF" 56 $GOLD 560 0.7 "Juega y cuéntanos qué te parece"
text "$SANS" 38 $CREAM 660 0.9 "$LINK"
text "$SANS" 28 $GREY 940 0.9 "${CREDITS[0]}"
text "$SANS" 28 $GREY 985 0.9 "${CREDITS[1]}"
card 5.2
finish promo-horizontal 14.2 35.9 41.3
text "$SERIF" 170 $GOLD 190 0 "PACHACÚTEC"
text "$SERIF" 68 $CREAM 390 0 "El Despertar del Sol"
cover portada-horizontal titulo 6
fi

# --- 9:16, ~30 s ---------------------------------------------------------------------------
if [[ -z "${1:-}" || "${1:-}" == v ]]; then
start v
say "Cusco, hacia 1438"
clip plaza 3.4 3.2 0.5 0.4
say "El Inca Viracocha deja la ciudad." "Cusi Yupanqui se queda."
clip cusi 8 3.4 0.6
clip paso 1.9 2 1.0
clip terrazas 6.4 1.8 1.0
clip pueblo 4 2 1.0
say "¡Los hombres de los curacas" "pelean a tu lado!"
clip aliados 8.1 3.5 1.0 0 0.3
clip vision 2.2 5 1.0 0.5 0.4
text "$SERIF" 130 $GOLD 330 0.3 "PACHACÚTEC"
text "$SERIF" 62 $CREAM 490 0.8 "El Despertar del Sol"
SHADE=high
clip titulo 2.6 4 0.5 0.3 0.3
text "$SERIF" 72 $CREAM 560 0.2 "Capítulo I"
text "$SERIF" 72 $CREAM 655 0.2 "Demo gratuita"
text "$SERIF" 50 $CREAM 770 0.4 "Windows y Linux"
text "$SERIF" 56 $GOLD 930 0.7 "Juega y cuéntanos"
text "$SERIF" 56 $GOLD 1000 0.7 "qué te parece"
text "$SANS" 40 $CREAM 1130 0.9 "github.com/joseamaya/"
text "$SANS" 40 $CREAM 1185 0.9 "el-despertar-del-sol/releases"
y=1370
for line in "Juego en desarrollo" "Imágenes reales del juego, con cámara de vídeo" \
	"Música: Tozan (CC0)" "Pututu: David Bolton (CC BY 2.5)"; do
	text "$SANS" 30 $GREY $y 0.9 "$line"
	y=$((y + 44))
done
card 5
finish promo-vertical 6.0 15.6 20.8
text "$SERIF" 140 $GOLD 330 0 "PACHACÚTEC"
text "$SERIF" 66 $CREAM 500 0 "El Despertar del Sol"
SHADE=high
cover portada-vertical titulo 6
fi
