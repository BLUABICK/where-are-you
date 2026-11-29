extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var app = preload("res://scripts/ui/app.gd").new()
 root.add_child(app)
 for hero: String in ["artem","alyona"]:
  for route: String in ["walk","rest"]:
   app.start_game(hero)
   assert(not app.phone_view.is_open and app.game_actions.has("bed"))
   assert(app.model.state.demo.node==0 and app.feature("phone"))
   if route=="rest": preload("res://scripts/novel/home_episode.gd").act(app,"bed")
   await preload("res://tests/morning_driver.gd").prepare(app,route,hero=="alyona" and route=="rest")
   assert(app.model.state.demo.route==route)
   assert(app.phone_view.model.choices("meetup").is_empty())
   await preload("res://tests/walk_driver.gd").reach_last_beat(app)
   app.words.visible_characters=-1
   app.game_actions.finish.pressed.emit()
   assert(app.phone_view.model.state.flags.walk_followup)
   assert(app.phone_view.model.state.clock=="20:40")
   var thread: Dictionary = app.phone_view.model.state.threads.meetup
   var size_before: int = thread.messages.size()
   preload("res://scripts/novel/morning.gd").after_walk(app)
   assert(thread.messages.size()==size_before)
   var Home = preload("res://scripts/novel/home_episode.gd")
   Home.act(app,"photos")
   var phone = app.phone_view.model
   if hero=="artem":
    phone.tick(2)
    for guard: int in range(10):
     if phone.state.call.status=="idle": break
     if phone.call_node().has("choices"): phone.choose_call("photos")
     else: phone.advance_call()
   else:
    assert(phone.choose("meetup","offer"))
    phone.tick(1)
    assert(phone.choose("meetup","send"))
    phone.tick(1)
   Home.sync(app)
   assert(phone.state.flags.photos_sent)
   assert(phone.state.threads.meetup.messages.back().image=="walk_photo")
   app.phone_view.close()
   app.checkpoint()
   assert(app.store.save_slot(3,app.model))
   app.show_menu()
   app.select_slot(3)
   assert(app.game_actions.has("end"))
   var restored = preload("res://scripts/novel/story_state.gd").new()
   var loaded: bool = restored.import_state(app.model.export_state())
   assert(loaded,restored.last_error)
 var data = preload("res://scripts/phone/phone_data.gd").new()
 var variants: Dictionary = {}
 for id: String in data.content.calls_by_contact:
  variants[data.content.calls[data.content.calls_by_contact[id]].nodes.hello.text]=true
 assert(variants.size()>=10)
 print("MORNING_PASS: both perspectives, morning call, route chat, evening skip, after-walk chat, idempotent followup, saved state and distinct calls")
 root.get_node("Audio").quit_game()
