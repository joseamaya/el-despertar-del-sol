class_name BodyShape
extends Resource
## Build of a character on the shared UAL1 mannequin (F12 task 5, style guide §4): how much
## wider and deeper its trunk is. Applied by TrunkShaper after the animation, so the body,
## the clothes and the head, all skinned to the same skeleton, widen together.

## Width (side to side) added by each spine bone: Spine, Chest and UpperChest, compounded.
@export_range(0.8, 1.2, 0.01) var width: float = 1.0
## Depth (front to back) added by each spine bone, compounded.
@export_range(0.8, 1.2, 0.01) var depth: float = 1.0
