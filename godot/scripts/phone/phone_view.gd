extends Control
signal opened
signal closed
signal save_changed(snapshot: Dictionary)
signal notification_received(item: Dictionary)
const State = preload("res://scripts/phone/phone_state.gd")
const UI = preload("res://scripts/phone/ui/ui.gd")
const Adapter = preload("res://scripts/phone/dialogic_adapter.gd")
const PAGES := {
	"camera": preload("res://scenes/phone/camera.tscn"),
	"games": preload("res://scenes/phone/minigame.tscn"),
	"home": preload("res://scenes/phone/home.tscn"),
	"messages": preload("res://scenes/phone/messenger.tscn"),
	"chat": preload("res://scenes/phone/chat.tscn"),
	"news": preload("res://scenes/phone/news.tscn"),
	"calls": preload("res://scenes/phone/calls.tscn"),
	"call": preload("res://scenes/phone/call.tscn"),
	"utilities": preload("res://scenes/phone/utilities.tscn")
}
@export var overlay_mode := true
@export var open_on_ready := true
var model = State.new()
var is_open := false
var back_visible := false
var app := "home"
var target := ""
var active_key := ""
var root: Control
var front: Control
var page_holder: Control
var page_background: Panel
var page_node: Control
var back_sprite: TextureRect
var status_bar: HBoxContainer
var toast: Button
var toast_timer := 0.0
var home_line: ColorRect
var adapter
var connecting := false


func configure(hero: String, snapshot: Dictionary = {}) -> bool:
	if is_instance_valid(adapter): adapter.cancel()
	app = "home"
	target = ""
	active_key = ""
	back_visible = false
	toast_timer = 0.0
	if is_instance_valid(toast):
		toast.visible = false
		if toast.has_meta("notice"): toast.remove_meta("notice")
	if not connecting:
		model.changed.connect(_on_changed)
		model.notification_received.connect(_on_notice)
		connecting = true
	var loaded: bool = not snapshot.is_empty() and model.import_state(snapshot, hero)
	if not loaded and not model.new_phone(hero): return false
	if is_node_ready():
		_apply_profile()
		active_key = ""
		_refresh()
	return true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	theme = UI.theme()
	if model.state.is_empty(): configure("artem")
	var backdrop = get_node_or_null("OverlayDim")
	if backdrop == null:
		backdrop = ColorRect.new()
		backdrop.color = Color(0.015, 0.03, 0.045, 0.88)
		backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(backdrop)
	backdrop.visible = overlay_mode
	root = get_node_or_null("Frame")
	if root == null:
		root = preload("res://scenes/phone/components/phone_frame.tscn").instantiate()
		root.name = "Frame"
		add_child(root)
	back_sprite = root.get_node("BackSprite")
	front = root.get_node("Front")
	home_line = root.get_node("Front/Button9/HomeLine")
	page_background = root.get_node("Front/PageBackground")
	page_holder = root.get_node("Front/PageHolder")
	status_bar = root.get_node("Front/StatusBar")
	toast = root.get_node("Toast")
	root.get_node("CloseButton").pressed.connect(close)
	root.get_node("FlipButton").pressed.connect(flip)
	root.get_node("PowerButton").pressed.connect(func():
		if not model.power(not model.state.powered): show_toast("Телефон разряжен", "Нужно зарядить батарею"))
	front.get_node("Button9").pressed.connect(func(): navigate("home"))
	toast.pressed.connect(_toast_clicked)
	for button in [root.get_node("CloseButton"), root.get_node("FlipButton"), toast]: preload("res://scripts/ui/pixel_style.gd").animate_button(button)
	adapter = Adapter.new()
	add_child(adapter)
	adapter.configure(model)
	resized.connect(_fit)
	_fit()
	_apply_profile()
	is_open = open_on_ready
	visible = is_open
	_refresh()


func _fit() -> void:
	if not is_instance_valid(root): return
	var factor: float = clampf(minf((size.x-100)/520.0, (size.y-46)/920.0), 0.35, 1.1)
	root.scale = Vector2.ONE*factor
	root.position = (size-Vector2(448, 904)*factor)/2.0


func _apply_profile() -> void:
	if not is_instance_valid(root): return
	var profile: Dictionary = model.profile()
	var box := UI.style(Color(profile.case_color), 53, 0)
	box.border_color = Color(profile.case_color).lightened(0.25)
	box.set_border_width_all(3)
	front.get_node("CaseBody").add_theme_stylebox_override("panel", box)
	front.get_node("ScreenClip/Wallpaper").texture = load(profile.wallpaper)
	var texture: Texture2D = load(profile.case_sprite)
	var bounds: Dictionary = preload("res://scripts/phone/phone_data.gd").read_json("res://resources/phone/art_bounds.json")
	if bounds.has(profile.id):
		var region: Array = bounds[profile.id].rect
		var atlas := AtlasTexture.new()
		atlas.atlas = texture
		atlas.region = Rect2(region[0], region[1], region[2], region[3])
		back_sprite.texture = atlas
	else: back_sprite.texture = texture


func open(initial_app: String = "home", initial_target: String = "") -> void:
	var was_open := is_open
	is_open = true
	visible = true
	back_visible = false
	if not was_open: opened.emit()
	navigate(initial_app, initial_target)


