class_name HubArrival
extends Node
## Who speaks to Cusi the first time he reaches the hub waits for him at its entrance, and
## then walks to their own place (F15: their voices came with nobody in sight).

@export var talks: HubTalks
@export var level: SectorLevel
@export var player: PlayerController
@export var people: Array[SectorNpc] = []
## Where each of `people` waits (x, z of the layout).
@export var spots: PackedVector2Array = PackedVector2Array()
@export_range(0.5, 4.0, 0.1, "suffix:m/s") var walk_speed: float = 1.8


func _ready() -> void:
	assert(talks != null and level != null and player != null, "HubArrival: parts.")
	assert(people.size() == spots.size(), "HubArrival: a spot for each person.")
	talks.arrival_started.connect(_wait_for_cusi)
	talks.arrival_finished.connect(_go)


func _wait_for_cusi() -> void:
	# After the people have been placed at their markers (SectorNpc, deferred).
	await get_tree().process_frame
	for i: int in people.size():
		people[i].global_position = level.to_global_point(spots[i])
		people[i].face_towards(player.global_position)


func _go() -> void:
	for npc: SectorNpc in people:
		npc.walk_home(walk_speed)
