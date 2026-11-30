extends SceneTree
const App = preload("res://scripts/ui/app.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var app = App.new()
 root.add_child(app)
 for id: String in app.walk.nodes:
  var node: Dictionary = app.walk.nodes[id]
  var edges: Array = [node.next] if node.has("next") else []
  for choice: Dictionary in node.get("choices",[]): edges.append(choice.next)
  for target: String in edges:
   var next: Dictionary = app.walk.nodes[target]
   if node.background!=next.background:
    assert(next.speaker=="narrator" and next.get("transition",false),id+" changes location without a travel beat")
 var speakers: Dictionary = {}
 var backgrounds: Dictionary = {}
 var poses: Dictionary = {}
 var paths := 0
 for hero: String in ["artem","alyona"]:
  for plan: String in ["photo","quiet","wander"]:
   print("WALK_PATH ",hero," ",plan)
   app.start_game(hero,false)
   app.choose_demo("rest" if plan=="quiet" else "walk")
   var partner: String = "alyona" if hero=="artem" else "artem"
   assert(not app.phone_view.model.outgoing_call(partner))
   assert(app.phone_view.model.last_error=="contact_nearby")
   app.show_phone("calls")
   app.phone_view.navigate("calls")
   var blocked := false
   for control: Node in app.phone_view.page_node.list.get_children():
    if control is Button and control.text.ends_with(" · рядом"):
     assert(control.disabled and not control.tooltip_text.is_empty())
     blocked=true
   assert(blocked)
   app.phone_view.close()
   for step: int in range(40):
    var beat: Dictionary = app.walk.current(app.model.state)
    speakers[app.speaker_label.text]=true
    backgrounds[beat.background]=true
    poses[str(beat.poses)]=true
    var snapshot: Dictionary = app.model.export_state()
    assert(preload("res://scripts/novel/story_state.gd").new().import_state(snapshot))
    if app.walk.scene_id(app.model.state)=="plan":
     assert(app.store.save_slot(2,app.model))
     app.show_menu()
     app.select_slot(2)
     assert(app.walk.scene_id(app.model.state)=="plan")
    app.words.visible_characters=-1
    if app.game_actions.has("finish"):
     app.game_actions.finish.pressed.emit()
     break
    if beat.has("choices"):
     var id: String = beat.choices[0].id
     if app.walk.scene_id(app.model.state)=="plan": id=plan
     elif app.walk.scene_id(app.model.state)=="last_plan": id="stay" if hero=="artem" else "home"
     elif hero=="alyona": id=beat.choices[-1].id
     app.game_actions[id].pressed.emit()
    else: app.game_actions.next.pressed.emit()
    if app.has_meta("story_camera"):
     var camera = app.get_meta("story_camera")
     camera.shoot()
     camera.shutter.pressed.emit()
    await process_frame
   assert(app.model.state.demo.finished)
   assert(app.background.texture.resource_path.ends_with(app.walk.current(app.model.state).background+".png"))
   assert(app.phone_view.model.call_block_reason(partner).is_empty())
   assert({"hero":hero,"node":"demo_walk:plan","option":plan} in app.store.load_profile().branches)
   assert(app.profile.unlocked.is_empty())
   paths+=1
 assert(speakers.has("Артём") and speakers.has("Алёна") and speakers.has("Рассказчик"))
 assert(backgrounds.size()>=3 and poses.size()>=6)
 var corrupt: Dictionary = app.model.export_state()
 corrupt.demo.scene="forged"
 assert(not preload("res://scripts/novel/story_state.gd").new().import_state(corrupt))
 print("WALK_PASS: six full perspective/routes, both speakers, three locations, varied poses, two closings, mid-dialogue slot resume and invalid scene rejected")
 root.get_node("Audio").quit_game()
