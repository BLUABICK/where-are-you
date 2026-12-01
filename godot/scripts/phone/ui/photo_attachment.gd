extends Control
var back: Texture2D
var artem: Texture2D
var alyona: Texture2D
var photo_index := 0
var framing := Vector2(.5, .5)
var zoom := 1.0

func _ready() -> void:
	custom_minimum_size = Vector2(260, 170)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	back = load("res://assets/ui/photos/walk_together.png" if photo_index == 0 else "res://assets/ui/photos/walk_funny.png")
	var crop := ShaderMaterial.new()
	crop.shader = load("res://assets/shaders/camera_frame.gdshader")
	crop.set_shader_parameter("centre", framing)
	crop.set_shader_parameter("zoom", zoom)
	crop.set_shader_parameter("grid_amount", 0.0)
	material = crop
	artem = load("res://assets/sprites/characters/artem/poses/artem_06_relaxed.png")
	alyona = load("res://assets/sprites/characters/alyona/poses/alyona_06_relaxed.png")

func _draw() -> void:
	if back == null: return
	draw_texture_rect(back, Rect2(Vector2.ZERO, size), false)
	draw_rect(Rect2(Vector2.ZERO, size), Color("ebddbd"), false, 4)
