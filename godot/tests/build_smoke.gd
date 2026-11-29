extends RefCounted
const Data = preload("res://tests/sprite_lab_data.gd")
const Store = preload("res://scripts/save/save_store.gd")
const Story = preload("res://scripts/novel/story_state.gd")
var failures: Array[String] = []
func check(ok: bool, reason: String = "build invariant") -> void:
 if not ok: failures.append(reason)
func run(app) -> void:
 print("BUILD_SMOKE_START")
 var tree: SceneTree = app.get_tree()
 await tree.process_frame
 if "--verify-resume" in OS.get_cmdline_user_args():
  var disk = Store.new()
  var restored = Story.new()
  check(disk.load_slot(1,restored),"cross-process slot")
  check(restored.state.get("hero")=="artem","cross-process hero")
  check(restored.state.get("demo",{}).get("route")=="walk","cross-process route")
  check(restored.state.get("demo",{}).get("node")==2,"cross-process checkpoint")
  check(restored.state.get("phone",{}).get("flags",{}).get("evening_plan")=="walk","cross-process phone")
  check(restored.state.get("features",{}).get("phone")==true,"feature restored")
  check(disk.load_profile().settings.text_speed==65.0,"cross-process settings")
  finish(tree,"BUILD_RESUME_PASS: new process restored slot, feature, phone and settings")
  return
 check(app.menu_buttons.size()==4,"exactly four menu buttons")
 for slot: int in range(1,5): check(app.store.delete_slot(slot),"clear isolated test slot")
 app.menu_buttons["Играть"].pressed.emit()
 await settle_navigation(app)
 var slots = app.content.get_child(0)
 check(slots.slot_buttons.size()==4,"four save cards")
 slots.slot_buttons[1].pressed.emit()
 await settle_navigation(app)
 var picker = app.content.get_child(0)
 picker.select_hero("gleb")
 check(picker.start_button.disabled,"missing sprite blocked")
 picker.select_hero("artem")
 picker.start_button.pressed.emit()
 await settle_navigation(app)
 await preload("res://tests/morning_driver.gd").prepare(app)
 app.start_game("artem",false)
 check(app.screen=="play" and not app.feature("phone"),"isolated walk fixture")
 app.game_actions.walk.pressed.emit()
 await settle_navigation(app)
 check(app.feature("phone"),"phone introduced after first choice")
 app.show_phone("company")
 check(app.phone_view.is_open and has_meme(app.phone_view.page_node),"phone scene and meme exported")
 app.phone_view.close()
 app.show_phone("personal")
 check(app.phone_view.target=="artem_older_sister","own family perspective")
 app.phone_view.navigate("chat","meetup")
 check(app.phone_view.model.choose("meetup","walk"),"phone choice")
 app.phone_view.model.tick(1.0)
 check(app.phone_view.model.incoming_call("dialogic_call","alyona"),"Dialogic call available")
 check(app.phone_view.model.accept_call(),"call accepted")
 await tree.process_frame
 await tree.process_frame
 check(tree.root.get_node("Dialogic").current_timeline!=null,"actual timeline loaded from PCK")
 app.phone_view.close()
 await tree.process_frame
 check(tree.root.get_node("Dialogic").current_timeline==null,"timeline cleanup")
 app.phone_view.open("games")
 var game = app.phone_view.page_node
 game.start_button.pressed.emit()
 for batch: int in range(3):
  for side: int in range(2):
   for index: int in range(2):
    game.rules.heat[index]=.65
    game.controls.get_child(0).get_child(index).pressed.emit()
 check(game.rules.served==6 and game.saved,"packaged minigame completed")
 check(app.phone_view.model.state.flags.minigame_best_artem==600,"packaged minigame record")
 app.phone_view.close()
 for id: String in ["type","hover","success"]:
  check(load("res://assets/audio/feedback/"+id+".wav")!=null,"feedback exported: "+id)
 app.update_setting("text_speed",65.0)
 check(app.checkpoint(),"checkpoint")
 app.show_play()
 await preload("res://tests/walk_driver.gd").reach_last_beat(app)
 app.words.visible_characters=-1
 app.game_actions.finish.pressed.emit()
 await settle_navigation(app)
 check(app.model.state.demo.finished and not app.profile.branches.is_empty(),"observed branch collected")
 check(app.profile.unlocked.is_empty(),"demo does not unlock story endings")
 app.show_gallery()
 check(app.screen=="gallery","collection scene exported")
 check(load("res://assets/ui/menu/title_evening_v2.png")!=null,"regenerated title art")
 check(load("res://assets/ui/fonts/PixelifySans.ttf")!=null,"readable pixel Cyrillic font")
 for id: String in Data.IDS:
  for index: int in range(12):
   var texture: Texture2D = load("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,index+1,Data.POSES[index]])
   check(texture != null and texture.get_width() == 360)
 for id: String in Data.BACKGROUNDS:
  var texture: Texture2D = load("res://assets/backgrounds/%s.png" % id)
  check(texture != null)
 check(load("res://assets/audio/prototype/tap.wav")!=null,"UI tap")
 for track: Dictionary in tree.root.get_node("Audio").tracks.values():
  check(load(track.path)!=null,"licensed cue exported: "+track.id)
 check(FileAccess.get_file_as_string("res://resources/audio/CREDITS.txt").contains("Kevin MacLeod"),"music attribution exported")
 check(load("res://assets/ui/menu/saves_desk.png")!=null,"save background")
 check(load("res://assets/ui/menu/character_studio.png")!=null,"selection background")
 for id: String in ["ring","notice"]:
  check(load("res://assets/audio/phone/%s.wav" % id) != null)
 for id: String in app.phone_view.model.data.profiles:
  check(load(app.phone_view.model.data.profiles[id].case_sprite) != null,"phone artwork exported: "+id)
 check(tree.root.get_node("Audio").location_cues.size() == 25)
 if not OS.has_feature("editor"):
  check(not FileAccess.file_exists("res://assets/audio/prototype/city.wav"),"old synthetic noise excluded")
  check(not FileAccess.file_exists("res://notes/production/autonomous_work_2026_11_28.md"),"writer notes excluded")
  check(not FileAccess.file_exists("res://source_assets/art/easter_eggs/ulan_ude_exists.png"),"art sources excluded")
 tree.set_meta("novella_session",app.model.export_state())
 tree.set_meta("novella_active_slot",1)
 tree.change_scene_to_file("res://tests/phone_lab.tscn")
 await tree.process_frame
 await tree.process_frame
 var lab = tree.current_scene
 check(lab.phone.model.state.hero=="artem","phone lab exported")
 lab.hero_picker.select(5)
 lab.hero_picker.item_selected.emit(5)
 check(lab.phone.model.state.hero=="gleb","lab still tests all nine phones")
 tree.change_scene_to_file("res://scenes/main.tscn")
 await tree.process_frame
 await tree.process_frame
 app=tree.current_scene
 check(app.model.state.hero=="artem" and app.model.state.demo.finished,"session survives test scene")
 if DisplayServer.get_name()!="headless":
  app.show_play()
  app.show_phone()
  await tree.process_frame
  await RenderingServer.frame_post_draw
  check(app.get_viewport().get_texture().get_image().save_png(app.store.directory.path_join("build_phone.png"))==OK,"graphical capture")
 finish(tree,"BUILD_SMOKE_PASS: four menu buttons, four slots, carousel, feature gate, collection, pixel UI/CRT, phone and Dialogic, art and audio exported")
func settle_navigation(app) -> void:
 while app.transition_running:
  await app.get_tree().process_frame

func finish(tree: SceneTree, marker: String) -> void:
 if failures.is_empty():
  print(marker)
  tree.root.get_node("Audio").quit_game()
 else:
  for error: String in failures: printerr(error)
  tree.quit(1)
func has_meme(node: Node) -> bool:
 if node is TextureRect and node.texture!=null and node.texture.get_width()==324: return true
 for child: Node in node.get_children():
  if has_meme(child): return true
 return false
