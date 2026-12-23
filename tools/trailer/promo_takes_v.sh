# The 9:16 takes, read by film_promo.sh. Flags: film_shot.gd.
# shellcheck shell=bash disable=SC2086,SC2154
take plaza centro $SUPPORT --start=3 --length=5 --fov=50 --from=3,40,15:-3,-4,3 --to=2.6,32,10:-3,-4,3
take cusi prologo --place=0,30,0,75 --start=6 --length=6 --fov=42 \
	--from=1.1,34.6,1.5:0.15,30,1.35 --to=0.9,33.6,1.55:0.1,30,1.4
take terrazas carmenca --fight=1 --place=3,109.5,-3,99.5 --follow --start=19 --length=1 --fov=52 \
	--from=-4.6,2.6,1.8:0,-0.6,1.2
take paso carmenca --slice-flag=llamas_freed --fight=3 --place=0,-103,0,-110 --follow --start=8 \
	--length=1 --fov=52 --from=3.0,-5.4,1.8:0,0.6,1.3
take pueblo mision_disputa --fight=1 --place=-26,-36,-34,-40 --follow --start=17 --length=1 \
	--fov=52 --from=3.2,4.4,1.9:-0.4,0,1.2
take aliados mision_combate $SUPPORT --fight=1 --place=-1,26,-1,18 --follow --start=17 --length=1 \
	--fov=56 --from=3.8,-6.4,2.4:0,0.8,1.3
take vision susurpuquio --vision=1.5 --place=-4,-34.4,-4,-38 --start=1 --length=9 --fov=46 \
	--from=-3.0,-28.6,1.9:-3.9,-38,1.9 --to=-3.1,-30.2,1.9:-3.9,-38,1.9
take titulo carmenca --place=0,-140,0,-120 --start=2 --length=6 --fov=50 \
	--from=0.4,-145.4,2.1:0,-130,1.9 --to=0.4,-144.2,2:0,-130,1.9
