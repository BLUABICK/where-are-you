extends Node
const ROOT := "res://assets/audio/prototype/"
var layers: Dictionary = {}
var current: Dictionary = {"Music": "", "Ambience": ""}
var fades: Dictionary = {}
var sfx: AudioStreamPlayer
var focus_paused := false
var shutting_down := false
var location_cues: Dictionary = {}
var generations := {"Music": 0, "Ambience": 0}
var last_tap_frame := -1
var type_player: AudioStreamPlayer
var feedback_player: AudioStreamPlayer
var feedback_streams: Dictionary = {}
var last_type_msec := -1000
var last_feedback_msec := -1000
var typing_enabled := true
var last_notice_frame := -1
var phone_ringer: AudioStreamPlayer
var phone_notifier: AudioStreamPlayer
var ring_requested := false
var tracks: Dictionary = {}
var scene_presets: Dictionary = {}
var location_music: Dictionary = {}
var stream_cache: Dictionary = {}
var pending_transitions: Dictionary = {}
var last_start_msec := {"Music": -1000, "Ambience": -1000}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var soundtrack: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/audio/soundtrack.json"))
	for item: Dictionary in soundtrack.tracks: tracks[item.id] = item
	var presets: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/audio/scene_presets.json"))
	scene_presets = presets.screens
	location_music = presets.locations
	var cues: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://resources/audio/location_cues.json"))
	if cues is Dictionary: location_cues = cues
	for bus: String in ["Music", "Ambience", "SFX"]:
		if AudioServer.get_bus_index(bus) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1, bus)
		if bus == "SFX": continue
		layers[bus] = []
		for index: int in range(2):
			var player := AudioStreamPlayer.new()
			player.bus = bus
			player.volume_db = -80
			add_child(player)
			layers[bus].append(player)
	sfx = AudioStreamPlayer.new()
	sfx.bus = "SFX"
	sfx.volume_db = -9
	sfx.stream = load(ROOT+"tap.wav")
	add_child(sfx)
	type_player = AudioStreamPlayer.new()
	type_player.bus = "SFX"
	type_player.volume_db = -12
	type_player.stream = load("res://assets/audio/feedback/type.wav")
	add_child(type_player)
	feedback_player = AudioStreamPlayer.new()
	feedback_player.bus = "SFX"
	feedback_player.volume_db = -10
	add_child(feedback_player)
	for id: String in ["hover", "success"]: feedback_streams[id] = load("res://assets/audio/feedback/"+id+".wav")
	phone_ringer = AudioStreamPlayer.new()
	phone_ringer.bus = "SFX"
	add_child(phone_ringer)
	phone_notifier = AudioStreamPlayer.new()
	phone_notifier.bus = "SFX"
	phone_notifier.stream = load("res://assets/audio/phone/notice.wav")
	add_child(phone_notifier)
	get_tree().auto_accept_quit = false
	get_tree().root.close_requested.connect(quit_game)


func stop_all() -> void:
	ring_requested = false
	pending_transitions.clear()
	for tween: Variant in fades.values():
		if is_instance_valid(tween): tween.kill()
	fades.clear()
	for bus: String in layers:
		for player: AudioStreamPlayer in layers[bus]:
			player.stream_paused = false
			player.stop()
			player.stream = null
	if is_instance_valid(sfx):
		sfx.stream_paused = false
		sfx.stop()
		sfx.stream = null
	for player: AudioStreamPlayer in [phone_ringer, phone_notifier, type_player, feedback_player]:
		if is_instance_valid(player):
			player.stream_paused = false
			player.stop()
			player.stream = null


func phone_ring(enabled: bool) -> void:
	if shutting_down or enabled == ring_requested: return
	ring_requested = enabled
	_apply_phone_ring(enabled)


func _apply_phone_ring(enabled: bool) -> void:
	await get_tree().process_frame
	if shutting_down or enabled != ring_requested or not is_instance_valid(phone_ringer): return
	if not enabled:
		phone_ringer.stop()
		phone_ringer.stream = null
		return
	var stream: AudioStreamWAV = load("res://assets/audio/phone/ring.wav")
	var loop: AudioStreamWAV = stream.duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = roundi(loop.get_length()*loop.mix_rate)
	phone_ringer.stream = loop
	phone_ringer.play()
	phone_ringer.stream_paused = focus_paused


func phone_notice() -> void:
	if shutting_down or not is_instance_valid(phone_notifier): return
	var frame: int = Engine.get_process_frames()
	# Several simultaneous notifications share one quiet chime, never stacked playbacks.
	if frame == last_notice_frame or phone_notifier.playing: return
	last_notice_frame = frame
	phone_notifier.play()


func _exit_tree() -> void:
	stop_all()


func quit_game() -> void:
	if shutting_down: return
	shutting_down = true
	# Allow an already queued first buffer to start before asking the server to stop it.
	await _wait_audio_clock(0.06)
	stop_all()
	await _wait_audio_clock(0.12)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit()


func _wait_audio_clock(seconds: float) -> void:
	# Audio mixes on a real-time worker. SceneTree timers can expire in one short
	# frame after a loading hitch, before that worker has consumed its first buffer.
	var deadline: int = Time.get_ticks_usec()+int(seconds*1000000.0)
	while Time.get_ticks_usec()<deadline: await get_tree().process_frame


func settings(value: Dictionary) -> void:
	typing_enabled = value.get("typing_sound", true)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(float(value.get("master", 0.8)), 0.0001)))
	for pair: Array in [["Music", "music"], ["Ambience", "ambience"], ["SFX", "sfx"]]:
		var volume: float = clampf(float(value.get(pair[1], 0.6)), 0, 1)
		var index: int = AudioServer.get_bus_index(pair[0])
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
		AudioServer.set_bus_mute(index, volume == 0)
	AudioServer.set_bus_mute(0, value.get("muted", false) or float(value.get("master", 0.8)) == 0.0)


