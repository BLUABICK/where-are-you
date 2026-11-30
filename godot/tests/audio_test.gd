extends SceneTree
const Data = preload("res://tests/sprite_lab_data.gd")
func _initialize() -> void: call_deferred("run")
func settle(audio) -> void:
 await process_frame
 await process_frame
 for frame: int in range(500):
  var running: bool = not audio.pending_transitions.is_empty()
  for tween: Variant in audio.fades.values():
   if is_instance_valid(tween) and tween.is_running(): running=true
  if not running: return
  await process_frame
 assert(false,"audio transition did not finish")
func run() -> void:
 var audio = root.get_node("Audio")
 assert(audio.tracks.size()==15)
 for track: Dictionary in audio.tracks.values():
  var stream: AudioStream = load(track.path)
  assert(stream!=null and stream.get_length()>1)
  assert(track.license in ["CC BY 4.0","CC0 1.0"] and float(track.gain_db)<=0)
 for location: String in Data.BACKGROUNDS:
  assert(audio.location_music.has(location) and audio.tracks.has(audio.location_music[location]))
  assert(audio.location_music[location] not in ["tension","uncanny"])
 audio.settings({"music":0.25,"ambience":0.5,"sfx":0.0,"muted":false})
 assert(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))),0.25))
 assert(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")))
 audio.switch_layer("Music","menu",0.02)
 audio.switch_layer("Ambience","water",0.02)
 await settle(audio)
 audio.switch_layer("Music","summer",0.02)
 audio.switch_layer("Ambience","birds",0.02)
 await settle(audio)
 for bus: String in audio.layers:
  var playing := 0
  for player: AudioStreamPlayer in audio.layers[bus]:
   if player.playing:
    playing+=1
    if player.stream is AudioStreamMP3: assert(player.stream.loop)
    else: assert(player.stream.loop_mode==AudioStreamWAV.LOOP_FORWARD)
    assert(player.volume_linear<=1.0)
  assert(playing==1)
 var generation: int = audio.generations.Music
 for player: AudioStreamPlayer in audio.layers.Music:
  if player.playing: player.seek(player.stream.get_length()-2.2)
 for i: int in range(5): await process_frame
 assert(audio.generations.Music>generation)
 await settle(audio)
 var near_start := false
 for player: AudioStreamPlayer in audio.layers.Music:
  if player.playing and player.get_playback_position()<5.0: near_start=true
 assert(near_start)
 audio.scene("menu")
 await settle(audio)
 generation=audio.generations.Music
 audio.scene("saves")
 assert(audio.current.Music=="menu" and audio.current.Ambience=="")
 assert(audio.generations.Music==generation)
 audio.location("coastal_pine_path")
 assert(audio.current.Music=="summer" and audio.current.Ambience=="birds")
 audio.mood("uncanny")
 assert(audio.current.Music=="uncanny")
 audio.phone_ring(true)
 await process_frame
 await process_frame
 assert(audio.phone_ringer.playing)
 audio.phone_notice()
 audio._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
 assert(audio.focus_paused and audio.phone_ringer.stream_paused)
 audio._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
 assert(not audio.focus_paused)
 audio.phone_ring(false)
 await process_frame
 await process_frame
 assert(not audio.phone_ringer.playing)
 audio.settings({"muted":true})
 assert(AudioServer.is_bus_mute(0))
 audio.settings({"muted":false})
 audio.switch_layer("Music","",0.02)
 audio.switch_layer("Ambience","",0.02)
 await settle(audio)
 for bus: String in audio.layers:
  for player: AudioStreamPlayer in audio.layers[bus]: assert(not player.playing)
 print("AUDIO_PASS: 12 licensed music cues and three CC0 nature layers, safe levels, real end crossfade, screen continuity, explicit moods, pause/mute/phone/stop")
 audio.quit_game()
