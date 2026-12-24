class_name PlaceSoundTuning
extends Resource
## What a place sounds like (F15 task 9): stronger or weaker wind, running water, burning
## hearths, birds now and then, insects at night. One .tres per level; whatever has no
## stream stays silent. SliceAudio keeps the music, the calls and its faint wind.

@export_group("Wind")
@export var wind: AudioStream
@export_range(-60.0, 12.0, 0.5, "suffix:dB") var wind_db: float = 0.0
## Slower and deeper than the recording, so its loop does not match SliceAudio's.
@export_range(0.5, 1.5, 0.01) var wind_pitch: float = 0.86

@export_group("Night")
## Insects, all around and all the time.
@export var insects: AudioStream
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var insects_db: float = -20.0

@export_group("Water")
@export var water: AudioStream
## The streams of the layout.
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var stream_db: float = -4.0
## Its irrigation channel, and the pools on `pools`.
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var channel_db: float = -14.0
## Layout markers where water stands or springs.
@export var pools: Array[StringName] = []
## Heard at full volume this close, and not at all beyond the range.
@export_range(0.5, 20.0, 0.5, "suffix:m") var water_near: float = 5.0
@export_range(5.0, 120.0, 1.0, "suffix:m") var water_range: float = 45.0

@export_group("Fire")
@export var fire: AudioStream
@export_range(-60.0, 6.0, 0.5, "suffix:dB") var fire_db: float = 4.0
@export_range(0.5, 20.0, 0.5, "suffix:m") var fire_near: float = 2.0
@export_range(2.0, 60.0, 1.0, "suffix:m") var fire_range: float = 16.0

@export_group("Birds")
@export var birds: Array[BirdVoice] = []
## Seconds of silence between one call and the next.
@export_range(1.0, 120.0, 0.5, "suffix:s") var bird_gap_min: float = 7.0
@export_range(1.0, 120.0, 0.5, "suffix:s") var bird_gap_max: float = 18.0
## How far from the player they sing.
@export_range(2.0, 80.0, 1.0, "suffix:m") var bird_distance_min: float = 12.0
@export_range(2.0, 80.0, 1.0, "suffix:m") var bird_distance_max: float = 30.0
## Seconds they stay quiet after a fight.
@export_range(0.0, 60.0, 1.0, "suffix:s") var bird_calm: float = 8.0
