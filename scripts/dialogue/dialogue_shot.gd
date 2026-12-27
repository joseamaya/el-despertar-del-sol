class_name DialogueShot
extends RefCounted
## Where the camera stands to film someone who speaks (F15). Pure.


## The places to try, the best first: to one side of the line between the two heads, to
## the other, and further out on each.
static func places(
	speaker: Vector3, listener: Vector3, tuning: DialogueShotTuning
) -> PackedVector3Array:
	var to: Vector3 = listener - speaker
	to.y = 0.0
	var ahead: Vector3 = to.normalized() if to.length_squared() > 0.0001 else Vector3.BACK
	var out := PackedVector3Array()
	for share: float in [-1.0, 1.0, -1.7, 1.7]:
		var way: Vector3 = ahead.rotated(Vector3.UP, deg_to_rad(tuning.side_deg * share))
		out.append(speaker + way * tuning.distance + Vector3.UP * tuning.height)
	return out


## The camera at `eye`, with the speaker's face high in the picture and room before it.
static func aim(
	eye: Vector3, speaker: Vector3, listener: Vector3, tuning: DialogueShotTuning
) -> Transform3D:
	var to: Vector3 = listener - speaker
	to.y = 0.0
	var look: Vector3 = speaker + Vector3.DOWN * tuning.below_head
	look += to.normalized() * tuning.lead_room
	return Transform3D(Basis.IDENTITY, eye).looking_at(look)
