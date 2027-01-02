class_name AllyFollow
extends RefCounted
## Walks the men who go with Cusi beside him (F15): it gives each one his place, at Cusi's
## sides, and the pace to keep up; EnemyIdle takes him there. While Cusi talks or fights they
## stay where they are unless he is far. It decides nothing about the fighting.

## Slower than this, Cusi is standing: they keep the side they are on.
const MOVING: float = 0.5
## Changing sides has to save them this much, so they do not cross over for nothing.
const SWAP_GAIN: float = 1.0
## Metres ahead of their place they aim at while Cusi moves.
const LEAD: float = 1.0
## Closer than this to another man a spot is taken: two bodies in one place throw each other
## off the map.
const ELBOW_ROOM: float = 1.0
## Spots tried one behind the other before giving up.
const ROWS: int = 8

var tuning: AllyFollowTuning
## Where Cusi is heading (flat, unit).
var heading: Vector3 = Vector3.FORWARD
var _swapped: bool = false


func _init(values: AllyFollowTuning) -> void:
	assert(values != null, "AllyFollow needs its tuning.")
	tuning = values


## The place of man `index` beside `player`, on the navmesh `map`.
func slot(player: PlayerController, index: int, map: RID) -> Vector3:
	return on_ground(_raw_slot(player, index, _swapped), map)


## A free spot at least `metres` behind Cusi as he goes, on the navmesh `map`: clear of `men`.
func behind(
	player: PlayerController, metres: float, map: RID, men: Array[EnemyController]
) -> Vector3:
	var side: Vector3 = heading.cross(Vector3.UP)
	var at: Vector3 = player.global_position
	for row: int in ROWS:
		var back: Vector3 = player.global_position - heading * (metres + row * tuning.row_gap)
		for aside: float in [0.0, tuning.row_gap, -tuning.row_gap]:
			at = on_ground(back + side * aside, map)
			if men.all(func(m: EnemyController) -> bool: return m.distance_to(at) > ELBOW_ROOM):
				return at
	return at


## The nearest walkable point to `point`, or the same point before the navmesh is ready.
static func on_ground(point: Vector3, map: RID) -> Vector3:
	if NavigationServer3D.map_get_regions(map).is_empty():
		return point
	var at: Vector3 = NavigationServer3D.map_get_closest_point(map, point)
	return point if at == Vector3.ZERO else at


## Moves every man of `men` on. `busy` ones (each with his Chanca) keep their place in the
## row but are left alone. Returns those who got lost, for the caller to bring back.
func update(
	men: Array[EnemyController], busy: Array[EnemyController], player: PlayerController, fight: bool
) -> Array[EnemyController]:
	var lost: Array[EnemyController] = []
	if men.is_empty():
		return lost
	var flat := Vector3(player.velocity.x, 0.0, player.velocity.z)
	var pace: float = flat.length()
	if pace > MOVING:
		heading = flat / pace
		_choose_sides(men, player)
	var map: RID = player.get_world_3d().navigation_map
	for i: int in men.size():
		var ally: EnemyController = men[i]
		if busy.has(ally):
			continue
		if not fight and ally.distance_to(player.global_position) > tuning.lost_distance:
			lost.append(ally)
			continue
		_send(ally, slot(player, i, map), pace, fight or player.is_held())
	return lost


## Sends `ally` to `place`. With Cusi moving at `pace` he aims a little ahead of it, so that
## he runs on with him instead of stopping at each step; with Cusi standing he goes there and
## stops. `settled` (a fight, a talk): he stays put unless his place is far.
func _send(ally: EnemyController, place: Vector3, pace: float, settled: bool) -> void:
	var gap: float = ally.distance_to(place)
	var moving: bool = pace > MOVING and not settled
	if moving:
		place += heading * LEAD
		gap = ally.distance_to(place) - LEAD
	elif gap <= _patience(ally, settled):
		ally.home_position = ally.global_position
		return
	ally.home_position = place
	ally.home_speed = clampf(pace + gap * tuning.catch_up, tuning.min_speed, tuning.max_speed)


## How far his place may be before he goes there: less once he is on his way.
func _patience(ally: EnemyController, settled: bool) -> float:
	var walking: bool = ally.distance_to(ally.home_position) > EnemyController.ARRIVE_DISTANCE
	if walking:
		return tuning.settle_distance
	return tuning.settled_leash if settled else tuning.start_distance


func _raw_slot(player: PlayerController, index: int, swapped: bool) -> Vector3:
	return EscortRules.flank_slot(
		player.global_position, heading, index, tuning.aside, tuning.behind, tuning.row_gap, swapped
	)


## When Cusi turns back, each keeps to the side he is already on.
func _choose_sides(men: Array[EnemyController], player: PlayerController) -> void:
	var now: float = 0.0
	var other: float = 0.0
	for i: int in men.size():
		now += men[i].distance_to(_raw_slot(player, i, _swapped))
		other += men[i].distance_to(_raw_slot(player, i, not _swapped))
	if other + SWAP_GAIN < now:
		_swapped = not _swapped
