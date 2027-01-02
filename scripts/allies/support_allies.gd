class_name SupportAllies
extends Node3D
## The men who fight at Cusi's side (F4 task 6, DECISIONS/0012): who comes is a list of
## groups by Apoyo (`SupportAllyGroup`, F10 task 9). Some run in from behind when one of the
## tuning's zones sees the player (the comuneros of the pass, the curacas' men); others walk
## with him from the start of the level (F15, DECISIONS/0033). Once here, all of them follow
## him between fights (AllyFollow), and in any fight each draws one chanca away. They are
## chanca warriors on the player's side with their own data, and their blows can kill
## (DECISIONS/0032), slower than the player's. When no free chanca is left facing the
## player, the nearest drawn one comes back; whoever has none of his own helps Cusi with his
## (DECISIONS/0034), which keeps going for Cusi. When reinforcements arrive, the idle ones draw
## them away too, but the nearest one still comes for the player (F4 task 12b).
## Whoever falls is out until the next checkpoint or zone; nobody is lost for good.

signal allies_arrived

const HITBOX_PATH: NodePath = AllyBody.HITBOX_PATH

@export var tuning: SupportAlliesTuning
## The warrior scene, configured as a comunero by code.
@export var ally_scene: PackedScene
@export var arena: ArenaController
@export var slice: SliceDirector
@export var level: SectorLevel

## The chapter's Apoyo and progress, set by LevelEntry inside the game shell (F8 task 6,
## F10 task 9). Null: only this level's flags count, as in the slice.
var support: SupportLedger
var progress: ChapterProgress

## The ones standing.
var _allies: Array[EnemyController] = []
## The bodies of those who fell; they go on their own (EnemyDead), or all on a retry.
var _fallen: Array[Node] = []
var _help := AllyHelp.new()
## Ally -> who he is ("group:number"), so that only the missing ones are brought.
var _who: Dictionary[EnemyController, String] = {}
## Chanca drawn away -> the comunero holding it, and the director it had.
var _pairs: Dictionary[EnemyController, EnemyController] = {}
var _directors: Dictionary[EnemyController, EncounterDirector] = {}
var _follow: AllyFollow
## The ones who walk along have joined Cusi.
var _joined: bool = false
var _arrived: bool = false
var _announced: bool = false
## The active zone has seen the player and its chancas have been shared out.
var _shared: bool = false
## Cusi (or a prisoner) fell: the next start is a retry.
var _lost: bool = false


func _ready() -> void:
	assert(tuning != null and ally_scene != null, "SupportAllies: tuning and scene.")
	assert(arena != null and slice != null and level != null, "SupportAllies: parts.")
	if tuning.follow != null:
		_follow = AllyFollow.new(tuning.follow)
	arena.encounter_started.connect(_on_encounter_started)
	arena.reinforcements_arrived.connect(_on_reinforcements_arrived)
	slice.checkpoint_reached.connect(_on_checkpoint_reached)


func _physics_process(_delta: float) -> void:
	if arena.state == ArenaController.EncounterState.DEFEATED:
		_lost = true
		return
	# Once the slice has put Cusi where he starts.
	if not _joined and slice.flow != null:
		_join()
	if not _arrived and _should_come():
		_arrive()
	if not _shared and arena.is_zone_engaged():
		_shared = true
		_pair_idle()
	_release_if_alone()
	_help_cusi()
	_walk_along()


func has_arrived() -> bool:
	return _arrived


func allies() -> Array[EnemyController]:
	return _allies


## The comunero holding `chanca` away from the player, or null.
func holder_of(chanca: EnemyController) -> EnemyController:
	return _pairs.get(chanca, null)


## The groups who come now, with this level's flags and the chapter's Apoyo.
func coming() -> Array[SupportAllyGroup]:
	var out: Array[SupportAllyGroup] = []
	for group: SupportAllyGroup in tuning.groups:
		if group.count > 0 and group.comes(slice, support, progress):
			out.append(group)
	return out


