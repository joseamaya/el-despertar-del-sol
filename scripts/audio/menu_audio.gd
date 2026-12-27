class_name MenuAudio
extends Node
## The music of the title menu and of the intro on black (F15): the same piece as the slice's,
## which takes over as this one fades out.

const SILENT_DB: float = -60.0

@export var tuning: SliceAudioTuning
@export var title: TitleMenu
## Optional: the music goes on while it plays.
@export var intro: IntroScreen

var _music: AudioStreamPlayer
var _wanted: bool = false
var _tween: Tween


func _ready() -> void:
	assert(tuning != null and title != null, "MenuAudio: tuning and title.")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music = AudioStreamPlayer.new()
	_music.name = "Music"
	_music.bus = &"Music"
	_music.volume_db = SILENT_DB
	if tuning.music != null:
		_music.stream = tuning.music.duplicate()
		if _music.stream is AudioStreamOggVorbis:
			(_music.stream as AudioStreamOggVorbis).loop = true
	add_child(_music)


func _process(_delta: float) -> void:
	var wanted: bool = title.is_showing() or (intro != null and intro.is_playing())
	if wanted == _wanted or _music.stream == null:
		return
	_wanted = wanted
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	if wanted:
		if not _music.playing:
			_music.play()
		_tween.tween_property(_music, ^"volume_db", tuning.music_db, tuning.music_fade_in)
	else:
		# As fast as the level's own comes in: it is the same piece, from its start.
		_tween.tween_property(_music, ^"volume_db", SILENT_DB, tuning.music_fade_in)
		_tween.tween_callback(_music.stop)


## Whether the music is on, or coming in.
func is_music_on() -> bool:
	return _wanted and _music.playing
