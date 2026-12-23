# The 16:9 takes, read by film_promo.sh. Flags: film_shot.gd.
# shellcheck shell=bash disable=SC2086,SC2154
# The Cusco from above the plaza, up to the terraces. Higher than 4.5 m, the hill no longer
# hides the foot of the apu and it seems to float.
take plaza centro $SUPPORT --start=3 --length=5 --fov=45 \
	--from=3,10.5,4.3:-6,-30,2.4 --to=2.6,5.5,3.9:-6,-30,2.4
take huida prologo --place=0,-60,0,-70 --start=7 --length=5 --fov=38 \
	--from=5,34,1.5:-2,24,1.1 --to=4.6,33.4,1.5:-1.6,24,1.15
take cusi prologo --place=0,30,0,75 --start=6 --length=6 --fov=35 \
	--from=1.5,34.2,1.55:0.1,30,1.4 --to=1.1,33.1,1.6:0.05,30,1.45
take valle carmenca --start=2 --length=5 --fov=42 \
	--from=10.4,141.6,2:8.6,149,1.35 --to=9.9,143.2,2.05:8.6,149,1.4
take terrazas carmenca --fight=1 --place=3,109.5,-3,99.5 --follow --start=19 --length=1 --fov=42 \
	--from=-3.6,2.0,1.6:0,-0.8,1.1
take paso carmenca --slice-flag=llamas_freed --fight=3 --place=0,-103,0,-110 --follow --start=8 \
	--length=1 --fov=42 --from=2.6,-4.6,1.7:0,0.6,1.1
take pueblo mision_disputa --fight=1 --place=-26,-36,-34,-40 --follow --start=17 --length=1 \
	--fov=42 --from=2.5,3.6,1.7:-0.6,0,1.1
take apo centro $SUPPORT --start=2 --length=3 --fov=38 \
	--from=-4.0,-6.9,1.5:-4.9,-4,1.38 --to=-4.2,-6.3,1.55:-5,-4,1.42
take curaca_valle centro $SUPPORT --start=2 --length=3 --fov=38 \
	--from=-20.0,-24.9,1.5:-20.9,-22,1.38 --to=-20.2,-24.3,1.55:-21,-22,1.42
take curaca_quilescachis centro $SUPPORT --start=2 --length=3 --fov=38 \
	--from=-20.0,19.1,1.5:-20.9,22,1.38 --to=-20.2,19.7,1.55:-21,22,1.42
take curaca_camino centro $SUPPORT --start=2 --length=3 --fov=38 \
	--from=20.0,-24.9,1.5:20.9,-22,1.38 --to=20.2,-24.3,1.55:21,-22,1.42
take presos mision_presos --place=2,-101,0.4,-109 --walk=0.6,-108.4 --go=1.5 --start=1.5 --length=4 \
	--fov=40 --from=3.6,-103,1.7:-0.6,-111,0.9 --to=3.2,-104,1.6:-0.6,-111,0.9
take disputa mision_disputa --place=1,9,1,-4 --walk=0.8,-3 --go=1 --start=1 --length=4.5 --fov=42 \
	--from=2.7,12,1.9:0.3,-1,1.5 --to=2.6,9.5,1.8:0.3,-4,1.5
take aliados mision_combate $SUPPORT --fight=1 --place=-2,29,-1,18 --follow --start=17 --length=1 \
	--fov=45 --from=6.4,0.5,2.2:0,-0.3,1.0
take vision susurpuquio --vision=1.5 --place=-4,-34.4,-4,-38 --start=1 --length=9 --fov=40 \
	--from=-1.6,-29.2,1.9:-4,-38,1.6 --to=-2.4,-30.8,1.9:-4,-38,1.6
take titulo carmenca --place=0,-140,0,-120 --start=2 --length=6 --fov=45 \
	--from=0.9,-144.6,2.1:0,-130,1.6 --to=0.8,-143.4,2:0,-130,1.6
# The duel: parries, a dodge and the execution, at the stores the chancas plundered.
take duelo mision_provisiones --fight=1 --duel --place=-10,68,-10,58 --follow --start=18 \
	--length=0.5 --fov=42 --from=-3.4,1.6,1.6:0.2,-0.6,1.1
take maizales mision_provisiones --fight=3 --place=0,-60,1,-70 --follow --start=13 --length=0.5 \
	--fov=42 --from=3.6,2.0,1.6:0,-0.8,1.1
take campamento mision_presos --fight=2 --place=0,-90,0,-100 --follow --start=13 --length=0.5 \
	--fov=42 --from=-3.6,2.0,1.6:0,-0.8,1.1
take huaca centro $SUPPORT --place=-7,5.6,-7,2 --start=1.5 --length=4 --fov=42 \
	--from=-4.6,9.6,1.9:-7,2.6,1.7 --to=-5.4,8.8,1.7:-7,2.4,1.9
# With the game's camera and interface: a curaca asks for help, and the codex.
take charla centro --support=1 --chapter-flag=hub_arrival_heard --done=prologo,carmenca \
	--play-camera --place=-19.9,-24.0,-21,-22 --press=interact@1.5,interact@3.5,interact@5.5 \
	--length=8
take codice carmenca --play-camera --codex --place=0,60,0,40 --press=codex@6,ui_down@7.5,ui_down@9 \
	--length=10
