class_name LlamaPenTuning
extends Resource
## The family's llamas in their corral (F4 task 6): how many, their wool, and how they
## trot out once freed.

@export_range(1, 6, 1) var count: int = 3
## Llamas stand within this share of the corral radius.
@export_range(0.1, 0.9, 0.05) var spread: float = 0.5
@export
var wool: Array[Color] = [Color(0.74, 0.7, 0.63), Color(0.43, 0.32, 0.23), Color(0.29, 0.23, 0.19)]
## The other colour of a pied coat, and how much of it each animal has (F15, KitLlama).
@export var patch_color: Color = Color(0.8, 0.75, 0.66)
@export var patches: Array[float] = [0.0, 0.42, 0.0]
@export var dark: Color = Color(0.2, 0.16, 0.13)
## Once freed they leave through the opening (+Z) and stop this far from the corral.
@export_range(2.0, 40.0, 0.5, "suffix:m") var trot_distance: float = 7.0
@export_range(0.5, 15.0, 0.5, "suffix:s") var trot_time: float = 4.0
## Up-and-down of the trot.
@export_range(0.0, 0.3, 0.01, "suffix:m") var bob: float = 0.06
@export var seed: int = 5