func _should_come() -> bool:
	return (
		tuning.zones.has(arena.active_zone)
		and arena.is_zone_engaged()
		and coming().any(func(g: SupportAllyGroup) -> bool: return not g.walks_along)
	)


func _arrive() -> void:
	_arrived = true
	var missing: Array[Dictionary] = _missing(false)
	for i: int in missing.size():
		_spawn(missing[i], _spawn_point(i, missing.size()))
	_shared = true
	_pair_idle()
	if not _announced:
		_announced = true
		slice.announce(tuning.notice)
	allies_arrived.emit()


## The ones who walk along take their places beside Cusi: at the start and on a retry.
func _join() -> void:
	_joined = true
	if _follow == null:
		return
	# The way he faces; the body looks along -Z.
	_follow.heading = arena.player.global_basis * Vector3.FORWARD
	for who: Dictionary in _missing(true):
		var at: Vector3 = _follow.slot(arena.player, _allies.size(), _map())
		_spawn(who, at + Vector3.UP * 0.1)


## Those of the groups coming who are not here: [{"id", "look"}].
func _missing(walks_along: bool) -> Array[Dictionary]:
	var here: Array = _who.values()
	var out: Array[Dictionary] = []
	for group: SupportAllyGroup in coming():
		if group.walks_along != walks_along:
			continue
		for i: int in group.count:
			var id: String = "%d:%d" % [tuning.groups.find(group), i]
			if not here.has(id):
				out.append({"id": id, "look": group.look if group.look != null else tuning.look})
	return out


func _help_cusi() -> void:
	var idle: Array[EnemyController] = []
	for ally: EnemyController in _allies:
		if not _pairs.values().has(ally):
			idle.append(ally)
	_help.update(idle, _nearest_free(), tuning.max_helpers)


## The chanca nearest to Cusi that nobody holds, once the zone has seen him; or null.
func _nearest_free() -> EnemyController:
	var best: EnemyController = null
	if not arena.is_zone_engaged():
		return best
	var at: Vector3 = arena.player.global_position
	for chanca: EnemyController in arena.alive_enemies():
		if _pairs.has(chanca):
			continue
		if best == null or chanca.distance_to(at) < best.distance_to(at):
			best = chanca
	return best


func _walk_along() -> void:
	if _follow == null:
		return
	var busy: Array[EnemyController] = []
	busy.assign(_pairs.values())
	busy.append_array(_help.helpers)
	var fight: bool = arena.is_zone_engaged()
	for ally: EnemyController in _follow.update(_allies, busy, arena.player, fight):
		ally.global_position = _follow.behind(arena.player, tuning.spawn_behind, _map(), _allies)
		ally.velocity = Vector3.ZERO
		ally.home_position = ally.global_position
		ally.reset_physics_interpolation()


func _map() -> RID:
	return get_world_3d().navigation_map


## Each idle comunero draws away an unpaired chanca, farthest from the player first; the
## nearest one always stays the player's.
func _pair_idle() -> void:
	var chancas: Array[EnemyController] = []
	for chanca: EnemyController in arena.alive_enemies():
		if not _pairs.has(chanca):
			chancas.append(chanca)
	var player_at: Vector3 = arena.player.global_position
	chancas.sort_custom(
		func(a: EnemyController, b: EnemyController) -> bool:
			return a.distance_to(player_at) > b.distance_to(player_at)
	)
	var next: int = 0
	for ally: EnemyController in _allies:
		if next >= chancas.size() - 1:
			return
		if not _pairs.values().has(ally):
			_pair(ally, chancas[next])
			next += 1


func _spawn(who: Dictionary, at: Vector3) -> void:
	var ally: EnemyController = AllyBody.make(ally_scene, tuning.data, who["look"] as CharacterLook)
	ally.name = "Comunero%d" % _allies.size()
	ally.position = at
	# Looking where Cusi looks.
	ally.rotation.y = arena.player.rotation.y
	add_child(ally)
	AllyBody.settle(ally, arena.player)
	ally.health.died.connect(_on_ally_died.bind(ally))
	_allies.append(ally)
	_who[ally] = str(who["id"])


