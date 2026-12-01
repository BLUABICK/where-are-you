extends CanvasLayer
var material_shader: ShaderMaterial

func _ready() -> void:
	layer = 90
	var overlay := ColorRect.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	material_shader = ShaderMaterial.new()
	material_shader.shader = load("res://assets/shaders/retro.gdshader")
	overlay.material = material_shader
	add_child(overlay)
	configure(preload("res://scripts/save/save_store.gd").new().load_profile().settings)

func configure(settings: Dictionary) -> void:
	if material_shader == null: return
	material_shader.set_shader_parameter("strength", float(settings.get("crt", 0.24)))
	material_shader.set_shader_parameter("grain", float(settings.get("grain", 0.18)))
