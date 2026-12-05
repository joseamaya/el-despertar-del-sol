class_name LevelEntry
extends Node
## A level's door to the game shell (F8 tasks 3–5, `docs/fases/F8-diseno-tecnico.md`). The
## LevelHost finds it among the level's children and calls `host()`: from then on the
## level's pause menu offers going back to the title, "start again" asks the shell instead
## of reloading the scene, and checkpoints and the end are reported so the shell can save.
## `prepare()`, before the level enters the tree, continues a saved game. `enter()` puts the
## player at an entry marker. Without a shell (tests, benchmark, the 0.2-slice) the level
## works as before and this node does nothing.

## Restart this level (pause menu or the end screen).
signal restart_requested
## Leave the level for the title menu.
signal title_requested
## The level's sequence is over, with the flags it set (F8 task 4).
signal level_finished(flags: Array[StringName])
## A checkpoint was reached: a good moment to save (F8 task 5).
signal checkpoint_reached(marker: StringName)
## The level is over and the player chose to go on (F8 task 7).
signal continue_requested
## The hub: the player chose a mission's door (F8 task 8).
signal mission_chosen(mission_id: StringName)
## A mission: the player chose to leave it for the hub (F10 task 3).
signal hub_requested

@export var level: SectorLevel
@export var pause_menu: PauseMenu
@export var slice: SliceDirector
## Optional: what the saved game keeps of the level (F8 task 5).
@export var codex: Codex
@export var rite: HuacaRite
## Optional: they read the chapter's Apoyo (F8 task 6).
@export var support_allies: SupportAllies
## Optional: the people who come or go with the chapter's Apoyo and flags (F10 task 8).
@export var crowds: Array[SectorCrowd] = []
## Optional: its end screen turns into "mission done, go on" (F8 task 7).
@export var hud: Hud
## Optional, the hub only: the people who give the missions (F8 task 8; F9 task 6 turned
## the doors into talks).
@export var hub_talks: HubTalks
## Optional: the chapter's credits (F11 task 3b); when they end, back to the title.
@export var credits: CreditsRoll
## Inside the chapter this level starts past its opening shots (F9: Carmenca, once the
## prologue has opened the story). Off for the prologue itself.
@export var skip_opening_in_chapter: bool = false

var _hosted: bool = false
var _offerings: Array[StringName] = []
var _saved_codex: Array[StringName] = []
var _saved_offerings: Array[StringName] = []


func _ready() -> void:
	# The last child: the codex, the rite and the player are ready by now.
	if codex != null:
		codex.restore(_saved_codex)
		if slice != null:
			slice.step_completed.connect(_on_step_completed)
	if rite != null:
		rite.restore_offerings(_saved_offerings)
		rite.offering_made.connect(_on_offering_made)
	_offerings.append_array(_saved_offerings)


## Called by the LevelHost before the level enters the tree, with what the game carries
## (F8 tasks 5–8): `state` (what `snapshot()` gave, to continue), `codex` and `offerings`
## (ids so far), `support` (SupportLedger) and `progress` (ChapterProgress). Any may be
## missing.
func prepare(game: Dictionary) -> void:
	var support := game.get("support", null) as SupportLedger
	if slice != null:
		slice.resume = (game.get("state", {}) as Dictionary).duplicate()
		slice.skip_opening = skip_opening_in_chapter
	if pause_menu != null and support != null:
		pause_menu.set_support.call_deferred(support)
	if support_allies != null:
		support_allies.support = support
	var progress := game.get("progress", null) as ChapterProgress
	if slice != null and progress != null:
		slice.chapter_flags = progress.level_flags()
		var mission: MissionData = progress.chapter.mission(progress.active())
		slice.title = mission.title if mission != null else &""
		slice.place = mission.place if mission != null else &""
	if support_allies != null:
		support_allies.progress = progress
	if hub_talks != null:
		hub_talks.progress = progress
	for crowd: SectorCrowd in crowds:
		crowd.support = support
		crowd.progress = progress
	_saved_codex = _names(game.get("codex", []) as Array)
	_saved_offerings = _names(game.get("offerings", []) as Array)


