extends SceneTree
const App = preload("res://scripts/ui/app.gd")
var app
func _initialize() -> void: call_deferred("run")
func shot(name: String) -> void:
 for i: int in range(5): await process_frame
 await RenderingServer.frame_post_draw
 assert(root.get_texture().get_image().save_png("res://temp/verification/redesign_"+name+".png")==OK)
func run() -> void:
 root.content_scale_size=Vector2i(1920,1080)
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
 app=App.new()
 app.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.add_child(app)
 for i: int in range(1,5): app.store.delete_slot(i)
 app.show_menu()
 await shot("menu")
 await app.navigate_to(func(): app.show_slots(false))
 assert(not app.transition_running and app.screen=="saves")
 await shot("slots")
 app.select_slot(1)
 await shot("carousel_artem")
 app.content.get_child(0).move(1)
 await create_timer(0.3).timeout
 await shot("carousel_alyona")
 app.start_game("alyona",false)
 await shot("game")
 var base = app.page_root
 app.show_pause()
 await create_timer(0.3).timeout
 await shot("pause_overlay")
 app.open_settings_from_pause()
 await create_timer(0.3).timeout
 await shot("settings_overlay")
 app.go_back()
 app.go_back()
 assert(app.page_root==base)
 await create_timer(0.25).timeout
 app.choose_demo("walk")
 for node in app.page_root.get_children():
  if node.has_signal("confirmed"): node.confirmed.emit()
 await process_frame
 app.move_walk("plan")
 app.reveal=10000
 app.words.visible_characters=-1
 await shot("walk_choices")
 app.choose_walk("photo")
 app.reveal=10000
 app.words.visible_characters=-1
 await shot("walk_dialogue")
 app.show_phone()
 await shot("phone")
 app.phone_view.navigate("messages")
 await shot("messenger")
 app.phone_view.navigate("calls")
 await shot("contacts")
 for control: Node in app.phone_view.page_node.list.get_children():
  if control is Button and control.text=="Вадим":
   control.pressed.emit()
   break
 await create_timer(1.35).timeout
 assert(app.phone_view.model.state.call.status=="active")
 await shot("outgoing_call")
 app.phone_view.model.end_call()
 for hero: String in ["artem","alyona"]:
  app.phone_view.configure(hero)
  app.phone_view.open("games")
  app.phone_view.page_node.start()
  app.phone_view.page_node.rules.tick(3.6)
  await shot("minigame_"+hero)
 app.show_slots(false)
 app.content.get_child(0).request_delete(1)
 await shot("delete")
 app.content.get_child(0).confirmation.hide()
 app.show_settings()
 await shot("settings")
 app.content.get_child(0).show_music_credits()
 await shot("music_credits")
 var view = app.content.get_child(0)
 view.get_child(view.get_child_count()-1).hide()
 app.show_gallery()
 await shot("collection")
 app.start_game("alyona")
 await shot("morning")
 app.game_actions.begin.pressed.emit()
 preload("res://scripts/novel/home_episode.gd").act(app,"call")
 await create_timer(1.35).timeout
 await shot("morning_call")
 await preload("res://tests/morning_driver.gd").prepare(app)
 await shot("evening_meeting")
 app.move_walk("settle")
 app.words.visible_characters=-1
 app.game_actions.next.pressed.emit()
 await shot("story_camera")
 var camera = app.get_meta("story_camera")
 camera.shoot()
 camera.shutter.pressed.emit()
 app.model.state.demo.node=0
 app.model.state.demo.route=""
 app.phone_view.model.state.clock="10:40"
 preload("res://scripts/novel/home_episode.gd").render(app)
 preload("res://scripts/novel/home_episode.gd").skip(app)
 await create_timer(.7).timeout
 await shot("time_skip_typing")
 while app.transition_running: await process_frame
 print("REDESIGN_CAPTURE_PASS: menu, four slots, carousel, game, phone, avatars, delete confirmation, settings and collection")
 root.get_node("Audio").quit_game()
