extends Node
## Áudio placeholder e controle de volumes.
##
## Tenta carregar arquivos em res://assets/audio/music|sfx/{nome}.ogg|wav.
## Se não existirem, gera tons procedurais simples. Nunca bloqueia o jogo por
## falta de arquivo.

const SAMPLE_RATE := 22050
const SFX_POOL_SIZE := 12
const MUSIC_MIX_DB := -8.0
const SFX_MIX_DB := 4.0
const SFX_MIN_GAP_MS := {
	"drone_shot": 90,
	"explosion_small": 90,
}
const SFX_BUS := "SFX"
const MUSIC_BUS := "Music"

var _sfx_streams: Dictionary = {}
var _recorded_streams: Dictionary = {}
var _last_sfx_at: Dictionary = {}
var _music_streams: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
## Canal só para sons importantes (chegada do boss, morte do jogador):
## os tiros não o reaproveitam, então o som toca até o fim.
var _priority_player: AudioStreamPlayer
var _sfx_index := 0
var _current_music := ""
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.seed = 20261213
	_ensure_buses()
	_create_players()
	_generate_placeholders()
	_preload_sfx()
	_apply_saved_volumes()
	if SaveData != null:
		SaveData.volumes_changed.connect(_apply_saved_volumes)


func _preload_sfx() -> void:
	var directory := DirAccess.open("res://assets/audio/sfx")
	if directory == null:
		return
	for file_name in directory.get_files():
		if file_name.get_extension().to_lower() in ["wav", "ogg", "mp3"]:
			var name := file_name.get_basename()
			_recorded_streams[name] = _external_stream("sfx", name)


func _ensure_buses() -> void:
	for bus_name in [MUSIC_BUS, SFX_BUS]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var index := AudioServer.bus_count - 1
			AudioServer.set_bus_name(index, bus_name)
			AudioServer.set_bus_send(index, "Master")


func _create_players() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = MUSIC_MIX_DB
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_music_player)

	for index in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer%d" % index
		player.bus = SFX_BUS
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_sfx_players.append(player)

	_priority_player = AudioStreamPlayer.new()
	_priority_player.name = "PrioritySfxPlayer"
	_priority_player.bus = SFX_BUS
	_priority_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_priority_player)


func _apply_saved_volumes() -> void:
	if SaveData == null:
		return
	set_bus_volume("master", SaveData.get_volume("master"), false)
	set_bus_volume("music", SaveData.get_volume("music"), false)
	set_bus_volume("sfx", SaveData.get_volume("sfx"), false)


func set_bus_volume(key: String, value: float, persist: bool = true) -> void:
	var bus_name := _bus_for_key(key)
	if bus_name.is_empty():
		return
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var safe := clampf(value, 0.0, 1.0)
	AudioServer.set_bus_mute(index, safe <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(safe, 0.001)))
	if persist and SaveData != null:
		SaveData.set_volume(key, safe)


func get_bus_volume(key: String) -> float:
	var bus_name := _bus_for_key(key)
	if bus_name.is_empty():
		return 1.0
	if SaveData != null:
		return SaveData.get_volume(key)
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return 1.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


func play_sfx(sfx_name: String, volume_db: float = -6.0, pitch_jitter: float = 0.06) -> void:
	var gap := int(SFX_MIN_GAP_MS.get(sfx_name, 0))
	var now := Time.get_ticks_msec()
	if now - int(_last_sfx_at.get(sfx_name, -gap)) < gap:
		return
	var stream := _get_sfx_stream(sfx_name)
	if stream == null or _sfx_players.is_empty():
		return
	if gap > 0:
		_last_sfx_at[sfx_name] = now
	var player := _sfx_players[_sfx_index % _sfx_players.size()]
	_sfx_index += 1
	player.stream = stream
	player.volume_db = volume_db + SFX_MIX_DB
	player.pitch_scale = 1.0 + _rng.randf_range(-pitch_jitter, pitch_jitter)
	player.play()


