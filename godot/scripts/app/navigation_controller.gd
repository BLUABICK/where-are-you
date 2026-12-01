extends Node
## Navigation controller; injected facade owns session state.
var app
const UI = preload("res://scripts/ui/pixel_style.gd")


func page(id: String, title: String = "") -> void:
	if is_instance_valid(app.phone_view):
		app.phone_view.close()
		app.phone_view.set_process(false)
	var overlay_mode: bool = id in ["pause", "settings"]
	if overlay_mode:
		app.overlay_stack.append({"root": app.page_root, "process_mode": app.page_root.process_mode, "screen": app.screen, "content": app.content, "words": app.words, "actions": app.game_actions.duplicate(), "heading": app.heading, "notification": app.notification, "reveal": app.reveal, "focus": app.get_viewport().gui_get_focus_owner()})
		if app.get_viewport().gui_get_focus_owner() != null: app.get_viewport().gui_get_focus_owner().release_focus()
		app.page_root.process_mode = Node.PROCESS_MODE_DISABLED
		app.page_root = (preload("res://scenes/ui/pause_overlay.tscn") if id == "pause" else preload("res://scenes/ui/settings_overlay.tscn")).instantiate()
		app.add_child(app.page_root)
	else:
		app.drop_overlays()
		UI.clear(app.page_root)
	app.screen = id
	app.words = null
	app.game_actions = {}
	app.content = null
	app.heading = null
	app.notification = null

	if not overlay_mode:
		var backdrops = {"menu": "res://assets/ui/menu/title_evening_v2.png", "saves": "res://assets/ui/menu/saves_desk.png", "heroes": "res://assets/ui/menu/character_studio.png"}
		app.background.texture = app.cached_texture(backdrops.get(id, "res://assets/backgrounds/embankment_evening.png"))
		app.shade.color = Color(0.02, 0.04, 0.065, 0.0 if id == "menu" else 0.12 if id in ["saves", "heroes"] else 0.17 if id == "play" else 0.82)
		get_node("/root/Audio").scene(id) if id != "play" else null
	if id in ["menu", "play"]: return
	var margin: MarginContainer
	var shell: Panel
	if overlay_mode:
		margin = app.page_root.get_node("Frame")
		shell = app.page_root.get_node("Shell")
		shell.add_theme_stylebox_override("panel", UI.box(Color("14262e"), 0))
	else:
		margin = preload("res://scenes/ui/components/page_frame.tscn").instantiate()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		for side: String in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_"+side, 64)
		app.page_root.add_child(margin)
	var header = margin.get_node("%Header")
	var back: Button = header.get_node("Back")
	UI.animate_button(back)
	back.pressed.connect(func(): app.navigate_to(app.go_back))
	if overlay_mode: back.grab_focus()
	app.heading = header.get_node("Title")
	app.heading.text = title
	app.content = margin.get_node("%Content")
	app.notification = UI.label("", 28, UI.GOLD)
	app.notification.position = Vector2(70, 1005)
	app.page_root.add_child(app.notification)
	if overlay_mode and DisplayServer.get_name() != "headless":
		var destination: float = margin.position.x
		margin.position.x = destination+100
		app.page_root.modulate.a = 0.0
		var slide = create_tween().set_parallel(true)
		slide.tween_property(margin, "position:x", destination, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var shell_destination: float = shell.position.x
		shell.position.x += 100
		slide.tween_property(shell, "position:x", shell_destination, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		slide.tween_property(app.page_root, "modulate:a", 1.0, 0.2)


func show_menu() -> void:
	app.checkpoint()
	app.settings_return = "menu"
	app.page("menu")
	app.menu_buttons.clear()
	var view = preload("res://scenes/ui/main_menu.tscn").instantiate()
	app.page_root.add_child(view)
	var column = view.get_node("Buttons")
	for item: Array in [["Играть", func(): app.show_slots(false)], ["Коллекция", app.show_gallery], ["Настройки", app.show_settings], ["Выйти", func():
		app.checkpoint()
		get_node("/root/Audio").quit_game()]]:
		var b: Button = column.get_child(app.menu_buttons.size())
		UI.animate_button(b)
		b.pressed.connect(func(): app.navigate_to(item[1]))
		app.menu_buttons[item[0]] = b


func show_slots(_writing: bool = false) -> void:
	app.page("saves", "Играть")
	var slots = preload("res://scenes/ui/save_slots.tscn").instantiate()
	slots.configure(app)
	app.content.add_child(slots)


func show_picker() -> void:
	app.page("heroes", "Выбор персонажа")
	var picker = preload("res://scenes/ui/character_select.tscn").instantiate()
	picker.selected.connect(func(hero): app.navigate_to(func(): app.start_game(hero)))
	app.content.add_child(picker)


func show_gallery() -> void:
	app.page("gallery", "Коллекция")
	var view = preload("res://scenes/ui/collection.tscn").instantiate()
	view.configure(app)
	app.content.add_child(view)


func show_pause() -> void:
	app.checkpoint()
	app.page("pause", "Пауза")
	var view = preload("res://scenes/ui/pause_menu.tscn").instantiate()
	app.content.add_child(view)
	var buttons = view.get_node("Buttons")
	var callbacks: Array[Callable] = [app.show_play, func():
		app.notification.text = "Сохранено" if app.checkpoint() else app.store.last_error, app.open_settings_from_pause, app.show_menu]
	for index: int in range(callbacks.size()):
		var button: Button = buttons.get_child(index)
		UI.animate_button(button)
		button.pressed.connect(func(): app.navigate_to(callbacks[index]))
		button.pressed.connect(func(): get_node("/root/Audio").tap())


func open_settings_from_pause() -> void:
	app.settings_return = "play"
	app.show_settings()


func show_settings() -> void:
	app.page("settings", "Настройки")
	var view = preload("res://scenes/ui/settings.tscn").instantiate()
	view.configure(app)
	app.content.add_child(view)


func go_back() -> void:
	if not app.overlay_stack.is_empty():
		app.restore_overlay()
		return
	match app.screen:
		"heroes": app.show_slots(false)
		"settings": app.show_play() if app.settings_return == "play" and not app.model.state.is_empty() else app.show_menu()
		"journal", "pause": app.show_play()
		"play": app.show_pause()
		_: app.show_menu()


func restore_overlay() -> void:
	if app.overlay_stack.is_empty(): return
	var old = app.page_root
	var state: Dictionary = app.overlay_stack.pop_back()
	app.page_root = state.root
	app.page_root.process_mode = state.process_mode
	app.screen = state.screen
	app.content = state.content
	app.words = state.words
	app.game_actions = state.actions
	app.heading = state.heading
	app.notification = state.notification
	app.reveal = state.reveal
	if is_instance_valid(app.phone_view): app.phone_view.set_process(app.screen == "play")
	if is_instance_valid(state.get("focus")): state.focus.grab_focus()
	if DisplayServer.get_name() == "headless": old.queue_free()
	else:
		var exit = create_tween().set_parallel(true)
		exit.tween_property(old, "position:x", 100.0, 0.18)
		exit.tween_property(old, "modulate:a", 0.0, 0.18)
		exit.chain().tween_callback(old.queue_free)


func drop_overlays() -> void:
	while not app.overlay_stack.is_empty():
		var old = app.page_root
		var state: Dictionary = app.overlay_stack.pop_back()
		app.page_root = state.root
		app.page_root.process_mode = state.process_mode
		old.queue_free()


func navigate_to(action: Callable) -> void:
	if DisplayServer.get_name() == "headless":
		action.call()
		return
	if app.transition_running: return
	# Overlay panels own their slide animation; returning from them preserves the scene.
	if action.get_method() in ["show_pause", "show_settings", "open_settings_from_pause", "show_play", "go_back"] and (action.get_method() in ["show_pause", "show_settings", "open_settings_from_pause"] or not app.overlay_stack.is_empty()):
		action.call()
		return
	app.transition_running = true
	app.curtain.mouse_filter = Control.MOUSE_FILTER_STOP
	var fade = create_tween()
	fade.tween_property(app.curtain, "color:a", 1.0, 0.15)
	await fade.finished
	action.call()
	await get_tree().process_frame
	fade = create_tween()
	fade.tween_property(app.curtain, "color:a", 0.0, 0.22)
	await fade.finished
	app.curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	app.transition_running = false


