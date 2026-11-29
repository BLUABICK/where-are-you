extends SceneTree
const Story = preload("res://scripts/novel/story_state.gd")
const Store = preload("res://scripts/save/save_store.gd")
func _initialize() -> void:
 var store = Store.new("res://temp/verification/saves_%d" % Time.get_ticks_usec())
 var model = Story.new()
 var loaded = Story.new()
 assert(not store.load_slot(1,loaded))
 for item: Dictionary in model.catalog.characters:
  if not item.playable: continue
  assert(model.new_game(item.id))
  model.observe("original_photo",item.id)
  assert(store.save_slot(1,model))
  assert(store.load_slot(1,loaded))
  for key: String in model.state:
   if JSON.stringify(loaded.state[key]) != JSON.stringify(model.state[key]):
    printerr("ROUNDTRIP DIFFERENCE:",key," / ",JSON.stringify(model.state[key])," / ",JSON.stringify(loaded.state[key]))
    quit(1)
    return
 assert(store.save_slot(1,model))
 var file := FileAccess.open(store.slot_path(1),FileAccess.WRITE)
 file.store_string("{broken");file.close()
 assert(store.load_slot(1,loaded) and store.recovered)
 var damaged := model.export_state()
 damaged.wishes.AA.artem = 123
 assert(not loaded.import_state(damaged))
 assert(not store.save_slot(0,model) and not store.load_slot(5,loaded))
 assert(store.save_slot(4,model) and store.load_slot(4,loaded))
 assert(store.save_slot(4,model))
 assert(store.delete_slot(4) and not FileAccess.file_exists(store.slot_path(4)+".bak"))
 var profile: Dictionary = store.defaults()
 profile.settings.text_speed = 80.0
 assert(store.save_profile(profile))
 assert(JSON.parse_string(JSON.stringify(store.load_profile())) == JSON.parse_string(JSON.stringify(profile)))
 profile.settings.music = -1
 assert(not store.save_profile(profile))
 assert(store.load_profile().settings.music == 0.6)
 print("SAVES_PASS: nine perspectives roundtrip, backup recovery, nested corruption, settings, slot bounds")
 quit()