func switch_layer(bus: String, id: String, duration: float = 0.8) -> void:
	if not layers.has(bus) or current[bus] == id: return
	if not id.is_empty() and (not tracks.has(id) or tracks[id].get("layer", "Music") != bus): return
	current[bus] = id
	generations[bus] += 1
	_start_transition(bus, id, duration, int(generations[bus]))


func _start_transition(bus: String, id: String, duration: float, generation: int) -> void:
	# Coalesce changes within one frame before allocating audio playbacks.
	pending_transitions[bus] = generation
	await get_tree().process_frame
	# Let the audio mixer consume a just-started buffer before recycling either player.
	# Rapid menu navigation otherwise can orphan a native MP3 playback before its first mix.
	var delay: float = maxf(0.0, (float(last_start_msec[bus])+80.0-float(Time.get_ticks_msec()))/1000.0)
	if delay>0: await _wait_audio_clock(delay)
	if shutting_down or int(generations[bus]) != generation:
		if pending_transitions.get(bus) == generation: pending_transitions.erase(bus)
		return
	pending_transitions.erase(bus)
	if fades.has(bus) and is_instance_valid(fades[bus]): fades[bus].kill()
	var previous: AudioStreamPlayer = layers[bus][0]
	var incoming: AudioStreamPlayer = layers[bus][1]
	if incoming.volume_db > previous.volume_db:
		var swap := previous
		previous = incoming
		incoming = swap
	incoming.stop()
	incoming.volume_linear = 0.0
	if not id.is_empty():
		var stream: AudioStream = track_stream(id)
		if stream == null: return
		var loop: AudioStream = stream.duplicate()
		if loop is AudioStreamMP3: loop.loop = true
		elif loop is AudioStreamWAV:
			loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
			loop.loop_end = roundi(loop.get_length()*loop.mix_rate)
		incoming.stream = loop
		incoming.play()
		last_start_msec[bus] = Time.get_ticks_msec()
		incoming.stream_paused = focus_paused
	var tween := create_tween().set_parallel(true)
	fades[bus] = tween
	tween.tween_property(previous, "volume_linear", 0.0, duration)
	tween.tween_property(incoming, "volume_linear", db_to_linear(float(tracks.get(id, {}).get("gain_db", -24.0))) if not id.is_empty() else 0.0, duration)
	tween.chain().tween_callback(func():
		previous.stop()
		previous.stream = null)


func ambience(id: String) -> void:
	# Synthetic traffic/wind placeholders are retired; no hidden fallback to hiss.
	switch_layer("Ambience", id if tracks.has(id) and tracks[id].get("layer", "") == "Ambience" else "")


func location(id: String, mood_override: String = "") -> void:
	music(mood_override if not mood_override.is_empty() else location_music.get(id, "summer"))
	var kind: String = location_cues.get(id, "")
	ambience("ocean" if kind == "shore" else "water" if id in ["embankment_evening", "lower_lake", "lake_bridge", "embankment"] else "birds" if id in ["coastal_pine_path", "coastal_village_path", "quiet_courtyard_evening"] else "")


func music(id: String) -> void:
	var cue: String = "summer" if id == "quiet" else id
	if cue.is_empty() or (tracks.has(cue) and tracks[cue].get("layer", "Music") == "Music"): switch_layer("Music", cue)


func scene(id: String) -> void:
	var preset: Dictionary = scene_presets.get(id, scene_presets.menu)
	music(preset.music)
	ambience(preset.get("ambience", ""))


func mood(id: String) -> void:
	music(id)


func track_stream(id: String) -> AudioStream:
	if not tracks.has(id): return null
	if not stream_cache.has(id): stream_cache[id] = load(tracks[id].path)
	return stream_cache[id]


func _process(_delta: float) -> void:
	if shutting_down or focus_paused: return
	for bus: String in layers:
		var id: String = current[bus]
		if id.is_empty() or pending_transitions.has(bus) or (fades.has(bus) and is_instance_valid(fades[bus]) and fades[bus].is_running()): continue
		for player: AudioStreamPlayer in layers[bus]:
			if player.playing and player.volume_linear>0.0001 and player.stream != null and player.get_playback_position()>player.stream.get_length()-2.5:
				generations[bus] += 1
				_start_transition(bus, id, 2.5, int(generations[bus]))
				break


func type_tick() -> void:
	if shutting_down or focus_paused or not typing_enabled or Time.get_ticks_msec()-last_type_msec<65: return
	last_type_msec = Time.get_ticks_msec()
	type_player.pitch_scale = 1.0+sin(float(Engine.get_process_frames()))*.025
	type_player.play()


func feedback(id: String) -> void:
	if shutting_down or focus_paused or not feedback_streams.has(id): return
	if Time.get_ticks_msec()-last_feedback_msec<90: return
	last_feedback_msec = Time.get_ticks_msec()
	feedback_player.stream = feedback_streams[id]
	feedback_player.play()


func tap() -> void:
	if shutting_down or focus_paused: return
	var frame: int = Engine.get_process_frames()
	if frame == last_tap_frame: return
	last_tap_frame = frame
	sfx.play()


func _notification(what: int) -> void:
	if shutting_down: return
	if what not in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]: return
	focus_paused = what == NOTIFICATION_APPLICATION_FOCUS_OUT
	for bus: String in layers:
		for player: AudioStreamPlayer in layers[bus]: player.stream_paused = focus_paused
	if is_instance_valid(sfx): sfx.stream_paused = focus_paused
	for player: AudioStreamPlayer in [phone_ringer, phone_notifier, type_player, feedback_player]:
		if is_instance_valid(player): player.stream_paused = focus_paused
