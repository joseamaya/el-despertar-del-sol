# The 9:16 takes, read by film_promo.sh. Flags: film_shot.gd.
# shellcheck shell=bash disable=SC2086,SC2154
# plaza: not higher than 4.5 m, or the foot of the apu shows (promo_takes_h.sh).
take plaza centro $SUPPORT --start=3 --length=5 --fov=50 \
	--from=3,11,4.2:-6,-30,3.2 --to=2.6,7,3.9:-6,-30,3.2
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
take titulo carmenca --place=8,153,14,220 --start=2 --length=6 --fov=50 \
	--from=8.9,146.9,2.45:12,220,28 --to=8.9,147.6,2.4:12,220,28
take duelo mision_provisiones --fight=1 --duel --place=-10,68,-10,58 --follow --start=18 \
	--length=0.5 --fov=52 --from=-3.4,1.6,1.6:0.2,-0.6,1.1
take maizales mision_provisiones --fight=3 --place=0,-60,1,-70 --follow --start=13 --length=0.5 \
	--fov=52 --from=3.6,2.0,1.6:0,-0.8,1.1
take campamento mision_presos --fight=2 --place=0,-90,0,-100 --follow --start=13 --length=0.5 \
	--fov=52 --from=-3.6,2.0,1.6:0,-0.8,1.1
take huida prologo --leave=0.2 --start=4 --length=8 --fov=50 \
	--from=11,15,1.7:4.5,6,1.1 --to=11.6,16,1.7:5,8,1.1
take mirador prologo --place=-7,-100,0,-40 --start=2 --length=5 --fov=56 \
	--from=-6.4,-104.8,2.6:-3,-60,6 --to=-6.6,-104.1,2.6:-3,-60,6
take alba carmenca --place=8,153,14,220 --start=2 --length=5 --fov=56 \
	--from=8.6,148.4,2.6:12,196,12 --to=8.4,149.1,2.6:12,196,12
take curaca_valle centro $SUPPORT --start=2 --length=3 --fov=46 \
	--from=-20.0,-24.9,1.5:-20.9,-22,1.38 --to=-20.2,-24.3,1.55:-21,-22,1.42
take rito carmenca --slice-flag=llamas_freed --play-camera --rite=1 --place=-13.4,63.4,-16,61 \
	--start=1 --length=13
