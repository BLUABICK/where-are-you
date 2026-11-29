extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var path := "res://resources/audio/soundtrack.json"
 var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
 var reports: Array = []
 for track: Dictionary in manifest.tracks:
  var stream: AudioStream = load(track.path)
  assert(stream != null and stream.get_length()>1)
  var playback: AudioStreamPlayback = stream.instantiate_playback()
  var peak := 0.0
  var energy := 0.0
  var samples := 0
  # Spread decoding windows across the complete recording, including both ends.
  for fraction: float in [0.0,0.08,0.16,0.25,0.34,0.43,0.52,0.61,0.70,0.79,0.88,0.97]:
   playback.start(stream.get_length()*fraction)
   var frames: PackedVector2Array = playback.mix_audio(1.0,44100)
   for frame: Vector2 in frames:
    peak=maxf(peak,maxf(absf(frame.x),absf(frame.y)))
    energy+=float(frame.x)*frame.x+float(frame.y)*frame.y
   samples+=frames.size()*2
   playback.stop()
  assert(samples>0 and peak>0.001)
  var rms_db: float = linear_to_db(sqrt(energy/float(samples)))
  var peak_db: float = linear_to_db(peak)
  var target: float = -38.0 if track.get("layer","")=="Ambience" else -24.0
  track.gain_db=snappedf(minf(0.0,minf(target-rms_db,-7.0-peak_db)),0.1)
  reports.append({"id":track.id,"seconds":stream.get_length(),"sampled_seconds":12,"rms_dbfs":rms_db,"peak_dbfs":peak_db,"gain_db":track.gain_db,"kind":"decoded windows; not a full subjective listening review"})
  print("AUDIO_DECODE: ",track.id," gain ",track.gain_db)
 var file := FileAccess.open(path,FileAccess.WRITE)
 file.store_string(JSON.stringify(manifest,"  "))
 file.close()
 file=FileAccess.open("res://temp/verification/soundtrack_analysis.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(reports,"  "))
 file.close()
 print("SOUNDTRACK_ANALYSIS_PASS: ",reports.size()," recordings decoded; sampled peak/RMS; conservative playback gains")
 root.get_node("Audio").quit_game()
