extends Node
## Global background music. Call MusicManager.change_music(preload("res://Audio/song.mp3"))
## from any script. Fade duration is in seconds for each half of the transition.

var _player: AudioStreamPlayer
var _transition: Tween
var _requested_track: AudioStream


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.name = "MusicPlayer"
	_player.volume_linear = 0.0
	add_child(_player)
	_player.finished.connect(_on_track_finished)


## Plays a one-shot sound independently of music and other effects.
## The temporary player frees itself when playback finishes, even across scene changes.
func play_sound_effect(sound: AudioStream, volume_db: float = 0.0) -> void:
	if sound == null:
		return

	# Effects must finish even if the imported audio is configured to loop.
	var effect_stream := sound.duplicate() as AudioStream
	if effect_stream is AudioStreamMP3 or effect_stream is AudioStreamOggVorbis:
		effect_stream.loop = false
	elif effect_stream is AudioStreamWAV:
		effect_stream.loop_mode = AudioStreamWAV.LOOP_DISABLED

	var effect_player := AudioStreamPlayer.new()
	effect_player.name = "SoundEffectPlayer"
	effect_player.stream = effect_stream
	effect_player.volume_db = volume_db
	add_child(effect_player)
	effect_player.finished.connect(effect_player.queue_free, CONNECT_ONE_SHOT)
	effect_player.play()


## Passing null fades the music to silence. Requesting the same track keeps its position.
## A new request during a transition replaces the previous request without a volume jump.
func change_music(track: AudioStream, fade_duration: float = 1.0) -> void:
	if track == _requested_track:
		return
	_requested_track = track
	if _transition != null:
		_transition.kill()

	var duration := maxf(fade_duration, 0.0)
	if is_zero_approx(duration):
		_start_track(track)
		if track != null:
			_player.volume_linear = 1.0
		return

	_transition = create_tween()
	_transition.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	if _player.playing:
		_transition.tween_property(_player, "volume_linear", 0.0, duration)
	_transition.tween_callback(_start_track.bind(track))
	if track != null:
		_transition.tween_property(_player, "volume_linear", 1.0, duration)


func _start_track(track: AudioStream) -> void:
	_player.stop()
	_player.stream = null
	_player.volume_linear = 0.0
	if track == null:
		return

	# Duplicate so forcing music to loop doesn't change the resource for other players.
	var looping_track := track.duplicate() as AudioStream
	if looping_track is AudioStreamMP3 or looping_track is AudioStreamOggVorbis:
		looping_track.loop = true
		looping_track.loop_offset = 0.0
	elif looping_track is AudioStreamWAV:
		looping_track.loop_mode = AudioStreamWAV.LOOP_FORWARD
		looping_track.loop_begin = 0
		looping_track.loop_end = int(round(looping_track.get_length() * looping_track.mix_rate))
	_player.stream = looping_track
	_player.play()


func _on_track_finished() -> void:
	# Fallback for stream types without a built-in loop property.
	if _player.stream != null:
		_player.play()
