class_name WeaponLook
extends Resource
## How a weapon looks (F13 task 10): its model, made in Blender by script, and the colour of
## each of the model's materials. Only what is seen: reach and damage are in the hitbox and
## the AttackData.

## The .glb, lying along +X from the hand's grip (the shield faces +Z).
@export var model: PackedScene
## Material name in the .glb → its colour.
@export var colors: Dictionary[StringName, Color] = {}
## Its materials show their relief (weapon.gdshader), by their names in MADE_OF. Off: plain
## colours.
@export var relief: bool = false
## Metres along the weapon between which fire browns its wood, up to the colour of its
## `wood_charred`. Both 0: none.
@export var fired: Vector2 = Vector2.ZERO
@export_range(0.0, 1.0, 0.05) var roughness: float = 0.8
