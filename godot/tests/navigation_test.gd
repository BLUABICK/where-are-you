extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
 assert(change_scene_to_file("res://scenes/main.tscn") == OK)
 await process_frame
 await process_frame
 var app = current_scene
 app.start_game("artem",false)
 app.choose_demo("rest")
 var saved: Dictionary = app.model.export_state()
 app.open_lab()
 await process_frame
 await process_frame
 var lab = current_scene
 assert(lab.portrait.texture != null)
 assert(lab.portrait.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST)
 lab.set_character(7)
 lab.set_pose(11)
 lab.set_background(17)
 lab.menu_button.pressed.emit()
 await process_frame
 await process_frame
 app=current_scene
 assert(app.screen == "menu" and app.model.export_state() == saved)
 app.show_play()
 assert(app.model.state.hero == "artem" and app.model.state.demo.route == "rest")
 print("NAVIGATION_PASS: main → lab → main; actual return button; unsaved perspective, knowledge and route preserved")
 root.get_node("Audio").quit_game()
