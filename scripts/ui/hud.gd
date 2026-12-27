class_name Hud
extends CanvasLayer
## Combat HUD (GDD §12.1): player health and stamina, the locked target's posture and
## health with a reticle on it, the defeat/victory messages and, in the slice, a banner
## with each act, its notices and the end (F4 tasks 2 and 6). Hides out of combat.
## Every visible text goes through tr() (GDD §12.5).

const FADE_SPEED: float = 2.0
const HIDE_DELAY: float = 3.0
## How long an act banner stays up.
const BANNER_TIME: float = 3.0
## A dodge refused for stamina makes the bar blink this colour, this many times, this
## fast (F6 task 7: half the dropped dodges were for stamina, with no warning).
const STAMINA_WARN_COLOR: Color = Color(1.0, 0.25, 0.2)
const STAMINA_WARN_BLINKS: int = 3
const STAMINA_WARN_BLINK_TIME: float = 0.08
## How long a new objective stays up out of combat (in combat it stays).
const OBJECTIVE_TIME: float = 7.0
## The tocapu beside the player's bars: as tall as both (see hud.tscn), and its gap.
const CAP_SIDE: float = 38.0
const CAP_GAP: float = 10.0
## Banner text of each SliceStep.Act, in order.
const ACT_KEYS: Array[StringName] = [
	&"SLICE_ACT_OPENING",
	&"SLICE_ACT_EXPLORATION",
	&"SLICE_ACT_SUPPORT",
	&"SLICE_ACT_COMBAT",
	&"SLICE_ACT_ENDING",
]

@export var health: HealthComponent
@export var stamina: StaminaComponent
@export var lock_on: LockOnController
@export var camera: Camera3D
## Optional: combat state and end-of-encounter messages.
@export var arena: ArenaController
## Optional: the slice's acts and its end.
@export var slice: SliceDirector
## Optional: the playthrough summary shown at the end (F5 task 3).
@export var summary: SessionSummary
## Optional: warns on the stamina bar when a dodge is refused for stamina (F6 task 7).
@export var defense: DefenseComponent

@export_group("Nodos")
@export var root: Control
@export var health_bar: ProgressBar
@export var stamina_bar: ProgressBar
@export var target_panel: Control
@export var target_posture_bar: ProgressBar
@export var target_health_bar: ProgressBar
@export var reticle: Control
@export var message_panel: Control
@export var message_label: Label
@export var hint_label: Label
## Off where the level ends with something else on screen (F11 task 3b: the chapter's
## credits): no end panel.
@export var end_screen: bool = true

## Stamina warnings shown so far (for tests).
var stamina_warnings: int = 0
var _calm_time: float = 0.0
## The current objective of the slice (GDD §12.1, F4 task 6), built here: shown for a
## while when it changes and all through a fight, with the warriors left.
var _objective_panel: PanelContainer
var _objective: Label
var _objective_step: SliceStep
var _objective_left: float = 0.0
## An objective set from outside the slice (the hub's, F9 task 6). Empty: none.
var _objective_text: String = ""
## Seconds left for the act banner; 0 when no banner is up.
var _banner_left: float = 0.0
## Whether the level's title has had its moment (F11 task 3c).
var _titled: bool = false
var _warn_tween: Tween
## Inside the chapter (F8 task 7; set by LevelEntry): the end screen says the mission is
## done and asks to go on, instead of the slice's ending, time and survey summary.
var _chapter_end: bool = false
var _ended: bool = false
## Notices waiting for the one on screen to go (F10 task 3: they no longer replace each
## other), as [key, params].
var _notices: Array[Array] = []


func _ready() -> void:
	assert(health != null and stamina != null and root != null, "Hud needs its parts.")
	message_panel.visible = false
	target_panel.visible = false
	_build_objective()
	_dress_bars()
	reticle.visible = false
	if arena != null:
		arena.player_defeated.connect(_show_message.bind(&"HUD_DEFEAT"))
		arena.encounter_won.connect(_show_message.bind(&"HUD_VICTORY"))
		arena.encounter_started.connect(_hide_message)
	if slice != null:
		slice.act_changed.connect(_show_banner)
		slice.slice_finished.connect(_show_end)
		slice.notice_shown.connect(show_notice)
		slice.step_started.connect(_on_step_started)
	if summary != null:
		summary.summary_copied.connect(_show_end.bind(true))
	if defense != null:
		defense.dodge_refused.connect(_on_dodge_refused)


