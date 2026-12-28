class_name AmbienceTuning
extends Resource
## What makes a sector feel alive (F15, DECISIONS/0026): wind in the plants, natural ground,
## clouds with their shadows, dust and blades in the air. One .tres per place; a level
## without it looks as it did. Colours still come from the PaletteTuning.

@export_group("Wind")
## Where the wind blows to, in degrees around the Y axis (0: +X, 90: +Z), world space.
@export_range(-180.0, 180.0, 1.0, "suffix:°") var wind_deg: float = 25.0
## How far the tip of an ichu tuft leans in a gust.
@export_range(0.0, 1.0, 0.01, "suffix:m") var sway: float = 0.16
@export_range(0.0, 0.2, 0.005, "suffix:m") var flutter: float = 0.03
@export_range(5.0, 120.0, 1.0, "suffix:m") var gust_size: float = 34.0
@export_range(0.0, 30.0, 0.5, "suffix:m/s") var gust_speed: float = 7.0
## How far the top of a hearth's smoke is carried.
@export_range(0.0, 5.0, 0.1, "suffix:m") var smoke_lean: float = 1.2

@export_group("Ground")
## Size of the patches of earth and dry grass.
@export_range(4.0, 100.0, 1.0, "suffix:m") var patch_size: float = 26.0
## How far the grass of the patches goes from the dry green of the palette to the gold of
## the ichu.
@export_range(0.0, 1.0, 0.01) var golden: float = 0.45
## Tufts of short grass per square metre where the ground is grassy (0: none).
@export_range(0.0, 4.0, 0.1) var turf: float = 1.6
## How far the edge of the path wanders.
@export_range(0.0, 1.0, 0.05, "suffix:m") var path_wander: float = 0.6

@export_group("Meadow")
## Natural slopes and meadows (F15, the sample of Provisiones). 0: as before.
## How far the plants take the colour of the ground they stand on as they recede: up close
## each tuft is seen, from afar they make one slope.
@export_range(0.0, 1.0, 0.05) var far_blend: float = 0.0
## How much of the rock on the steep banks gives way to earth and grass.
@export_range(0.0, 1.0, 0.05) var soil_banks: float = 0.0
## Tussocks painted on the ground where the plants are too far to be drawn.
@export_range(0.0, 1.0, 0.05) var far_tussocks: float = 0.0
## How far the short grass goes from its green to the gold of the ichu.
@export_range(0.0, 1.0, 0.05) var turf_gold: float = 0.0
## How much taller the short grass grows in the thick of its patches (1: twice as tall).
@export_range(0.0, 2.0, 0.05) var turf_tall: float = 0.0

@export_group("Cinematic")
## Looks of the cinematic sample (DECISIONS/0030). Off: as before.
## Ichu and short grass as clumps of thin blades on cards instead of the modelled tufts.
@export var grass_cards: bool = false
## How far walls, houses and rocks settle in the ground: shade and bare earth around them, damp
## and dust up their foot, grass against them and loose straw on the eaves (SectorContact).
@export_range(0.0, 1.0, 0.05) var contact: float = 0.0
## How much the open air shows on people: faded and dusty cloth, relief on the skin and loose
## hair (CharacterGarments.wear). 0: as before.
@export_range(0.0, 1.0, 0.05) var people_wear: float = 0.0
## Earth, grass, path and stone photographed (CC0, docs/ASSET_SOURCES.md) instead of drawn. The
## colour is still the palette's.
@export var photo_surfaces: bool = false

@export_group("Clouds")
@export_range(0.0, 1.0, 0.01) var cloud_cover: float = 0.4
@export_range(0.0, 1.0, 0.01) var cloud_opacity: float = 0.85
@export var cloud_lit: Color = Color(0.95, 0.94, 0.92)
@export var cloud_shaded: Color = Color(0.7, 0.75, 0.82)
## Which part of the noise the clouds are cut from: another sky for each place.
@export var cloud_offset: Vector2 = Vector2.ZERO
@export_range(0.0, 0.05, 0.0005) var cloud_drift: float = 0.004
## Light a cloud's shadow takes from the ground and the plants.
@export_range(0.0, 1.0, 0.01) var cloud_shade: float = 0.3
@export_range(20.0, 800.0, 10.0, "suffix:m") var cloud_shadow_size: float = 220.0
@export_range(0.0, 20.0, 0.5, "suffix:m/s") var cloud_shadow_speed: float = 4.0

@export_group("Air")
## Dust at a runner's feet: puffs per second at full speed (0: none).
@export_range(0, 80) var dust_rate: int = 40
## Below this speed no dust rises.
@export_range(0.0, 8.0, 0.1, "suffix:m/s") var dust_from_speed: float = 3.0
## Dry blades the wind carries around the camera (0: none).
@export_range(0, 200) var motes: int = 40

@export_group("Water")
## How fast the streams run.
@export_range(0.0, 5.0, 0.05, "suffix:m/s") var stream_speed: float = 0.9

@export_group("Models")
## The ichu, shrubs, maize and llamas modelled in Blender instead of the ones built in code.
@export var blender_plants: bool = true
@export var blender_llamas: bool = true


## The wind on the ground plane (unit vector, world x and z).
func wind() -> Vector2:
	return Vector2.from_angle(deg_to_rad(wind_deg))
