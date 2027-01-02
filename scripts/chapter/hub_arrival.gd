class_name HubArrival
extends Node
## Who speaks to Cusi the first time he reaches the hub waits for him at its entrance, and
## then walks to their own place (F15: their voices came with nobody in sight). Beside
## him stands one of those who will go with him on the missions (DECISIONS/0033), who says
## so at the end.

@export var talks: HubTalks
@export var level: SectorLevel
@export var player: PlayerController
@export var people: Array[SectorNpc] = []
## Where each of `people` waits (x, z of the layout).
@export var spots: PackedVector2Array = PackedVector2Array()
@export_range(0.5, 4.0, 0.1, "suffix:m/s") var walk_speed: float = 1.8

## Who goes with Cusi: of its groups, the first one coming speaks. Null: nobody does.
@export var escort: SupportAlliesTuning
## What each group of `escort` says, in the same order.
@export var escort_lines: Array[DialogueScript] = []
## It knows the chapter's Apoyo (LevelEntry).
@export var support_allies: SupportAllies
## The body of whoever speaks for them, hidden until then.
@export var companion: SectorNpc
@export var companion_spot: Vector2 = Vector2.ZERO


func _ready() -> void:
	assert(talks != null and level != null and player != null, "HubArrival: parts.")
	assert(people.size() == spots.size(), "HubArrival: a spot for each person.")
	if escort != null:
		assert(support_allies != null and companion != null, "HubArrival: the companion.")
		assert(escort_lines.size() == escort.groups.size(), "HubArrival: a line per group.")
		companion.visible = false
	talks.arrival_started.connect(_wait_for_cusi)
	talks.arrival_finished.connect(_go)


func _wait_for_cusi() -> void:
	_bring_companion()
	# After the people have been placed at their markers (SectorNpc, deferred).
	await get_tree().process_frame
	for i: int in people.size():
		people[i].global_position = level.to_global_point(spots[i])
		people[i].face_towards(player.global_position)
	if talks.arrival_last != null:
		companion.global_position = level.to_global_point(companion_spot)
		companion.face_towards(people[0].global_position)


func _go() -> void:
	for npc: SectorNpc in people:
		npc.walk_home(walk_speed)
	if talks.arrival_last != null:
		companion.walk_home(walk_speed)


## Dresses the companion as who goes with Cusi now, and gives him his line.
func _bring_companion() -> void:
	if escort == null:
		return
	for i: int in escort.groups.size():
		var group: SupportAllyGroup = escort.groups[i]
		if not group.comes(null, support_allies.support, support_allies.progress):
			continue
		var look: CharacterLook = group.look if group.look != null else escort.look
		CharacterOutfit.apply(companion.find_child("Model", false, false) as Node3D, look)
		companion.speaker = escort_lines[i].lines[0].speaker
		companion.visible = true
		talks.arrival_last = escort_lines[i]
		return
