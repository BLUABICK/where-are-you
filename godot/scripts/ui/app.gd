extends Control
const Story = preload("res://scripts/novel/story_state.gd")
const Store = preload("res://scripts/save/save_store.gd")
const UI = preload("res://scripts/ui/pixel_style.gd")
const Phone = preload("res://scripts/novel/phone.gd")
const Walk = preload("res://scripts/novel/demo_walk.gd")
var walk = Walk.new()
var portraits: Dictionary = {}
var breath_clock := 0.0
var visual_cache: Dictionary = {}
var _navigation: Node
var _session: Node
var _gameplay: Node
var _phone: Node
var home_controller: Node
var model = Story.new()
var store
var profile: Dictionary
var content: VBoxContainer
var heading: Label
var notification: Label
var words: RichTextLabel
var reveal := 0.0
var screen := ""
var build_runner
var phone_view
var phone_return_screen := "play"
var active_slot := 0
var selected_slot := 1
var background: TextureRect
var shade: ColorRect
var page_root: Control
var menu_buttons: Dictionary = {}
var game_actions: Dictionary = {}
var settings_return := "menu"
var phone_save_delay := -1.0
var overlay_stack: Array = []
var curtain: ColorRect
var transition_layer: CanvasLayer
var transition_running := false
var speaker_label: Label
var dialogue_panel: PanelContainer


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	theme = UI.theme()
	store = Store.new()
	profile = store.load_profile()
	if get_tree().has_meta("novella_session"):
		model.import_state(get_tree().get_meta("novella_session"))
		active_slot = int(get_tree().get_meta("novella_active_slot", 0))
	var shell = get_node_or_null("AppShell")
	if shell == null:
		shell = preload("res://scenes/app/app_shell.tscn").instantiate()
		add_child(shell)
	_navigation = shell.get_node("Controllers/Navigation")
	_navigation.app = self
	_session = shell.get_node("Controllers/Session")
	_session.app = self
	_gameplay = shell.get_node("Controllers/Gameplay")
	_gameplay.app = self
	_phone = shell.get_node("Controllers/Phone")
	_phone.app = self
	home_controller = shell.get_node("Controllers/Home")
	background = shell.get_node("Background")
	shade = shell.get_node("Shade")
	page_root = shell.get_node("PageRoot")
	transition_layer = shell.get_node("Transitions")
	curtain = shell.get_node("Transitions/Curtain")
	apply_settings()
	get_tree().root.close_requested.connect(checkpoint)
	show_menu()
	if "--verify-build" in OS.get_cmdline_user_args() and not get_tree().has_meta("build_verification_started"):
		get_tree().set_meta("build_verification_started", true)
		build_runner = preload("res://tests/build_smoke.gd").new()
		get_tree().set_meta("build_verifier", build_runner)
		build_runner.run.call_deferred(self)


func page(id: String, title: String = "") -> void:
	_navigation.page(id, title)


func cached_texture(path: String) -> Texture2D:
	if not visual_cache.has(path): visual_cache[path] = load(path)
	return visual_cache[path]


func show_menu() -> void:
	_navigation.show_menu()


func show_slots(_writing: bool = false) -> void:
	_navigation.show_slots(_writing)


func select_slot(slot: int) -> void:
	_session.select_slot(slot)


func show_picker() -> void:
	_navigation.show_picker()


func start_game(hero: String, morning: bool = true) -> bool:
	return _session.start_game(hero, morning)


func feature(id: String) -> bool:
	return _session.feature(id)


func unlock_feature(id: String) -> void:
	_session.unlock_feature(id)


func show_play() -> void:
	_gameplay.show_play()


func add_button(parent: Node, text: String, callback: Callable) -> Button:
	var b := UI.button(text, func(): navigate_to(callback))
	b.pressed.connect(func(): get_node("/root/Audio").tap())
	parent.add_child(b)
	return b


func choose_demo(route: String, kind: String = "action") -> void:
	_gameplay.choose_demo(route, kind)


func choose_walk(option_id: String) -> void:
	_gameplay.choose_walk(option_id)


func advance_demo() -> void:
	_gameplay.advance_demo()


func move_walk(scene_id: String) -> void:
	_gameplay.move_walk(scene_id)


