extends SceneTree
const App = preload("res://scripts/ui/app.gd")
const Data = preload("res://tests/sprite_lab_data.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 root.size = Vector2i(1280,720)
 root.content_scale_size = Vector2i(1920,1080)
 root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
 var app = App.new()
 app.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 root.add_child(app)
 for screen: String in ["menu","heroes","play","journal","phone","settings","gallery","result"]:
  match screen:
   "menu": app.show_menu()
   "heroes": app.show_picker()
   "play": app.start_game("alyona",false)
   "journal":
    app.choose_demo("walk")
    app.unlock_feature("journal")
    app.show_journal()
   "phone": app.show_phone()
   "settings": app.show_settings()
   "gallery": app.show_gallery()
   "result": app.finish_demo()
  await process_frame
  await process_frame
  if is_instance_valid(app.words):
   app.reveal=10000
   app.words.visible_characters = -1
  await RenderingServer.frame_post_draw
  var path := "res://temp/verification/ui_%s.png" % screen
  assert(root.get_texture().get_image().save_png(path) == OK)
 app.start_game("artem",false)
 app.unlock_feature("phone")
 app.show_phone("personal")
 await process_frame
 await process_frame
 await RenderingServer.frame_post_draw
 assert(root.get_texture().get_image().save_png("res://temp/verification/ui_phone_personal.png") == OK)
 app.queue_free()
 await process_frame
 root.size = Vector2i(1920,1080)
 for id: String in Data.IDS:
  var bg := ColorRect.new()
  bg.color = Color("d6dce1")
  bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  root.add_child(bg)
  var grid := GridContainer.new()
  grid.columns=6
  grid.position=Vector2(20,10)
  root.add_child(grid)
  for index: int in range(12):
   var column := VBoxContainer.new()
   grid.add_child(column)
   var title := Label.new()
   title.text = "%s · %02d" % [id,index+1]
   title.modulate=Color("152333")
   column.add_child(title)
   var portrait := TextureRect.new()
   portrait.texture = load("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,index+1,Data.POSES[index]])
   portrait.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
   portrait.custom_minimum_size=Vector2(308,480)
   portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
   column.add_child(portrait)
  await process_frame
  await RenderingServer.frame_post_draw
  assert(root.get_texture().get_image().save_png("res://temp/verification/poses_%s.png" % id) == OK)
  bg.queue_free()
  grid.queue_free()
  await process_frame
 print("CAPTURE_PASS: nine application screens and eight 12-pose review sheets")
 root.get_node("Audio").quit_game()
