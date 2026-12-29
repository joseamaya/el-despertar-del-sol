# The shots, texts and sound of the promotional video, read by make_promo.sh. The times fit
# the takes filmed on 2026-12-29 (the look of Carmenca in every level, the standing stones of
# the huaca): fights change with every filming, so check them with contact sheets.
# The idea: show everything there is to play, one big word per thing. "play/..." shots are
# pieces of the levels as they are played, with their interface (film_play.sh).
#
# Text sources (localization/ui.csv): CTX_SHOT_2 and CTX_SHOT_3 (shortened),
# HUB_OBJECTIVE_CURACAS, the MISSION_* names and their objectives, NOTICE_ALLIES_CURACAS,
# TITLE_NAME and TITLE_SUBTITLE. Nothing is written over the figure of Susurpuquio nor over
# the silhouettes of the huaca (docs/DECISIONS/0017).
# shellcheck shell=bash disable=SC2154

CREDITS=("Juego en desarrollo · Imágenes reales del juego, con cámara de video"
	"Música: Tozan (CC0) · Pututu: David Bolton (CC BY 2.5)")
LINK="joseamaya.itch.io/el-despertar-del-sol"
# The dialogue box with the face of who talks, and the middle of the frame, seen closer.
TALK=1600:900:0:180
CLOSE=1280:720:320:240
# The second in which the music gets loud.
LOUD=17

# --- 16:9 ----------------------------------------------------------------------------------
if [[ -z "${1:-}" || "${1:-}" == h ]]; then
start h
say "Un ejército viene por el Cusco."
clip ciudad 2.6 3 0.5 0.4
say "Tu padre, el Inca, se va."
clip padre 2.6 1.6 0.6
clip huida 7.6 2.2 0.8
say "Tú te quedas."
clip mirador 3 2 0.6
clip alba 3.4 1.8 0.6
music=$(calc "$LOUD-$AT")
clip paso 1.5 0.7 1.0
clip maizales 3.4 0.7 1.0
clip pueblo 3.2 0.7 1.0
clip campamento 4.6 0.8 1.0
text "$SERIF" 150 $GOLD 210 0 "PACHACÚTEC"
text "$SERIF" 62 $CREAM 390 0.3 "El Despertar del Sol"
SHADE=high HIT=1
clip titulo 2.6 2.2 0.5
# The combat.
shout "GOLPEA"
clip bloqueo 8.6 1.4 1.0
shout "BLOQUEA" "en el último instante"
clip bloqueo 2.4 1.5 1.0
shout "ESQUIVA"
clip esquiva 10.2 1.3 1.0
shout "REMATA"
clip bloqueo 12.2 1.4 1.0
shout "ENTRENA"
CROP=$CLOSE
clip play/carmenca 48.2 1.6 0.8
shout "DEFIENDE CARMENCA"
clip paso 4.1 1.8 1.0
clip terrazas 2.2 1.7 1.0
clip pueblo 9.2 1.8 1.0
# The Cusco.
shout "RECORRE EL CUSCO"
clip plaza 3.4 2 0.5
shout "HABLA CON LOS CURACAS"
clip curaca_valle 2 0.9 0.4
SINCE=-1 && shout "HABLA CON LOS CURACAS"
clip curaca_quilescachis 2 0.9 0.4
SINCE=-1 && shout "HABLA CON LOS CURACAS"
clip curaca_camino 2 1 0.4
CROP=$TALK
clip charla 2 1.8 0.8
CROP=$TALK
clip charla 6.2 1.4 0.8
# Each mission, by its name.
shout "LO QUE SE LLEVARON" "Recupera la comida del valle"
clip play/mision_provisiones 65.2 1.8 0.9
clip maizales 5.4 1 1.0
CROP=$CLOSE
clip play/mision_provisiones 89.9 1 0.8
shout "LOS PRESOS DE CONCHACALLA" "Desátalos"
clip campamento 9.2 1.6 1.0
clip play/mision_presos 101.1 1.7 0.8
shout "IRSE O QUEDARSE" "Tú decides"
clip disputa 1.1 1.7 0.7
CROP=$TALK
clip play/mision_disputa 62.85 1.5 0.8
shout "ANTE LOS CURACAS" "Sus hombres pelean a tu lado"
clip aliados 4 2.4 1.0
clip aliados 7 1.7 1.0
# What else there is.
shout "DEJA TU OFRENDA" "en la huaca"
clip rito 1.8 1.9 0.6
clip rito 4.7 3.6 1.0
shout "DESATA LAS LLAMAS"
CROP=1280:720:0:360
clip play/carmenca 166.25 1.3 0.8
shout "INSPIRADO EN LAS CRÓNICAS" "Descúbrelas en el códice"
CROP=1560:878:178:100
clip codice 7.2 2.3 0.8 0 0.3
quiet=$AT
clip vision 2 4.6 1.0 0.5 0.3
loud=$AT
clip terrazas 9 0.6 1.0
clip duelo 4.4 0.5 1.0
clip campamento 7 0.6 1.0
clip maizales 11 0.5 1.0
clip aliados 9 0.6 1.0
clip pueblo 10.5 0.5 1.0
clip paso 5.3 0.5 1.0
clip bloqueo 7.2 0.8 1.0
text "$SERIF" 150 $GOLD 210 0.1 "PACHACÚTEC"
text "$SERIF" 62 $CREAM 390 0.5 "El Despertar del Sol"
SHADE=high HIT=1
clip titulo 2.6 3.2 0.5 0 0.3
text "$SERIF" 110 $GOLD 270 0.1 "JUÉGALO GRATIS"
text "$SERIF" 54 $CREAM 430 0.4 "Capítulo I · Windows y Linux"
text "$SANS" 40 $CREAM 560 0.7 "$LINK"
text "$SERIF" 46 $CREAM 680 1 "Juega y cuéntanos qué te parece"
text "$SANS" 28 $GREY 940 0.9 "${CREDITS[0]}"
text "$SANS" 28 $GREY 985 0.9 "${CREDITS[1]}"
HIT=1
card 5.5
finish promo-horizontal 0.2 "$quiet" "$loud" "$music"
text "$SERIF" 170 $GOLD 190 0 "PACHACÚTEC"
text "$SERIF" 68 $CREAM 390 0 "El Despertar del Sol"
cover portada-horizontal titulo 6
fi

