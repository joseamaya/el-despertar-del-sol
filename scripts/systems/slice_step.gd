class_name SliceStep
extends Resource
## One step of the vertical slice (F4 task 2, GDD §14.1): reach a place, clear an
## encounter zone, wait a moment, hold a conversation (task 3), or do something at a
## marker and play a huaca rite there (task 4), or choose (task 6), or lead the people Cusi
## freed to a marker (ESCORT, F10 task 5), or play the vision at the spring (VISION, F11
## task 3b: see SpringVision). Steps run one after
## another; a step can depend on a flag set by an earlier one. See SliceFlow.

enum Act { OPENING, EXPLORATION, SUPPORT, COMBAT, ENDING }
enum Kind { REACH, ENCOUNTER, WAIT, DIALOGUE, INTERACT, RITE, CHOICE, DRILL, ESCORT, VISION }
## DRILL: what Vicaquirao asks the player to do (F4 task 12a; LOCK, F6 task 3: lock onto
## him). New values go last: the slice stores them as numbers.
enum Drill { BLOCK, PARRY, EVADE, HIT, LOCK }
## How `caption` shows (SliceCaption, F11): the band in the lower third, the line between
## black bars like a film, or on a black screen.
enum CaptionStyle { BAND, CINEMA, BLACK }

@export var act: Act = Act.OPENING
@export var kind: Kind = Kind.REACH
## REACH, INTERACT, RITE, ESCORT: the layout marker (Huaca, Family, Ending…).
@export var marker: StringName = &""
## REACH, INTERACT: how close counts as there, on the ground plane.
@export_range(0.5, 30.0, 0.5, "suffix:m") var radius: float = 4.0
## ENCOUNTER: the zone to clear (1-based, as Encounter1…).
@export_range(0, 10, 1) var zone: int = 0
## WAIT: how long. A placeholder for dialogue and scenes until their tasks land.
@export_range(0.0, 60.0, 0.5, "suffix:s") var seconds: float = 0.0
## INTERACT: the prompt shown when close (translation key).
@export var prompt: StringName = &""
## DIALOGUE: the conversation; the step ends with it.
@export var dialogue: DialogueScript
## DRILL: the exercise and how many times it has to be done.
@export var drill: Drill = Drill.BLOCK
@export_range(1, 10, 1) var count: int = 1
## CHOICE: the options; the one picked sets its flag.
@export var choice: DialogueChoice
## What the player has to do now, shown by the HUD (translation key; ENCOUNTER texts take
## {count}, the warriors left). Empty: no objective (conversations, the vision).
@export var objective: StringName = &""
## Marker the player and the camera turn to while the step lasts, the player held still
## (the ending looks at Cusco, F4 task 7). Empty: free camera.
@export var look_at: StringName = &""
## Camera pitch while looking (negative looks down).
@export_range(-1.2, 0.6, 0.01, "suffix:rad") var look_pitch: float = -0.06
## How much closer what they look at is brought (1: not at all).
@export_range(1.0, 3.0, 0.1) var look_zoom: float = 1.0
## Shown large on screen while the step lasts (translation key): the opening shots
## (F5, build 0.1.1). Empty: none.
@export var caption: StringName = &""
@export var caption_style: CaptionStyle = CaptionStyle.BAND
## Warriors of this zone (1-based) stand idle at their spawn points while the step lasts,
## so the opening can show the Chancas before the fight. 0: none.
@export_range(0, 10, 1) var stage_zone: int = 0
## Played when the step starts (the far pututus of the ending, F4 task 9).
@export var sound: AudioStream
## Respawn marker from the moment this step starts (empty: keep the previous one).
@export var checkpoint: StringName = &""

@export_group("Flags")
## The player may pass it by (the huaca): reaching the next required REACH step while
## this one waits for them skips it, without setting its flag.
@export var optional: bool = false
## Set when the step completes (e.g. the llamas freed).
@export var flag: StringName = &""
## Played only if this flag is set / only if it is not. Empty: no condition.
@export var only_if: StringName = &""
@export var unless: StringName = &""
## Shown as a banner when the step completes (translation key).
@export var notice: StringName = &""
## Codex entry unlocked when the step completes (F11 task 5: the mission's own entry, or
## the crystal at Susurpuquio). Empty: none.
@export var codex_entry: StringName = &""
## ENCOUNTER: shown as a banner when the zone calls its reinforcements (F4 task 12b).
@export var wave_notice: StringName = &""