func _process(delta: float) -> void:
	health_bar.max_value = health.get_maximum()
	health_bar.value = health.current
	stamina_bar.max_value = stamina.get_maximum()
	stamina_bar.value = stamina.current
	_update_target()
	_update_objective(delta)
	_update_fade(delta)
	if _banner_left > 0.0:
		_banner_left -= delta
		if _banner_left <= 0.0:
			_hide_message()
	elif not _notices.is_empty() and not message_panel.visible and not _ended:
		var next: Array = _notices.pop_front()
		show_notice(next[0] as StringName, next[1] as Dictionary)


func is_shown() -> bool:
	return root.modulate.a > 0.5


func _update_target() -> void:
	var target: LockOnTarget = lock_on.get_target() if lock_on != null else null
	var has_target: bool = (
		target != null
		and is_instance_valid(target)
		and (target.health == null or not target.health.is_dead())
	)
	target_panel.visible = has_target and target.posture != null
	if target_panel.visible:
		target_posture_bar.max_value = target.posture.get_maximum()
		target_posture_bar.value = target.posture.current
		if target.health != null:
			target_health_bar.max_value = target.health.get_maximum()
			target_health_bar.value = target.health.current
	reticle.visible = false
	if has_target and camera != null:
		var point: Vector3 = target.get_aim_point()
		if not camera.is_position_behind(point):
			reticle.position = camera.unproject_position(point)
			reticle.visible = true


## A stone frame on each bar and one tocapu beside the player's (F12 task 8).
func _dress_bars() -> void:
	for bar: Control in [health_bar, stamina_bar, target_posture_bar, target_health_bar]:
		TocapuParts.frame(bar)
	TocapuParts.cap(health_bar, CAP_SIDE, CAP_GAP)


func is_showing_objective() -> bool:
	return _objective_panel.visible


func objective_text() -> String:
	return _objective.text


func _build_objective() -> void:
	_objective_panel = PanelContainer.new()
	_objective_panel.name = "Objective"
	_objective_panel.offset_left = 32.0
	_objective_panel.offset_top = 28.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.06, 0.05, 0.72)
	style.set_corner_radius_all(4)
	style.content_margin_left = 16.0
	style.content_margin_right = 16.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 8.0
	_objective_panel.add_theme_stylebox_override(&"panel", style)
	_objective = Label.new()
	_objective.add_theme_font_size_override(&"font_size", 26)
	_objective.add_theme_color_override(&"font_color", Color(0.98, 0.9, 0.7))
	_objective_panel.add_child(_objective)
	_objective_panel.visible = false
	add_child(_objective_panel)


## Shows an objective that is not a slice step (the hub's, F9 task 6) for a while, as a
## new step's would be. Empty hides it.
func show_objective(text: String) -> void:
	_objective_text = text
	_objective_left = OBJECTIVE_TIME if text != "" else 0.0


func _on_step_started(step: SliceStep) -> void:
	_objective_step = step if step.objective != &"" else null
	_objective_left = OBJECTIVE_TIME


func _update_objective(delta: float) -> void:
	_objective_left = maxf(0.0, _objective_left - delta)
	if _objective_step == null and _objective_text != "":
		_objective_panel.visible = _objective_left > 0.0
		_objective.text = _objective_text
		return
	var step: SliceStep = _objective_step
	var fighting: bool = (
		step != null
		and (
			step.kind == SliceStep.Kind.DRILL
			or (step.kind == SliceStep.Kind.ENCOUNTER and arena != null and arena.is_zone_engaged())
		)
	)
	_objective_panel.visible = step != null and (_objective_left > 0.0 or fighting)
	if _objective_panel.visible:
		var count: int = slice.objective_count() if slice != null else 0
		_objective.text = tr(step.objective).format({"count": count})


func _update_fade(delta: float) -> void:
	var busy: bool = (
		(arena != null and arena.is_in_combat())
		or health.current < health.get_maximum()
		or stamina.current < stamina.get_maximum()
		or (lock_on != null and lock_on.is_locked())
		or message_panel.visible
	)
	_calm_time = 0.0 if busy else _calm_time + delta
	var target_alpha: float = 1.0 if _calm_time < HIDE_DELAY else 0.0
	root.modulate.a = move_toward(root.modulate.a, target_alpha, FADE_SPEED * delta)


