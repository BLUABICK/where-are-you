extends Control
signal navigate(app: String, target: String)
signal photographed
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var view: TextureRect
var framing := Vector2(.5, .5)
var zoom := 1.15
var captured := false
var story := false
var hint: Label
var shutter: Button
var material_camera: ShaderMaterial

func configure(value, target: String = "") -> void:
	model = value
	story = target == "story"

func _ready() -> void:
	hint = get_node("%Hint")
	shutter = get_node("%Shutter")
	view = get_node("%View")
	get_node("%Button0").pressed.connect(func(): navigate.emit("home", ""))
	view.texture = load("res://assets/ui/photos/walk_together.png" if story else model.state.flags.get("camera_scene", model.profile().wallpaper))
	material_camera = view.material.duplicate()
	view.material = material_camera
	view.gui_input.connect(func(event):
		if event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT and not captured:
			framing = (framing-event.relative/view.size/zoom).clamp(Vector2(.1, .1), Vector2(.9, .9))
			update_frame())
	var slider: HSlider = get_node("%HSlider4")
	slider.value_changed.connect(func(value):
		if not captured:
			zoom = value
			update_frame())
	shutter.pressed.connect(shoot)
	update_frame()


func update_frame() -> void:
	var edge: float = .5/zoom
	framing = framing.clamp(Vector2.ONE*edge, Vector2.ONE*(1.0-edge))
	material_camera.set_shader_parameter("centre", framing)
	material_camera.set_shader_parameter("zoom", zoom)

func shoot() -> void:
	if captured: return
	captured = true
	model.state.flags["camera_x"] = framing.x
	model.state.flags["camera_y"] = framing.y
	model.state.flags["camera_zoom"] = zoom
	model.state.flags["camera_captured"] = true
	if story:
		model.state.flags["walk_camera_x"] = framing.x
		model.state.flags["walk_camera_y"] = framing.y
		model.state.flags["walk_camera_zoom"] = zoom
	model.changed.emit()
	var audio := get_node_or_null("/root/Audio")
	if audio != null: audio.feedback("success")
	hint.text = "Снимок сохранён"
	shutter.text = "Готово"
	shutter.pressed.disconnect(shoot)
	shutter.pressed.connect(func(): photographed.emit(); navigate.emit("home", ""))

func _unhandled_key_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		navigate.emit("home", "")
		get_viewport().set_input_as_handled()