## Behind the player along the slope (+Z in the layout is downhill), on the navmesh.
func _spawn_point(index: int, count: int) -> Vector3:
	var local: Vector3 = level.sector.to_local(arena.player.global_position)
	var side: float = (index - (count - 1) * 0.5) * tuning.spawn_spread
	var xz := Vector2(local.x + side, local.z + tuning.spawn_behind)
	var at: Vector3 = level.to_global_point(xz)
	return NavigationServer3D.map_get_closest_point(_map(), at) + Vector3.UP * 0.1


func _pair(ally: EnemyController, chanca: EnemyController) -> void:
	if chanca.director != null:
		chanca.director.release_token(chanca)
	_directors[chanca] = chanca.director
	_pairs[chanca] = ally
	chanca.director = null
	chanca.perception.target = ally
	chanca.perception.alert_to(ally.global_position)
	ally.perception.target = chanca
	ally.perception.alert_to(chanca.global_position)


## Sends a drawn chanca back to the player; its comunero stands down.
func _release(chanca: EnemyController) -> void:
	var ally: EnemyController = _pairs[chanca]
	var director: EncounterDirector = _directors[chanca]
	_pairs.erase(chanca)
	_directors.erase(chanca)
	if is_instance_valid(ally):
		ally.perception.target = null
	if not is_instance_valid(chanca):
		return
	chanca.director = director
	if not chanca.is_dead():
		chanca.perception.target = arena.player
		chanca.perception.alert_to(arena.player.global_position)


func _release_if_alone() -> void:
	for chanca: EnemyController in _pairs.keys():
		if not is_instance_valid(chanca) or chanca.is_dead():
			_release(chanca)
	var alive: Array[EnemyController] = arena.alive_enemies()
	if alive.is_empty() or _pairs.is_empty():
		return
	for chanca: EnemyController in alive:
		if not _pairs.has(chanca):
			return
	var player_at: Vector3 = arena.player.global_position
	var nearest: EnemyController = alive[0]
	for chanca: EnemyController in alive:
		if chanca.distance_to(player_at) < nearest.distance_to(player_at):
			nearest = chanca
	_release(nearest)


func _on_ally_died(ally: EnemyController) -> void:
	for chanca: EnemyController in _pairs.keys():
		if _pairs[chanca] == ally:
			_release(chanca)
	_allies.erase(ally)
	_help.helpers.erase(ally)
	_fallen.append(ally)
	ally.tree_exiting.connect(_fallen.erase.bind(ally))
	_who.erase(ally)


func _on_reinforcements_arrived(zone: int) -> void:
	if zone == arena.active_zone:
		_pair_idle()


## Whoever fell catches up from behind.
func _on_checkpoint_reached(_marker: StringName) -> void:
	if not _joined or _follow == null:
		return
	for who: Dictionary in _missing(true):
		var at: Vector3 = _follow.behind(arena.player, tuning.spawn_behind, _map(), _allies)
		_spawn(who, at + Vector3.UP * 0.1)


## A zone starts: the ones here stay, rested, and whoever fell comes back. On a retry after
## a defeat everybody starts over: the ones who walk along beside Cusi, and the others when
## the zone sees him.
func _on_encounter_started() -> void:
	_pairs.clear()
	_directors.clear()
	_help.helpers.clear()
	_arrived = false
	_shared = false
	if _lost:
		_lost = false
		for ally: EnemyController in _allies:
			ally.queue_free()
		for body: Node in _fallen.duplicate():
			body.queue_free()
		_fallen.clear()
		_allies.clear()
		_who.clear()
		if _joined:
			_join()
		return
	for ally: EnemyController in _allies:
		ally.perception.target = null
		ally.health.reset()
	_on_checkpoint_reached(&"")
