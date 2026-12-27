class_name HubPlaythroughDriver
extends Node
## Plays the hub like the slice bot plays the levels: hears the arrival, leaves an offering
## at the war stone, speaks with Apo Mayta, thanks whoever gave the mission just done, and
## takes the next one, every curaca's before Vicaquirao's (the objective would skip the
## third one). Not part of the game:
## tools/chapter_playthrough.gd adds it.

signal stuck(reason: String)

const INTERACT: StringName = &"interact"
const NEAR: float = 2.0
const CHOOSE_TIME: float = 2.0
## Standing before someone, and after they finish.
const BREATH: float = 0.8
const TIMEOUT: float = 150.0
## Not getting closer for this long: something is in the way, step aside.
const BLOCKED_AFTER: float = 1.2
const SIDESTEP: float = 0.7

var level: SectorLevel
var talks: HubTalks
var offering: HubOffering
## Markers to visit before following the objective.
var visits: Array[StringName] = []

var _wait: float = 0.0
var _goal_time: float = 0.0
var _goal: StringName = &""
var _still: float = 0.0
var _aside: float = 0.0
var _last: Vector3 = Vector3.ZERO
var _done: bool = false


func _ready() -> void:
	process_physics_priority = -100


func _physics_process(delta: float) -> void:
	if _done:
		return
	if talks.dialogue.is_playing():
		_stop()
		_wait += delta
		if _wait >= FilmPlaythroughDriver.reading_time(talks.dialogue.box.shown_text()):
			_wait = 0.0
			talks.dialogue.advance()
		return
	if talks.choice.is_asking():
		_stop()
		_wait += delta
		if _wait >= CHOOSE_TIME:
			_wait = 0.0
			talks.choice.select(HubTalks.ACCEPT)
			talks.choice.confirm()
		return
	if talks.is_busy() or level.player.is_held():
		_stop()
		_wait = 0.0
		return
	var goal: StringName = _next_goal()
	if goal == &"":
		_stop()
		return
	_goal_time = _goal_time + delta if goal == _goal else 0.0
	_goal = goal
	if _goal_time > TIMEOUT:
		_done = true
		stuck.emit("hub: could not reach %s" % goal)
		return
	_go_to(goal, delta)


func _next_goal() -> StringName:
	if not visits.is_empty():
		return visits[0]
	var best: HubTalk = null
	for talk: HubTalk in talks.talks:
		if not talks.open_missions().has(talk.mission):
			continue
		if best == null or talk.priority < best.priority:
			best = talk
	return best.marker if best != null else &""


func _go_to(goal: StringName, delta: float) -> void:
	var at: Vector3 = level.player.global_position
	var to: Vector3 = level.marker_position(goal)
	if Vector2(to.x - at.x, to.z - at.z).length() <= NEAR:
		_stop()
		_wait += delta
		if _wait >= BREATH:
			_wait = 0.0
			visits.erase(goal)
			press(INTERACT)
		return
	_wait = 0.0
	_still = _still + delta if at.distance_to(_last) < 0.02 else 0.0
	_last = at
	if _still > BLOCKED_AFTER:
		_still = 0.0
		_aside = SIDESTEP
	_aside -= delta
	if _aside > 0.0:
		Input.action_press(&"move_right")
	else:
		Input.action_release(&"move_right")
	FilmPlaythroughDriver.turn_and_walk(level, FilmPlaythroughDriver.corner_to(level, to), delta)


func _stop() -> void:
	Input.action_release(&"move_forward")
	Input.action_release(&"move_right")


## A press and release of `action`, as the player's button.
static func press(action: StringName) -> void:
	for down: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)


func _exit_tree() -> void:
	_stop()
