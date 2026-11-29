extends SceneTree
const Lab = preload("res://tests/phone_lab.tscn")
var lab
func _initialize() -> void: call_deferred("run")
func shot(name: String) -> void:
 await process_frame
 await process_frame
 await RenderingServer.frame_post_draw
 assert(root.get_texture().get_image().save_png("res://temp/verification/phone_"+name+".png") == OK)
func run() -> void:
 root.size=Vector2i(1440,810)
 root.content_scale_size=Vector2i(1920,1080)
 root.content_scale_mode=Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
 lab=Lab.instantiate()
 root.add_child(lab)
 await process_frame
 await shot("home")
 lab.phone.navigate("chat","meetup")
 await shot("chat")
 lab.phone.model.choose("meetup","walk")
 lab.phone.model.tick(1.0)
 await shot("branch")
 lab.phone.navigate("chat","company")
 await shot("group")
 lab.scenario(3)
 await shot("incoming")
 lab.phone.model.accept_call()
 await shot("call")
 lab.phone.model.end_call()
 lab.scenario(4)
 await shot("news")
 lab.scenario(5)
 await shot("empty")
 for index: int in range(9):
  lab.hero_picker.select(index)
  lab.select_hero(index)
  lab.phone.flip()
  await shot("case_"+lab.ids[index])
 print("PHONE_CAPTURE_PASS: eight interaction states and nine case sprites")
 root.get_node("Audio").phone_ring(false)
 root.get_node("Audio").quit_game()
