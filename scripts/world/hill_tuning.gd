class_name HillTuning
extends Resource
## The sides of a sector as hills instead of straight cuts (F15 task 7). At their foot, a low
## eroded bank too steep to climb, whose line wanders outwards; above it, slopes with their
## own height, spurs and gullies. Only what lies beyond the corridor changes: the ground
## where Cusi walks and fights keeps its shape.

## The lowest bank that still holds Cusi in.
const MIN_BANK: float = 2.6

@export_group("Bank")
## Height of the bank, on average, and how much it varies (share of it). It is what stops
## Cusi: with its steepness, never under MIN_BANK.
@export_range(2.5, 12.0, 0.1, "suffix:m") var bank_rise: float = 3.6
@export_range(0.0, 0.5, 0.01) var bank_vary: float = 0.28
## Rise over run: over 1 the player's and the enemies' feet slip (45°).
@export_range(1.4, 4.0, 0.05) var bank_grade: float = 2.2
## The bank stands up to this far beyond the corridor, in bays and spurs.
@export_range(0.0, 12.0, 0.1, "suffix:m") var wander: float = 4.5
@export_range(5.0, 100.0, 1.0, "suffix:m") var wander_size: float = 26.0

@export_group("Slope")
## Height the hill tends to, over the bank's foot, and how much it varies along the sector.
@export_range(3.0, 80.0, 0.5, "suffix:m") var rise: float = 14.0
@export_range(0.0, 0.9, 0.01) var rise_vary: float = 0.5
@export_range(10.0, 300.0, 1.0, "suffix:m") var rise_size: float = 62.0
## Metres in which it climbs two thirds of that height: small, a wall; large, a gentle hill.
@export_range(3.0, 100.0, 0.5, "suffix:m") var spread: float = 17.0
## Gullies running down the slope: how deep and how far apart.
@export_range(0.0, 10.0, 0.1, "suffix:m") var gully_depth: float = 2.0
@export_range(4.0, 80.0, 1.0, "suffix:m") var gully_size: float = 17.0
## Past the slope the ground keeps climbing this much, to join the far hills.
@export_range(0.0, 0.5, 0.01) var far_grade: float = 0.12
## The hills come down to this share of their height at both ends of the sector, over the
## last `end_run` metres: there the ground stops, and a tall hill would end in a horn.
@export_range(0.0, 1.0, 0.01) var end_share: float = 0.25
@export_range(1.0, 100.0, 1.0, "suffix:m") var end_run: float = 38.0
@export var seed: int = 7

@export_group("Rock")
## Beds of rock that break the slope in ledges: how much of it they shape and how thick each is.
@export_range(0.0, 1.0, 0.05) var ledge_share: float = 0.0
@export_range(1.0, 15.0, 0.1, "suffix:m") var ledge_size: float = 4.5
## Lumps of the slope in every direction, up or down this much.
@export_range(0.0, 5.0, 0.1, "suffix:m") var lumps: float = 0.0

var _noise: FastNoiseLite


## Height over the profile, `outside` metres beyond the corridor's edge on the side `sgn`
## (-1 or 1), at `z`, with the sector's end `to_end` metres away. 0 inside the corridor.
func height(outside: float, sgn: float, z: float, to_end: float = INF) -> float:
	if outside <= 0.0:
		return 0.0
	# Each side reads its own stretch of the noise.
	var lane: float = 500.0 * sgn
	var from_bank: float = outside - wander * _wave(z / wander_size, lane)
	if from_bank <= 0.0:
		return 0.0
	var bank: float = maxf(
		bank_rise * (1.0 + bank_vary * (_wave(z / 11.0, lane + 90.0) * 2.0 - 1.0)), MIN_BANK
	)
	var run: float = bank / bank_grade
	if from_bank <= run:
		return from_bank * bank_grade
	var up: float = from_bank - run
	var top: float = rise * (1.0 + rise_vary * (_wave(z / rise_size, lane + 180.0) * 2.0 - 1.0))
	var slope: float = maxf(top - bank, 1.0) * (1.0 - exp(-up / spread))
	# Sharp at the bottom and round on the back, slanting a little as they climb.
	var across: float = _wave((z + up * 0.35) / gully_size, lane + 270.0 + up * 0.012)
	var gully: float = pow(1.0 - absf(across * 2.0 - 1.0), 2.0) * gully_depth
	var whole: float = maxf(slope - gully * smoothstep(0.0, 9.0, up), -0.15 * bank)
	# At the ends the crest is uneven too, or it would draw a ruled line against the sky.
	var crest: float = end_share * (0.2 + 1.6 * _wave(outside / 15.0, lane + 360.0))
	if ledge_share > 0.0 or lumps > 0.0:
		whole = _broken(whole, up, z, lane)
	return bank + (whole + up * far_grade) * lerpf(crest, 1.0, smoothstep(0.0, end_run, to_end))


## The slope `whole` metres high broken in ledges and lumps; its foot stays as it is.
func _broken(whole: float, up: float, z: float, lane: float) -> float:
	var share: float = smoothstep(0.0, 6.0, up)
	whole += (_wave(up / 7.0, lane + z / 7.0 + 450.0) * 2.0 - 1.0) * lumps * share
	# The beds dip along the valley and come and go.
	var dip: float = z * 0.11 + _wave(z / 17.0, lane + 540.0) * ledge_size
	var bed: float = (whole + dip) / ledge_size
	var step: float = floorf(bed) + smoothstep(0.55, 1.0, bed - floorf(bed))
	var shown: float = ledge_share * share * smoothstep(0.3, 0.6, _wave(z / 23.0, lane + 630.0))
	return lerpf(whole, step * ledge_size - dip, shown)


## Smooth noise, 0..1, one lump per unit of `at`.
func _wave(at: float, lane: float) -> float:
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = seed
		_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_noise.fractal_type = FastNoiseLite.FRACTAL_NONE
		_noise.frequency = 0.5
	return clampf(_noise.get_noise_2d(at, lane) * 0.62 + 0.5, 0.0, 1.0)
