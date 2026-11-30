extends RefCounted
static func reach_last_beat(app) -> void:
 for step: int in range(50):
  if app.game_actions.has("finish"): return
  app.words.visible_characters=-1
  var beat: Dictionary = app.walk.current(app.model.state)
  if beat.has("choices"): app.game_actions[beat.choices[0].id].pressed.emit()
  else: app.game_actions.next.pressed.emit()
  if app.has_meta("story_camera"):
   var camera = app.get_meta("story_camera")
   camera.shoot()
   camera.shutter.pressed.emit()
  await app.get_tree().process_frame
  while app.transition_running: await app.get_tree().process_frame
 assert(false,"Test walk failed to reach its last beat")