# --- 9:16 ----------------------------------------------------------------------------------
if [[ -z "${1:-}" || "${1:-}" == v ]]; then
start v
say "Un ejército viene" "por el Cusco."
clip paso 6.6 1.9 1.0
say "Tu padre, el Inca, se va."
clip huida 9 1.8 0.8
say "Tú te quedas."
clip mirador 3 1.7 0.6
clip alba 3.4 1.5 0.6
music=$(calc "$LOUD-$AT")
shout "GOLPEA"
clip terrazas 4.7 1.5 1.0
shout "BLOQUEA" "en el último instante"
clip pueblo 3.4 1.5 1.0
shout "ESQUIVA"
clip duelo 13.6 1.2 1.0
shout "REMATA"
clip maizales 11.9 1.3 1.0
SHOUT=80 shout "DEFIENDE CARMENCA"
clip terrazas 9.6 1.6 1.0
clip paso 2.3 1.5 1.0
SHOUT=80 shout "RECORRE EL CUSCO"
clip plaza 3.4 1.6 0.5
SHOUT=66 shout "HABLA CON LOS CURACAS"
clip curaca_valle 1 1.3 0.4
CROP=$TALK
clip h/charla 2 1.6 0.8
SHOUT=74 shout "LO QUE SE LLEVARON" "Recupera la comida del valle"
clip play/mision_provisiones 65.2 1.8 0.9
SHOUT=84 shout "LOS PRESOS" "de Conchacalla"
clip campamento 6.6 1.5 1.0
clip play/mision_presos 101.1 1.3 0.8
SHOUT=84 shout "IRSE O QUEDARSE" "Tú decides"
CROP=$TALK
clip play/mision_disputa 62.8 1.6 0.8
SHOUT=80 shout "ANTE LOS CURACAS" "Sus hombres pelean a tu lado"
clip aliados 3.6 2.4 1.0
SHOUT=80 shout "DEJA TU OFRENDA" "en la huaca"
clip rito 1.8 1.6 0.6
clip rito 5 3 1.0
SHOUT=74 shout "DESATA LAS LLAMAS"
CROP=1280:720:0:360
clip play/carmenca 166.25 1.2 0.8
SHOUT=56 shout "INSPIRADO EN LAS CRÓNICAS" "Descúbrelas en el códice"
CROP=1560:878:178:100
clip h/codice 7.2 1.9 0.8 0 0.3
quiet=$AT
clip vision 2.2 4 1.0 0.5 0.3
loud=$AT
clip pueblo 15.4 0.5 1.0
clip campamento 12.7 0.6 1.0
clip maizales 5.6 0.6 1.0
clip duelo 15.2 0.5 1.0
clip aliados 7.4 0.6 1.0
text "$SERIF" 130 $GOLD 330 0.1 "PACHACÚTEC"
text "$SERIF" 62 $CREAM 490 0.4 "El Despertar del Sol"
SHADE=high HIT=1
clip titulo 2.6 2.6 0.5 0 0.3
text "$SERIF" 100 $GOLD 560 0.1 "JUÉGALO GRATIS"
text "$SERIF" 54 $CREAM 720 0.3 "Capítulo I · Windows y Linux"
text "$SANS" 40 $CREAM 900 0.6 "$LINK"
text "$SERIF" 50 $CREAM 1070 0.8 "Juega y cuéntanos qué te parece"
y=1370
for line in "Juego en desarrollo" "Imágenes reales del juego, con cámara de video" \
	"Música: Tozan (CC0)" "Pututu: David Bolton (CC BY 2.5)"; do
	text "$SANS" 30 $GREY $y 0.9 "$line"
	y=$((y + 44))
done
HIT=1
card 5
finish promo-vertical 0.2 "$quiet" "$loud" "$music"
text "$SERIF" 140 $GOLD 330 0 "PACHACÚTEC"
text "$SERIF" 66 $CREAM 500 0 "El Despertar del Sol"
SHADE=high
cover portada-vertical titulo 6
fi
