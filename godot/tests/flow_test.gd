extends SceneTree
const App = preload("res://scripts/ui/app.gd")
const Story = preload("res://scripts/novel/story_state.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var app = App.new()
 root.add_child(app)
 for hero: String in ["artem","alyona"]:
  for route: String in ["walk","rest"]:
   app.selected_slot=4
   assert(app.start_game(hero,false))
   var button: Button = app.game_actions[route]
   button.grab_focus()
   var key := InputEventKey.new()
   key.keycode=KEY_SPACE
   key.pressed=true
   Input.parse_input_event(key.duplicate())
   await process_frame
   assert(app.model.state.demo.node==0)
   key.pressed=false
   Input.parse_input_event(key)
   button.pressed.emit()
   assert(app.model.state.demo.route==route)
   for slot: int in range(1,5): assert(app.store.save_slot(slot,app.model))
   for slot: int in range(1,5):
    app.show_slots(false)
    app.select_slot(slot)
    assert(app.screen=="play" and app.model.state.hero==hero and app.model.state.demo.route==route)
   await preload("res://tests/walk_driver.gd").reach_last_beat(app)
   app.words.visible_characters=-1
   app.game_actions.finish.pressed.emit()
   assert(app.model.state.demo.finished)
   assert(app.profile.unlocked.is_empty())
   await process_frame
 app.start_game("artem",false)
 assert(not app.show_story_result())
 app.model.state.act=5
 for id: String in app.model.state.actors:
  if app.model.state.actors[id].involved: app.model.state.actors[id].repeat_position="stop"
 assert(app.model.apply_choice("RA-03","RA-03.1"))
 assert(app.model.apply_npc_choice("RA-03","RA-03.1","alyona"))
 assert(app.model.record_relationship("AA",{"observed":true,"independent":true}))
 assert(app.checkpoint())
 assert({"hero":"artem","node":"RA-03","option":"RA-03.1"} in app.profile.branches)
 assert(app.show_story_result())
 assert("AA-02" in app.store.load_profile().unlocked)
 var earned: Dictionary = app.store.load_profile()
 app.store.delete_slot(app.active_slot)
 assert(app.store.load_profile().branches==earned.branches and app.store.load_profile().unlocked==earned.unlocked)
 var corrupt: Dictionary = earned.duplicate(true)
 corrupt.branches[0].option="forged"
 assert(not app.store.save_profile(corrupt))
 print("FLOW_PASS: both available heroes, four routes, all four slots, Space cannot choose, persistent earned branches/endings survive slot deletion")
 root.get_node("Audio").quit_game()
