class_name HubOffering
extends Node
## The war stone in the hub's square as a huaca (F11 task 4, `F11-diseno-susurpuquio.md` §6):
## near it Cusi can leave an offering, once in the whole game; the rite plays with its own
## vision (the Chancas' spearmen) and unlocks its codex entry.

const ACTION_INTERACT: StringName = &"interact"

@export var level: SectorLevel
@export var player: PlayerController
@export var prompt: InteractionPrompt
@export var rite: HuacaRite
## Layout point where Cusi stands to make the offering.
@export var marker: StringName = &"PiedraGuerra"
## The prompt (translation key).
@export var prompt_key: StringName = &"PROMPT_WAR_STONE"
@export_range(0.5, 10.0, 0.5, "suffix:m") var radius: float = 2.5

var _near: bool = false


func _ready() -> void:
	assert(level != null and player != null and prompt != null and rite != null, "HubOffering.")


func _physics_process(_delta: float) -> void:
	var near: bool = can_offer() and _distance() <= radius
	if near == _near:
		return
	_near = near
	if near:
		prompt.show_text(tr(prompt_key))
	else:
		prompt.hide_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if _near and event.is_action_pressed(ACTION_INTERACT):
		get_viewport().set_input_as_handled()
		offer()


## Whether an offering can be made now: not made yet, no rite playing, Cusi free.
func can_offer() -> bool:
	return not rite.is_playing() and not rite.offered(marker) and not player.is_held()


## Makes the offering (the player's button; tests). False if it cannot be made now.
func offer() -> bool:
	if not can_offer():
		return false
	_near = false
	prompt.hide_prompt()
	rite.perform(marker)
	return true


func _distance() -> float:
	var to: Vector3 = level.marker_position(marker) - player.global_position
	return Vector2(to.x, to.z).length()