## Called by the LevelHost once the level is in the tree.
func host() -> void:
	if _hosted:
		return
	_hosted = true
	if pause_menu != null:
		pause_menu.set_hosted(true)
		pause_menu.restart_requested.connect(restart_requested.emit)
		pause_menu.title_requested.connect(title_requested.emit)
		pause_menu.hub_requested.connect(hub_requested.emit)
	if slice != null:
		slice.hosted = true
		slice.restart_requested.connect(restart_requested.emit)
		slice.slice_finished.connect(_on_slice_finished)
		slice.checkpoint_reached.connect(checkpoint_reached.emit)
		slice.continue_requested.connect(continue_requested.emit)
	if credits != null:
		credits.finished.connect(title_requested.emit)
	if hub_talks != null:
		hub_talks.mission_chosen.connect(mission_chosen.emit)
		hub_talks.start()
	if hud != null:
		hud.set_chapter_end(true)


func is_hosted() -> bool:
	return _hosted


## Puts the player at the layout marker `entry`, facing downhill; in the hub, facing
## whoever talks nearest (F10 task 3: back from a mission, the curaca who gave it). Empty:
## the level's own start.
func enter(entry: StringName) -> void:
	if entry == &"" or level == null:
		return
	var facing := Vector3(0.0, 0.0, 1.0)
	var face: StringName = (
		hub_talks.nearest_marker(level.marker_position(entry)) if hub_talks != null else &""
	)
	if face != &"":
		var to: Vector3 = level.marker_position(face) - level.marker_position(entry)
		var local: Vector3 = level.sector.global_basis.inverse() * Vector3(to.x, 0.0, to.z)
		if local.length() > 0.1:
			facing = local.normalized()
	level.place_player_at(entry, facing)


## In a mission played from the hub, the pause menu offers going back to it (F10 task 3).
func offer_hub_return() -> void:
	if pause_menu != null:
		pause_menu.set_hub_return(true)


## Where the level is, for the saved game: {step, flags, checkpoint}. Empty before the
## sequence starts.
func snapshot() -> Dictionary:
	if slice == null or slice.flow == null:
		return {}
	return {
		"step": slice.flow.index(),
		"flags": slice.flow.flags().map(func(f: StringName) -> String: return String(f)),
		"checkpoint": String(slice.flow.checkpoint()),
	}


## Shows a banner in the level (the Apoyo going up, F8 task 6). With `params`, the text is
## filled in with them (F9 task 6: which test mission, which ayllu) and shown by the HUD.
func announce(key: StringName, params: Dictionary = {}) -> void:
	if not params.is_empty() and hud != null:
		hud.show_notice(key, params)
	elif slice != null:
		slice.announce(key)


## Codex entries unlocked in the game so far (the saved ones and this level's).
func codex_ids() -> Array[StringName]:
	return codex.unlocked_ids() if codex != null else _saved_codex.duplicate()


## Huaca offerings made in the game so far.
func offerings() -> Array[StringName]:
	return _offerings.duplicate()


## The level's own flags: not the ones it was given by the chapter (F10 task 9).
func _on_slice_finished() -> void:
	var own: Array[StringName] = []
	for flag: StringName in slice.flow.flags():
		if not slice.chapter_flags.has(flag):
			own.append(flag)
	level_finished.emit(own)


func _on_step_completed(step: SliceStep) -> void:
	if step.codex_entry != &"":
		codex.unlock(step.codex_entry)


func _on_offering_made(marker: StringName) -> void:
	if not _offerings.has(marker):
		_offerings.append(marker)


static func _names(values: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for value: Variant in values:
		out.append(StringName(str(value)))
	return out
