class_name GarmentLook
extends Resource
## Colours of skinned clothes modelled in Blender by script (F12 task 3, DECISIONS/0020):
## each material of the clothes' .glb is a key here. The colours live in this .tres, not in
## the file, so one set of clothes can be dyed per character or per faction.

## Material name in the .glb → its colour.
@export var colors: Dictionary[StringName, Color] = {}
## The skin's tone.
@export var skin: Color = Color(0.55, 0.38, 0.27)
## The skin's detail (tools/textures/build_people.py): by age and sex.
@export var skin_texture: Texture2D = preload("res://assets/characters/people/skin_man.png")
## The character's build (trunk width and depth); none keeps the mannequin's.
@export var body: BodyShape
