extends Node
var content: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/story/home_episode.json"))
const UI = preload("res://scripts/ui/pixel_style.gd")

func render(app) -> void:
	app.page("play")
	app.portraits.clear()
	app.background.texture = app.cached_texture("res://assets/backgrounds/artem_home_morning.png" if app.model.state.hero == "artem" else "res://assets/backgrounds/bedroom_night.png")
	app.get_node("/root/Audio").music("night" if app.model.state.demo.get("finished", false) else "intimate")
	app.get_node("/root/Audio").ambience("")
	app._ensure_phone()
	app.phone_view.set_process(true)
	var phone = app.phone_view.model
	var f: Dictionary = phone.state.flags
	if not f.get("story_morning", false):
		f["story_morning"] = true
		f["home_step"] = "wake"
		phone.state.clock = "10:00"
		var thread: Dictionary = phone.state.threads.meetup
		thread.messages = []
		thread.cursor = ""
		thread.done = true
		thread.unread = 0
		for id: String in phone.state.threads:
			for message: Dictionary in phone.state.threads[id].messages: message.time = "Вчера"
	var step: String = f.get("home_step", "call")
	var returned: bool = f.get("home_returned", false)
	if returned: step = "photos_done" if f.get("photos_sent", false) else "home"
	elif f.get("walk_ready", false): step = "ready" if f.get("ate_breakfast", false) else "eat_after"
	app.set_meta("morning_ui", step)
	var texts: Dictionary = {}
	for id: String in content.lines: texts[id] = content.lines[id][app.model.state.hero]

	var panel = preload("res://scenes/novel/home_view.tscn").instantiate()
	app.page_root.add_child(panel)
	var column: VBoxContainer = panel.get_node("Column/Choices")
	panel.get_node("Column/Title").text = ("Дома · " if returned else "Утро · ")+phone.state.clock
	app.words = panel.get_node("Column/Text")
	app.words.text = texts.get(step, texts.call)
	app.words.visible_characters = 0
	app.reveal = 0
	app.game_actions = {}
	var choices: Array = content.choices.get(step, {}).get(app.model.state.hero, [])
	for item: Array in choices:
		var button := UI.button(item[0], func(): act(app, item[1]))
		column.add_child(button)
		app.game_actions[item[1]] = button
		if not app.game_actions.has("begin"): app.game_actions.begin = button
	preload("res://scripts/ui/game_hud.gd").mount(app)
	phone.changed.emit()
	app.checkpoint()

func act(app, action: String) -> void:
	var phone = app.phone_view.model
	var f: Dictionary = phone.state.flags
	match action:
		"bath", "bed":
			f["home_step"] = action
			phone.state.clock = "10:10"
			render(app)
			if app.model.state.hero == "artem" and not f.get("morning_rung", false):
				f["morning_rung"] = true
				phone.incoming_call("morning_artem", "alyona")
		"call":
			if phone.state.call.status == "idle": phone.outgoing_call("artem" if app.model.state.hero == "alyona" else "alyona", "morning_alyona" if app.model.state.hero == "alyona" else "morning_artem_return")
			app.phone_view.open()
		"eat", "write":
			if action == "eat": f["ate_breakfast"] = true
			f["home_step"] = "chat"
			phone.state.clock = "10:40"
			if not f.get("chat_started", false):
				f["chat_started"] = true
				var thread: Dictionary = phone.state.threads.meetup
				thread.cursor = "prep_"+app.model.state.hero
				thread.done = false
				phone._advance("meetup")
			phone.changed.emit()
			render(app)
		"chat": app.phone_view.open("chat", "meetup")
		"skip": skip(app)
		"photos":
			if app.model.state.hero == "artem": phone.outgoing_call("alyona")
			app.phone_view.open("chat", "meetup" ) if app.model.state.hero == "alyona" else app.phone_view.open()
		"end":
			f["episode_complete"] = true
			phone.changed.emit()
			app.show_demo_result()

func sync(app) -> void:
	if not is_instance_valid(app.phone_view) or not app.model.state.demo.get("morning", false): return
	var phone = app.phone_view.model
	var f: Dictionary = phone.state.flags
	if not f.get("morning_called", false):
		for call: Dictionary in phone.state.call_history:
			if call.definition in ["morning_artem", "morning_alyona", "morning_artem_return"] and call.outcome == "completed":
				f["morning_called"] = true
				f["home_step"] = "breakfast"
				phone.changed.emit()
				break
	if f.get("home_returned", false) and not f.get("photos_sent", false):
		var request_finished := false
		for call: Dictionary in phone.state.call_history:
			if call.definition == "ask_photos" and call.outcome == "completed": request_finished = true
		if (f.get("photos_requested", false) and request_finished) or f.get("send_photos", false):
			f["photos_sent"] = true
			phone._message("meetup", "self" if app.model.state.hero == "alyona" else "contact", "Держи :)", "", "read", "walk_photo")
			phone.state.threads.meetup.done = true
			phone.state.threads.meetup.cursor = ""
			phone.changed.emit()
	if f.get("episode_complete", false): return
	var stage: String = ("photos_done" if f.get("photos_sent", false) else "home") if f.get("home_returned", false) else ("ready" if f.get("ate_breakfast", false) else "eat_after") if f.get("walk_ready", false) else f.get("home_step", "wake")
	if (int(app.model.state.demo.node) == 0 or f.get("home_returned", false)) and app.screen == "play" and not app.phone_view.is_open and app.get_meta("morning_ui", "") != stage: render(app)

func after_walk(app) -> void:
	if not is_instance_valid(app.phone_view): return
	var phone = app.phone_view.model
	var f: Dictionary = phone.state.flags
	if not f.get("story_morning", false) or f.get("home_returned", false): return
	f["walk_followup"] = true
	f["home_returned"] = true
	phone.nearby_contacts.clear()
	phone.state.clock = "20:40"
	phone.state.threads.meetup.done = false
	phone.state.threads.meetup.cursor = "send_offer" if app.model.state.hero == "alyona" else ""
	if app.model.state.hero == "alyona": phone._advance("meetup")
	phone.changed.emit()

func skip(app) -> void:
	var phone = app.phone_view.model
	if not phone.state.flags.get("walk_ready", false) or not phone.state.flags.get("ate_breakfast", false): return
	var layer = preload("res://scenes/novel/time_skip.tscn").instantiate()
	var black: ColorRect = layer.get_node("Black")
	var title: Label = layer.get_node("Black/Title")
	title.add_theme_font_override("font", UI.theme().default_font)
	app.add_child(layer)
	app.transition_running = true
	if DisplayServer.get_name() != "headless":
		black.modulate.a = 0
		await app.create_tween().tween_property(black, "modulate:a", 1.0, .3).finished
		var type_in: Tween = app.create_tween()
		type_in.tween_property(title, "visible_characters", title.text.length(), 1.35)
		await type_in.finished
		await app.get_tree().create_timer(.6).timeout
	phone.state.clock = "18:00"
	phone.state.flags["walk_started"] = true
	phone.state.threads.meetup.done = true
	phone.state.threads.meetup.cursor = ""
	phone.changed.emit()
	app.choose_demo(phone.state.flags.walk_route)
	if DisplayServer.get_name() != "headless": await app.create_tween().tween_property(black, "modulate:a", 0.0, .4).finished
	layer.queue_free()
	app.transition_running = false
