class_name LocomotionAnimMath
extends RefCounted
## Pure helpers mapping ground speed to locomotion blend and playback rate.
## The blend space places each clip at its natural cycle speed, so blending at the
## actual speed keeps the feet planted between walk, jog and sprint.


## Blend position for the speed-based BlendSpace1D: the speed itself, clamped to the
## range the clips cover.
static func blend_position(speed: float, tuning: PlayerAnimationTuning) -> float:
	if tuning.match_stride:
		return gait(speed, tuning)
	return clampf(speed, 0.0, tuning.sprint_cycle_speed)


## The natural speed of the gait for `speed`: standing blends into the walk, and from there
## each clip is played whole.
static func gait(speed: float, tuning: PlayerAnimationTuning) -> float:
	if speed < tuning.walk_cycle_speed:
		return maxf(speed, 0.0)
	if speed < tuning.jog_from:
		return tuning.walk_cycle_speed
	return tuning.jog_cycle_speed if speed < tuning.sprint_from else tuning.sprint_cycle_speed


## Playback rate: 1 inside the clips' range, faster above the sprint cycle (capped). With
## `match_stride`, what makes the gait being played (`blend`) cover the ground at `speed`.
static func time_scale(speed: float, tuning: PlayerAnimationTuning, blend: float = 0.0) -> float:
	if tuning.match_stride:
		return (
			clampf(speed / maxf(blend, tuning.walk_cycle_speed), 0.5, 2.2) if speed > 0.05 else 1.0
		)
	if speed <= tuning.sprint_cycle_speed:
		return 1.0
	return minf(speed / tuning.sprint_cycle_speed, tuning.max_time_scale)


## Frame-rate independent exponential approach of `current` toward `target`.
static func smooth(current: float, target: float, sharpness: float, delta: float) -> float:
	return lerpf(current, target, 1.0 - exp(-sharpness * delta))