func _on_dodge_refused(reason: StringName) -> void:
	if reason == &"stamina":
		warn_stamina()


## Blinks the stamina bar: the dodge did not happen for lack of stamina.
func warn_stamina() -> void:
	stamina_warnings += 1
	root.modulate.a = 1.0
	_calm_time = 0.0
	if _warn_tween != null:
		_warn_tween.kill()
	_warn_tween = create_tween()
	for i: int in STAMINA_WARN_BLINKS:
		_warn_tween.tween_property(
			stamina_bar, ^"modulate", STAMINA_WARN_COLOR, STAMINA_WARN_BLINK_TIME
		)
		_warn_tween.tween_property(stamina_bar, ^"modulate", Color.WHITE, STAMINA_WARN_BLINK_TIME)


func _show_message(key: StringName) -> void:
	_banner_left = 0.0
	message_label.text = tr(key)
	hint_label.text = tr(&"HUD_RETRY")
	message_panel.visible = true


func _hide_message() -> void:
	_banner_left = 0.0
	message_panel.visible = false


## Carmenca names each act; the other levels show their mission's title once, as the
## level starts (F11 task 3c, P4), and nothing outside the chapter. A step that opens its
## act with a caption in the middle of the screen (CINEMA, BLACK) is its own title: a
## banner would show over it (the developer's review of "Al día siguiente, en Carmenca").
func _show_banner(act: SliceStep.Act) -> void:
	var step: SliceStep = slice.flow.current() if slice.flow != null else null
	var covered: bool = (
		step != null and step.caption != &"" and step.caption_style != SliceStep.CaptionStyle.BAND
	)
	if slice.sequence.act_banners:
		if not covered:
			show_notice(ACT_KEYS[act])
		return
	var first: bool = not _titled
	_titled = true
	if first and not covered and slice.title != &"":
		show_notice(slice.title)
		if slice.place != &"" and message_label.text == tr(slice.title):
			hint_label.text = tr(slice.place)


## Inside the chapter, the end screen announces the mission done and "go on" (F8 task 7).
func set_chapter_end(enabled: bool) -> void:
	_chapter_end = enabled


## A slice notice (F4 task 6), shown like an act banner. Once the level is over (the
## Apoyo won, F8 task 6) it is added to the end screen instead of replacing it. `params`
## fill in the text (F9 task 6). One that comes while another is on screen waits its turn
## (F10 task 3).
func show_notice(key: StringName, params: Dictionary = {}) -> void:
	var text: String = tr(key).format(params)
	if _ended:
		hint_label.text = "%s\n\n%s" % [text, hint_label.text]
		return
	if _banner_left > 0.0:
		_notices.append([key, params])
		return
	message_label.text = text
	hint_label.text = ""
	message_panel.visible = true
	_banner_left = BANNER_TIME


func _show_end(copied: bool = false) -> void:
	_banner_left = 0.0
	_ended = true
	if not end_screen:
		message_panel.visible = false
		return
	if _chapter_end:
		message_label.text = tr(&"MISSION_DONE")
		# The conch's licence asks for its credit: it is in the chapter's own (CreditsRoll).
		hint_label.text = tr(&"MISSION_GO_ON")
		message_panel.visible = true
		return
	message_label.text = tr(&"SLICE_THE_END")
	# Credits that a licence asks for (docs/ASSET_SOURCES.md: the CC BY conch).
	var seconds: int = roundi(slice.play_time)
	var time: String = tr(&"SLICE_TIME").format({"min": floori(seconds / 60.0), "s": seconds % 60})
	var text: String = "%s\n%s" % [time, tr(&"SLICE_PLAY_AGAIN")]
	if summary != null:
		var copy_hint: StringName = &"SUMMARY_COPIED" if copied else &"SUMMARY_COPY"
		text += "\n\n%s\n%s" % [summary.text(), tr(copy_hint)]
	hint_label.text = "%s\n\n%s" % [text, tr(&"CREDITS_CONCH")]
	message_panel.visible = true
