class_name DialogueShotTuning
extends Resource
## How a conversation is filmed (F15): where the camera stands to see the face of whoever
## speaks. Proposals to tune by playing.

## From the speaker's head to the camera. Nearer than ~2.5 m the models start to fade
## (near_camera.gdshaderinc).
@export_range(1.0, 5.0, 0.05, "suffix:m") var distance: float = 2.9
## How far to the side of the line between the two the camera stands. Too little and the
## one listening covers the speaker.
@export_range(10.0, 80.0, 1.0, "suffix:°") var side_deg: float = 26.0
## A soft light beside the camera, so a face against the sun is not a dark shape (0: none).
@export_range(0.0, 3.0, 0.05) var fill_light: float = 1.2
@export var fill_color: Color = Color(1.0, 0.93, 0.84)
@export_range(15.0, 70.0, 1.0, "suffix:°") var fov: float = 25.0
## How soft what is behind the speaker looks (0: sharp). Only while someone speaks: it costs
## about 4 ms on the reference GPU (docs/auditoria-visual.md).
@export_range(0.0, 0.3, 0.01) var blur: float = 0.0
## Where it starts to soften, behind the speaker's head, and how gradually.
@export_range(0.2, 10.0, 0.1, "suffix:m") var blur_from: float = 1.2
@export_range(0.5, 30.0, 0.5, "suffix:m") var blur_over: float = 9.0
## The camera's height over the speaker's head.
@export_range(-0.5, 0.5, 0.01, "suffix:m") var height: float = 0.0
## The shot is centred this far under the head: the dialogue box covers the bottom.
@export_range(0.0, 0.6, 0.01, "suffix:m") var below_head: float = 0.17
## Room left before the speaker's face, towards the one listening.
@export_range(0.0, 0.8, 0.01, "suffix:m") var lead_room: float = 0.2
## How fast the shot goes after a head that moves (a prisoner getting up). Low: the
## breathing of someone standing hardly moves it.
@export_range(0.0, 20.0, 0.1) var follow_sharpness: float = 2.5
## A step that looks at a place (SliceStep.look_at) this far from everyone who talks shows
## that place, not the faces.
@export_range(0.0, 20.0, 0.5, "suffix:m") var look_at_reach: float = 4.0