## Toca no canal reservado, sem ser cortado pelos sons frequentes.
func play_sfx_priority(sfx_name: String, volume_db: float = -6.0) -> void:
	var stream := _get_sfx_stream(sfx_name)
	if stream == null or _priority_player == null:
		return
	_priority_player.stream = stream
	_priority_player.volume_db = volume_db + SFX_MIX_DB
	_priority_player.pitch_scale = 1.0
	_priority_player.play()


## Usado por armas cujo som precisa parar junto com o disparo.
func create_sfx_player(sfx_name: String, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = SFX_BUS
	player.volume_db = volume_db + SFX_MIX_DB
	player.stream = _get_sfx_stream(sfx_name)
	return player


func _get_sfx_stream(sfx_name: String) -> AudioStream:
	if not _recorded_streams.has(sfx_name):
		_recorded_streams[sfx_name] = _external_stream("sfx", sfx_name)
	var recording := _recorded_streams[sfx_name] as AudioStream
	return recording if recording != null else _sfx_streams.get(sfx_name) as AudioStream


func play_music(track_name: String) -> void:
	if track_name == _current_music and _music_player.playing:
		return
	var stream := _external_stream("music", track_name)
	if stream == null:
		stream = _music_streams.get(track_name) as AudioStream
	if stream == null:
		return
	if stream is AudioStreamMP3:
		stream = stream.duplicate()
		stream.loop = true
	_current_music = track_name
	_music_player.stream = stream
	_music_player.play()


func stop_music() -> void:
	_current_music = ""
	_music_player.stop()


func get_current_music() -> String:
	return _current_music


func shutdown() -> void:
	stop_music()
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null
	if _priority_player != null:
		_priority_player.stop()
		_priority_player.stream = null
	_sfx_streams.clear()
	_recorded_streams.clear()
	_last_sfx_at.clear()
	_music_streams.clear()
	for bus_name in [MUSIC_BUS, SFX_BUS]:
		var index := AudioServer.get_bus_index(bus_name)
		if index >= 0:
			AudioServer.remove_bus(index)


func _exit_tree() -> void:
	shutdown()


func has_sfx(sfx_name: String) -> bool:
	return _sfx_streams.has(sfx_name) or _external_stream("sfx", sfx_name) != null


func _bus_for_key(key: String) -> String:
	match key:
		"master":
			return "Master"
		"music":
			return MUSIC_BUS
		"sfx":
			return SFX_BUS
	return ""


func _external_stream(folder: String, stream_name: String) -> AudioStream:
	for extension in ["ogg", "wav", "mp3"]:
		var path := "res://assets/audio/%s/%s.%s" % [folder, stream_name, extension]
		if ResourceLoader.exists(path):
			var loaded = load(path)
			if loaded is AudioStream:
				return loaded
	return null


func _generate_placeholders() -> void:
	_sfx_streams["shoot"] = _tone(880.0, 0.055, 0.18, "square")
	_sfx_streams["hit"] = _noise_tone(0.09, 0.22)
	_sfx_streams["shield"] = _tone(520.0, 0.11, 0.18, "saw", 260.0)
	_sfx_streams["dash"] = _tone(300.0, 0.14, 0.16, "triangle", 720.0)
	_sfx_streams["life_lost"] = _tone(440.0, 0.42, 0.22, "sine", 120.0)
	_sfx_streams["pickup"] = _sequence([660.0, 990.0], 0.09, 0.18)
	_sfx_streams["ultimate"] = _tone(220.0, 0.5, 0.22, "saw", 900.0)
	_sfx_streams["boss_warning"] = _sequence([110.0, 82.0, 110.0], 0.18, 0.2)
	_sfx_streams["boss_phase"] = _tone(330.0, 0.35, 0.2, "triangle", 660.0)
	_sfx_streams["ui_click"] = _tone(1250.0, 0.04, 0.12, "sine")
	_sfx_streams["pause"] = _sequence([440.0, 330.0], 0.08, 0.14)
	_sfx_streams["victory"] = _sequence([523.25, 659.25, 783.99, 1046.5], 0.16, 0.16)
	_sfx_streams["defeat"] = _sequence([330.0, 247.0, 165.0], 0.22, 0.18)

	_music_streams["menu"] = _pad([110.0, 164.8, 220.0, 329.6], 8.0, 0.20)
	_music_streams["stage_1"] = _pad([98.0, 146.8, 196.0, 293.7], 8.0, 0.18)
	_music_streams["stage_2"] = _pad([123.5, 185.0, 246.9, 370.0], 8.0, 0.18)
	_music_streams["stage_3"] = _pad([82.4, 123.5, 164.8, 246.9], 8.0, 0.20)
	_music_streams["boss"] = _pad([87.3, 130.8, 174.6, 261.6], 6.0, 0.24)
	_music_streams["victory"] = _pad([261.6, 329.6, 392.0, 523.3], 6.0, 0.20)
	_music_streams["defeat"] = _pad([82.4, 98.0, 123.5, 164.8], 6.0, 0.18)


func _tone(frequency: float, duration: float, volume: float, shape: String = "sine", end_frequency: float = -1.0) -> AudioStreamWAV:
	var sample_count := maxi(1, int(duration * SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var final_frequency := end_frequency if end_frequency > 0.0 else frequency
	var phase := 0.0
	for index in sample_count:
		var t := float(index) / float(sample_count)
		var freq := lerpf(frequency, final_frequency, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var wave := _wave(shape, phase)
		var envelope := minf(t * 20.0, 1.0) * minf((1.0 - t) * 12.0, 1.0)
		_write_sample(data, index, wave * envelope * volume)
	return _wav_from_data(data, false)


func _sequence(notes: Array, note_duration: float, volume: float) -> AudioStreamWAV:
	var total := float(notes.size()) * note_duration
	var sample_count := maxi(1, int(total * SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for index in sample_count:
		var time := float(index) / float(SAMPLE_RATE)
		var note_index := mini(int(time / note_duration), notes.size() - 1)
		var local_t := fmod(time, note_duration) / note_duration
		var envelope := minf(local_t * 20.0, 1.0) * minf((1.0 - local_t) * 8.0, 1.0)
		var wave := sin(TAU * float(notes[note_index]) * time)
		_write_sample(data, index, wave * envelope * volume)
	return _wav_from_data(data, false)


func _noise_tone(duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := maxi(1, int(duration * SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for index in sample_count:
		var t := float(index) / float(sample_count)
		var envelope := minf(t * 25.0, 1.0) * (1.0 - t)
		var low := sin(TAU * 140.0 * float(index) / float(SAMPLE_RATE))
		var noise := _rng.randf_range(-1.0, 1.0)
		_write_sample(data, index, (noise * 0.75 + low * 0.25) * envelope * volume)
	return _wav_from_data(data, false)


func _pad(frequencies: Array, duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := maxi(1, int(duration * SAMPLE_RATE))
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for index in sample_count:
		var t := float(index) / float(SAMPLE_RATE)
		var sample := 0.0
		for freq in frequencies:
			sample += sin(TAU * float(freq) * t)
		sample /= float(frequencies.size())
		var lfo := 0.7 + 0.3 * sin(TAU * 0.125 * t)
		_write_sample(data, index, sample * volume * lfo)
	return _wav_from_data(data, true)


func _wave(shape: String, phase: float) -> float:
	match shape:
		"square":
			return 1.0 if sin(phase) >= 0.0 else -1.0
		"saw":
			return fmod(phase / TAU, 1.0) * 2.0 - 1.0
		"triangle":
			return asin(sin(phase)) * 2.0 / PI
		_:
			return sin(phase)


func _write_sample(data: PackedByteArray, index: int, sample: float) -> void:
	data.encode_s16(index * 2, clampi(int(sample * 32767.0), -32768, 32767))


func _wav_from_data(data: PackedByteArray, looped: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	if looped:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = data.size() / 2
	return stream
