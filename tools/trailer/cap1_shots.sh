# Shot list of the Chapter I trailer, read by make_trailer_cap1.sh.
# clip SOURCE START LENGTH GAME_VOLUME [TITLE] [SUBTITLE] · card LENGTH LINE1 [LINE2] [SMALL]
# Text sources: CTX_SHOT_1, CTX_PROLOGUE_1–3, TITLE_NAME, TITLE_SUBTITLE (localization/ui.csv)
# and «Curacas vecinos» (docs/HISTORICAL_REFERENCES.md, Según los cronistas, Betanzos VII).
# shellcheck shell=bash disable=SC2154

# --- 16:9, ~70 s ---------------------------------------------------------------------------
start h
clip carmenca 5 4 0 "Cusco, hacia 1438"
card 3.5 "El Inca Viracocha deja la ciudad." "Uscovilca acampa a siete leguas."
clip prologo 1 3.5 0.6
card 3 "Muchos se van con él." "Cusi Yupanqui se queda."
clip carmenca 46 3.2 0.9
clip carmenca 73 3.2 0.9
clip carmenca 103.5 3.5 0.6
clip carmenca 139 3.2 0.9
card 3.2 "Los curacas vecinos esperan" "a ver quién gana."
clip mision_provisiones 47 3 0.6
clip mision_provisiones 64 3.2 0.9
clip mision_presos 60 3.2 0.9
clip mision_presos 176 3 0.7
clip mision_disputa 0.5 3 0.5
clip mision_disputa 29.5 3.2 0.9
clip mision_combate 7 3.5 0.8
clip mision_combate 47 4 1.0
clip carmenca 220 3.2 0.9
clip susurpuquio 37.5 4 0.6
clip carmenca 254.5 7 0 "PACHACÚTEC" "El Despertar del Sol"
card 7 "Capítulo I · Demo gratuita · Windows y Linux" "Buscamos jugadores de prueba" \
	"$CREDITS"
finish trailer-capitulo-1.mp4

# --- 9:16, ~30 s ---------------------------------------------------------------------------
start v
clip carmenca 5 3.5 0 "Cusco, 1438"
clip carmenca 46 2.5 0.9
clip mision_combate 47 3 1.0
clip mision_provisiones 64 2.5 0.9
clip mision_presos 60 2.5 0.9
clip mision_disputa 29.5 2.5 0.9
clip carmenca 103.5 3 0.6
clip susurpuquio 37.5 3 0.6
clip carmenca 255 4.5 0 "PACHACÚTEC" "El Despertar del Sol"
card 5.5 "Capítulo I|Demo gratuita" "Buscamos jugadores|de prueba" \
	"Windows y Linux · Juego en desarrollo|Imágenes reales del juego|Música\: Tozan (CC0) · Pututu\: David Bolton (CC BY 2.5)"
finish trailer-capitulo-1-vertical.mp4
