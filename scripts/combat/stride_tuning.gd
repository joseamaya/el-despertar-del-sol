class_name StrideTuning
extends Resource
## How a warrior's feet hold the ground while he fights (F15, StridePose and FootPlant):
## before, he circled and backed off with the legs of someone walking ahead, and floated.

@export_group("Turn")
## Past this angle between where he faces and where he goes, he walks backwards.
@export_range(90.0, 170.0, 1.0, "suffix:°") var backwards_from: float = 110.0
## Slack before changing his mind, so he does not flicker at the edge.
@export_range(0.0, 40.0, 1.0, "suffix:°") var backwards_slack: float = 14.0
## Share of the turn of the hips that the trunk goes along with; the head never does.
@export_range(0.0, 1.0, 0.05) var trunk_share: float = 0.3
@export_range(1.0, 40.0, 0.5) var turn_sharpness: float = 10.0
## Slower than this he is standing: his legs come back to the front.
@export_range(0.0, 2.0, 0.05, "suffix:m/s") var standing_speed: float = 0.25

@export_group("Feet")
## The jog clip leaps; played at a warrior's pace he hung in the air. How high (m) both feet
## may be off the ground at once, and what share of the rest is taken off his whole body.
@export_range(0.0, 0.3, 0.005, "suffix:m") var leap: float = 0.015
@export_range(0.0, 1.0, 0.05) var leap_cut: float = 0.85
## A foot this close to the lowest it goes is on the ground, and stays where it is.
@export_range(0.0, 0.2, 0.005, "suffix:m") var contact_height: float = 0.035
## A foot left farther than this from where the body wants it takes a step there.
@export_range(0.05, 0.8, 0.01, "suffix:m") var reach: float = 0.3
@export_range(0.05, 0.6, 0.01, "suffix:s") var step_time: float = 0.16
@export_range(0.0, 0.4, 0.01, "suffix:m") var step_lift: float = 0.09
@export_range(1.0, 60.0, 0.5) var hold_sharpness: float = 22.0