func finish_demo() -> void:
	_gameplay.finish_demo()


func show_demo_result() -> void:
	_gameplay.show_demo_result()


func checkpoint() -> bool:
	return _session.checkpoint()


func show_gallery() -> void:
	_navigation.show_gallery()


func show_story_result() -> bool:
	return _session.show_story_result()


func show_journal() -> void:
	_gameplay.show_journal()


func share_journal(id: String) -> void:
	_gameplay.share_journal(id)


func show_pause() -> void:
	_navigation.show_pause()


func open_settings_from_pause() -> void:
	_navigation.open_settings_from_pause()


func show_settings() -> void:
	_navigation.show_settings()


func update_setting(key: String, value: Variant) -> void:
	_session.update_setting(key, value)


func apply_settings() -> void:
	_session.apply_settings()


func go_back() -> void:
	_navigation.go_back()


func open_lab() -> void:
	_session.open_lab()


func discard_phone() -> void:
	_phone.discard_phone()


func _process(delta: float) -> void:
	if screen in ["play", "phone"] and not model.state.is_empty(): preload("res://scripts/novel/morning.gd").sync(self)
	if phone_save_delay >= 0:
		phone_save_delay -= delta
		if phone_save_delay<0: checkpoint()
	if not overlay_stack.is_empty(): return
	if is_instance_valid(phone_view) and phone_view.is_open: return
	breath_clock += delta
	for id: String in portraits:
		var sprite = portraits[id]
		if not is_instance_valid(sprite): continue
		var wave: float = sin(breath_clock*1.65+(0.9 if id == "alyona" else 0.0))
		sprite.scale = Vector2.ONE if profile.settings.get("reduced_motion", false) else Vector2(1.0+wave*.001, 1.0+wave*.0025)
	if is_instance_valid(words):
		var before: int = words.visible_characters
		reveal += delta*float(profile.settings.text_speed)
		words.visible_characters = int(reveal)
		var after: int = words.visible_characters
		if before >= 0 and after>before and after <= words.get_total_character_count() and after-before<5:
			if not words.text.substr(maxi(0, after-1), 1).strip_edges().is_empty(): get_node("/root/Audio").type_tick()


func _unhandled_key_input(event: InputEvent) -> void:
	if is_instance_valid(phone_view) and phone_view.is_open: return
	if event.is_action_pressed("ui_cancel"):
		navigate_to(go_back)
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if transition_running:
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(phone_view) and phone_view.is_open: return
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE and is_instance_valid(words):
		reveal = words.get_total_character_count()
		words.visible_characters = -1
		get_viewport().set_input_as_handled()


func _ensure_phone(force: bool = false) -> void:
	_phone._ensure_phone(force)


func _store_phone_snapshot(snapshot: Dictionary) -> void:
	_phone._store_phone_snapshot(snapshot)


func _phone_opened() -> void:
	_phone._phone_opened()


func _phone_closed() -> void:
	_phone._phone_closed()


func _phone_notice(item: Dictionary) -> void:
	_phone._phone_notice(item)


func show_phone(tab: String = "home") -> void:
	_phone.show_phone(tab)


func deliver_phone_event(event_id: String) -> bool:
	return _phone.deliver_phone_event(event_id)


func add_choice(parent: Node, text: String, kind: String, action: Callable) -> Button:
	var caption: String = "«"+text+"»" if kind == "speech" else text
	var b := UI.button(caption, action)
	parent.add_child(b)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 48
	b.add_theme_font_size_override("font_size", 28)
	b.add_theme_color_override("font_color", UI.INK if kind == "speech" else UI.MUTED)
	b.tooltip_text = "Сказать" if kind == "speech" else "Сделать"
	b.set_meta("choice_kind", kind)
	return b


func speaker_color(id: String) -> Color:
	return _gameplay.speaker_color(id)


func set_dialogue(id: String, text: String) -> void:
	_gameplay.set_dialogue(id, text)


func restore_overlay() -> void:
	_navigation.restore_overlay()


func drop_overlays() -> void:
	_navigation.drop_overlays()


func navigate_to(action: Callable) -> void:
	await _navigation.navigate_to(action)


func open_story_camera() -> void:
	_gameplay.open_story_camera()
