extends Control
signal selected(hero: String)
const Story = preload("res://scripts/novel/story_state.gd")
const Roster = preload("res://scripts/ui/hero_roster.gd")
const UI = preload("res://scripts/ui/pixel_style.gd")
var heroes: Array = []
var index := 0
var stage: Control
var title: Label
var description: Label
var start_button: Button
var frames: Array[Control] = []
var tween: Tween
var drag_start := Vector2.ZERO


func _ready() -> void:
	preload("res://scripts/ui/scene_layout.gd").ensure(self, "res://scenes/ui/character_select.tscn", "Stage")
	description = get_node("%Description")
	stage = get_node("%Stage")
	start_button = get_node("%StartButton")
	title = get_node("%Title")
	for item: Dictionary in Story.new().catalog.characters:
		if item.playable: heroes.append(item)
	get_node("%Previous").pressed.connect(func(): move(-1))
	get_node("%Next").pressed.connect(func(): move(1))
	start_button.pressed.connect(begin)
	_build_cards()
	resized.connect(func(): render(false))
	render(false)


func begin() -> void:
	if Roster.available(heroes[index].id): selected.emit(heroes[index].id)


func move(direction: int) -> void:
	index = posmod(index+direction, heroes.size())
	render(true, direction)


func select_hero(id: String) -> void:
	for i: int in range(heroes.size()):
		if heroes[i].id == id:
			index = i
			render(false)
			return


func _build_cards() -> void:
	for i: int in range(heroes.size()):
		var hero: Dictionary = heroes[i]
		var frame := Control.new()
		frame.size = Vector2(400, 600)
		frame.pivot_offset = Vector2(200, 600)
		stage.add_child(frame)
		frames.append(frame)
		frame.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				var distance: int = posmod(i-index+4, heroes.size())-4
				if distance != 0: move(distance)
			else: _gui_input(event))
		if Roster.available(hero.id):
			var portrait := TextureRect.new()
			portrait.texture = load(Roster.sprite_path(hero.id))
			portrait.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			var edge := ShaderMaterial.new()
			edge.shader = load("res://assets/shaders/portrait_edge.gdshader")
			portrait.material = edge
			portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
			frame.add_child(portrait)
		else:
			frame.draw.connect(func():
				frame.draw_rect(Rect2(160, 100, 80, 100), Color("354951"))
				frame.draw_colored_polygon(PackedVector2Array([Vector2(130, 240), Vector2(270, 240), Vector2(320, 570), Vector2(80, 570)]), Color("354951")))


func render(animate: bool, _direction: int = 1) -> void:
	if not is_instance_valid(stage) or frames.is_empty(): return
	if is_instance_valid(tween): tween.kill()
	var item: Dictionary = heroes[index]
	title.text = item.name
	description.text = Roster.DESCRIPTIONS.get(item.id, "")
	start_button.disabled = not Roster.available(item.id)
	start_button.text = "Начать" if not start_button.disabled else "Скоро"
	if animate: tween = create_tween().set_parallel(true)
	for i: int in range(frames.size()):
		var distance: int = posmod(i-index+4, heroes.size())-4
		var frame: Control = frames[i]
		var amount: float = 1.0/(1.0+0.34*absf(distance))
		var destination := Vector2(stage.size.x/2.0-200+distance*420, stage.size.y-600)
		var opacity: float = 1.0 if distance == 0 else 0.4 if absi(distance) == 1 else 0.15
		frame.z_index = 10-absi(distance)
		if animate:
			# Recycle only offscreen cards at the ring seam, never sweep them through the centre.
			if absf(destination.x-frame.position.x)>heroes.size()*420/2.0:
				frame.position.x += signf(destination.x-frame.position.x)*heroes.size()*420
			tween.tween_property(frame, "position", destination, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(frame, "scale", Vector2.ONE*amount, 0.42).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tween.tween_property(frame, "modulate:a", opacity, 0.42)
		else:
			frame.position = destination
			frame.scale = Vector2.ONE*amount
			frame.modulate.a = opacity


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed: move(1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed: move(-1)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed: drag_start = event.position
			elif absf(event.position.x-drag_start.x)>60: move(-1 if event.position.x>drag_start.x else 1)


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_left"): move(-1)
	elif event.is_action_pressed("ui_right"): move(1)
	else: return
	get_viewport().set_input_as_handled()
