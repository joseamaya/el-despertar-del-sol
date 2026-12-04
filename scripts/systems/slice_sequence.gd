class_name SliceSequence
extends Resource
## The vertical slice as data (F4 task 2): its steps in order. One .tres per sector.

@export var steps: Array[SliceStep] = []
## Whether each act is announced with its banner (Carmenca's acts, F4: «Las terrazas», «El
## paso»…). The other levels show their mission's title once instead (F11 task 3c, P4):
## Carmenca's act names in them read as another place.
@export var act_banners: bool = false