func close() -> void:
	if not is_open: return
	if model.state.call.status != "idle": model.end_call("declined" if model.state.call.status == "incoming" else "interrupted")
	is_open = false
	visible = false
	model.leave_thread()
	closed.emit()


func flip() -> void:
	back_visible = not back_visible
	front.visible = not back_visible
	back_sprite.visible = back_visible
	toast.visible = false


func navigate(destination: String, argument: String = "") -> void:
	if destination not in ["home", "messages", "chat", "news", "calls", "notifications", "settings", "games", "camera"]: return
	if destination == "chat" and not model.state.threads.has(argument): return
	app = destination
	target = argument
	back_visible = false
	if destination == "chat": model.view_thread(argument)
	else: model.leave_thread()
	if destination == "news" and not argument.is_empty(): model.mark_news_read(argument)
	_refresh()


func back() -> void:
	if back_visible:
		flip()
	elif model.state.call.status != "idle": model.end_call("interrupted")
	elif app == "chat": navigate("messages")
	elif app != "home": navigate("home")
	else: close()


func _on_changed() -> void:
	save_changed.emit(model.export_state())
	if not is_node_ready(): return
	if model.state.call.status == "incoming" and (not is_open or back_visible): open(app, target)
	_refresh()


func _refresh() -> void:
	if not is_instance_valid(page_holder): return
	front.visible = not back_visible
	back_sprite.visible = back_visible
	var selected: String = "off" if not model.state.powered else "call" if model.state.call.status != "idle" else app
	if selected == "off":
		toast.visible = false
		toast_timer = 0.0
	var key: String = selected+":"+(target if selected == "chat" or selected == "news" else str(model.state.call.get("id", "")) if selected == "call" else "")
	if key != active_key:
		active_key = key
		UI.clear(page_holder)
		var scene = PAGES.get(selected, PAGES.utilities)
		page_node = scene.instantiate()
		page_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		page_node.configure(model, selected if selected in ["notifications", "settings", "games", "off"] else target)
		page_node.navigate.connect(navigate)
		if page_node.has_signal("call_requested"): page_node.call_requested.connect(_outgoing)
		page_holder.add_child(page_node)
	elif is_instance_valid(page_node) and page_node.has_method("refresh"): page_node.refresh()
	page_background.visible = selected != "home"
	page_background.add_theme_stylebox_override("panel", UI.style(Color("101a1e") if selected == "off" else UI.PAGE, 32, 0))
	home_line.color = Color(1, 1, 1, 0.7) if selected == "home" else Color("a6b5af")
	UI.clear(status_bar)
	var time := UI.label(model.state.clock, 21, Color.WHITE)
	status_bar.add_child(time)
	var stretch := Control.new()
	stretch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_bar.add_child(stretch)
	if model.state.airplane: status_bar.add_child(UI.icon("plane", Color.WHITE, 19))
	else:
		for i: int in range(4):
			var bar := ColorRect.new()
			bar.custom_minimum_size = Vector2(4, 5+i*4)
			bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			bar.color = Color.WHITE if i<int(model.state.signal) else Color(1, 1, 1, 0.25)
			status_bar.add_child(bar)
	status_bar.add_child(UI.label("%d%%" % int(model.state.battery), 19, Color("f6a6a1") if int(model.state.battery)<10 else Color.WHITE))
	status_bar.visible = model.state.powered
	home_line.visible = model.state.powered
	front.get_node("ScreenClip").visible = model.state.powered
	var audio := get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("phone_ring"): audio.phone_ring(model.state.call.status in ["incoming", "outgoing"])


func _outgoing(contact_id: String) -> void:
	if not model.call_block_reason(contact_id).is_empty():
		show_toast("Человек рядом", model.call_block_reason(contact_id))
		return
	if not model.outgoing_call(contact_id): show_toast("Звонок недоступен", "Нет связи" if not model.online() else "Линия занята")


func _on_notice(item: Dictionary) -> void:
	notification_received.emit(item)
	if is_node_ready() and is_open and not back_visible:
		show_toast(item.title, item.body)
		toast.set_meta("notice", item)
	var audio := get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("phone_notice"): audio.phone_notice()


func show_toast(title: String, body: String) -> void:
	if not is_instance_valid(toast): return
	if toast.has_meta("notice"): toast.remove_meta("notice")
	toast.text = title+"\n"+body.left(85)
	toast.visible = true
	toast_timer = 4.0


func _toast_clicked() -> void:
	var item: Dictionary = toast.get_meta("notice", {})
	toast.visible = false
	if not item.is_empty(): navigate("chat" if item.kind == "message" else "news" if item.kind == "news" else "calls", item.target if item.kind != "call" else "")


func _process(delta: float) -> void:
	model.tick(delta)
	if toast_timer>0:
		toast_timer -= delta
		if toast_timer <= 0 and is_instance_valid(toast): toast.visible = false


func _unhandled_key_input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_cancel"):
		back()
		get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	var audio := get_node_or_null("/root/Audio")
	if audio != null and audio.has_method("phone_ring"): audio.phone_ring(false)
