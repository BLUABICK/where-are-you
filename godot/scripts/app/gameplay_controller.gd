extends Node
## Gameplay controller; injected facade owns session state.
var app
const Roster = preload("res://scripts/ui/hero_roster.gd")
const UI = preload("res://scripts/ui/pixel_style.gd")
const Journal = preload("res://scripts/novel/journal.gd")


func show_play() -> void:
	if not app.overlay_stack.is_empty():
		while not app.overlay_stack.is_empty(): app.restore_overlay()
		return
	if app.model.state.is_empty():
		app.show_slots(false)
		return
	if app.model.state.demo.get("morning", false) and int(app.model.state.demo.node) in [0, 2]:
		if int(app.model.state.demo.node) == 2 and is_instance_valid(app.phone_view) and app.phone_view.model.state.flags.get("episode_complete", false):
			app.show_demo_result()
			return
		preload("res://scripts/novel/morning.gd").render(app)
		return
	app.page("play")
	var stage: int = int(app.model.state.demo.node)
	var beat: Dictionary = app.walk.current(app.model.state)
	app.background.texture = app.cached_texture("res://assets/backgrounds/%s.png" % beat.get("background", "embankment_evening"))
	app.portraits.clear()
	get_node("/root/Audio").location(beat.get("background", "embankment_evening"))
	var speaking: String = app.walk.speaker(beat, app.model.state.hero)
	var stage_view = preload("res://scenes/novel/character_stage.tscn").instantiate()
	app.page_root.add_child(stage_view)
	for id: String in beat.get("poses", {}):
		if not Roster.available(id): continue
		var sprite: TextureRect = stage_view.get_node("Left" if id == "artem" else "Right")
		sprite.show()
		var pose: int = int(beat.poses[id])
		var pose_names: Array = preload("res://scripts/ui/character_visuals.gd").POSES
		sprite.texture = app.cached_texture("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id, id, pose, pose_names[pose-1]])
		sprite.modulate = Color.WHITE if speaking in [id, "narrator"] else Color("a7adb8")
		app.portraits[id] = sprite
	preload("res://scripts/ui/game_hud.gd").mount(app)
	var panel = preload("res://scenes/novel/dialogue_view.tscn").instantiate()
	app.page_root.add_child(panel)
	app.content = panel.get_node("Column")
	app.dialogue_panel = panel
	app.speaker_label = panel.get_node("Column/Speaker")
	app.words = panel.get_node("Column/Text")
	var actions = panel.get_node("Column/Choices")
	if stage == 0:
		for option: Dictionary in beat.choices:
			app.game_actions[option.id] = app.add_choice(actions, option.text, option.kind, app.choose_demo.bind(option.id))
	elif stage == 1:
		if beat.has("choices"):
			for option: Dictionary in beat.choices:
				app.game_actions[option.id] = app.add_choice(actions, option.text, option.kind, app.choose_walk.bind(option.id))
		else:
			var next_button = UI.button("Сделать снимок" if beat.get("camera", false) and not app.model.state.get("phone", {}).get("flags", {}).get("shot_"+app.walk.scene_id(app.model.state), false) else "Дальше", app.advance_demo)
			next_button.custom_minimum_size.x = 300
			next_button.size_flags_horizontal = Control.SIZE_SHRINK_END
			actions.add_child(next_button)
			app.game_actions["next" if beat.has("next") else "finish"] = next_button
	else:
		app.add_button(actions, "К выбору сохранения", func(): app.show_slots(false))
	app.set_dialogue(speaking, app.walk.text(beat, app.model.state.hero))
	app.reveal = 0
	app.words.visible_characters = 0
	app.notification = UI.label("", 28, UI.GOLD)
	app.notification.position = Vector2(80, 1040)
	app.page_root.add_child(app.notification)
	if app.feature("phone"):
		app._ensure_phone()
		app.phone_view.model.nearby_contacts.clear()
		for id: String in beat.get("poses", {}):
			if id != app.model.state.hero: app.phone_view.model.nearby_contacts.append(id)
		app.phone_view.set_process(true)


func choose_demo(route: String, kind: String = "action") -> void:
	if route not in ["walk", "rest"] or int(app.model.state.demo.node) != 0: return
	app.model.state.demo.choice_kind = kind
	app.model.state.demo.route = route
	app.model.state.demo.node = 1
	app.model.state.demo.scene = "meet_walk" if route == "walk" else "meet_rest"
	app.model.state.demo.decisions = {}
	app.model.observe("demo_note", app.model.state.hero)
	app.unlock_feature("phone")
	app.checkpoint()
	app.show_play()
	var intro = preload("res://scripts/ui/confirm_overlay.gd").new()
	if app.model.state.demo.get("morning", false):
		intro.free()
		return
	intro.title = "Телефон открыт"
	intro.dialog_text = "Теперь можно открыть телефон кнопкой в правом верхнем углу."
	intro.ok_button_text = "Понятно"
	intro.cancel_visible = false
	app.page_root.add_child(intro)
	intro.confirmed.connect(intro.queue_free)
	intro.canceled.connect(intro.queue_free)
	intro.popup_centered()


func choose_walk(option_id: String) -> void:
	var beat: Dictionary = app.walk.current(app.model.state)
	for option: Dictionary in beat.get("choices", []):
		if option.id != option_id: continue
		if not app.model.state.demo.has("decisions"): app.model.state.demo.decisions = {}
		app.model.state.demo.decisions[app.walk.scene_id(app.model.state)] = option_id
		app.model.state.demo.choice_kind = option.kind
		app.move_walk(option.next)
		return


func advance_demo() -> void:
	if app.words.visible_characters >= 0 and app.words.visible_characters<app.words.get_total_character_count():
		app.reveal = app.words.get_total_character_count()
		app.words.visible_characters = -1
		return
	var beat: Dictionary = app.walk.current(app.model.state)
	if beat.has("choices"): return
	if app.walk.current(app.model.state).get("camera", false) and not app.model.state.get("phone", {}).get("flags", {}).get("shot_"+app.walk.scene_id(app.model.state), false):
		app.open_story_camera()
		return
	if beat.has("next"): app.move_walk(beat.next)
	else: app.finish_demo()


func move_walk(scene_id: String) -> void:
	if not app.walk.nodes.has(scene_id) or int(app.model.state.demo.node) != 1: return
	var before: String = app.walk.current(app.model.state).get("background", "")
	app.model.state.demo.scene = scene_id
	app.checkpoint()
	if app.walk.current(app.model.state).get("background", "") == before: app.show_play()
	else: app.navigate_to(app.show_play)


func finish_demo() -> void:
	if int(app.model.state.demo.node) != 1: return
	app.model.state.demo.node = 2
	app.model.state.demo.finished = true
	preload("res://scripts/novel/morning.gd").after_walk(app)
	app.unlock_feature("journal")
	app.checkpoint()
	app.show_demo_result()


func show_demo_result() -> void:
	if is_instance_valid(app.phone_view) and app.phone_view.model.state.flags.get("story_morning", false) and not app.phone_view.model.state.flags.get("episode_complete", false):
		preload("res://scripts/novel/home_episode.gd").render(app)
		return
	app.page("result", "Вечер у воды")
	app.background.texture = app.cached_texture("res://assets/backgrounds/%s.png" % app.walk.current(app.model.state).get("background", "embankment_evening"))
	if is_instance_valid(app.phone_view) and app.phone_view.model.state.flags.get("home_returned", false): app.background.texture = app.cached_texture("res://assets/backgrounds/artem_home_morning.png" if app.model.state.hero == "artem" else "res://assets/backgrounds/bedroom_night.png")
	app.content.add_child(UI.label("Прогулка закончилась."))
	app.add_button(app.content, "Продолжить", app.show_play)
	app.add_button(app.content, "В меню", app.show_menu)


func show_journal() -> void:
	if not app.feature("journal"): return
	app.page("journal", "Записи")
	for entry: Dictionary in Journal.entries(app.model):
		app.content.add_child(UI.label(entry.title))
		if not entry.id in app.model.state.shared_evidence:
			app.add_button(app.content, "Поделиться", app.share_journal.bind(entry.id))


func share_journal(id: String) -> void:
	app.model.share(id, app.model.state.hero)
	app.checkpoint()
	app.show_journal()


func speaker_color(id: String) -> Color:
	var colors = {"artem": "8ed7c1", "alyona": "c5a7ef", "vadim": "edaf8b", "gleb": "74c9f3", "dasha": "f1b6b8", "alisa": "b9d5a0", "matvey": "8fd1c7", "vanya_senior": "a5bdd5", "vanya_junior": "f3b45f", "yana": "bd8d6d", "ira": "a3d9fa", "varya": "e8a3d1"}
	return Color(colors.get(id, "d7aa67"))


func set_dialogue(id: String, text: String) -> void:
	var color = app.speaker_color(id)
	app.speaker_label.text = "Рассказчик" if id == "narrator" else app.model.character(id).get("name", id)
	app.speaker_label.add_theme_color_override("font_color", color)
	var box = UI.box(Color("101e27"), 24)
	box.border_color = color
	app.dialogue_panel.add_theme_stylebox_override("panel", box)
	app.words.text = text
	app.reveal = 0
	app.words.visible_characters = 0


func open_story_camera() -> void:
	if app.has_meta("story_camera"): return
	app._ensure_phone()
	var camera = preload("res://scenes/phone/camera.tscn").instantiate()
	camera.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var layer = CanvasLayer.new()
	layer.layer = 105
	app.add_child(layer)
	var backdrop = ColorRect.new()
	backdrop.color = Color(0.02, 0.03, 0.05, .97)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(backdrop)
	camera.position = Vector2(700, 110)
	camera.size = Vector2(520, 850)
	camera.theme = preload("res://scripts/phone/ui/ui.gd").theme()
	camera.configure(app.phone_view.model, "story")
	layer.add_child(camera)
	app.set_meta("story_camera", camera)
	camera.navigate.connect(func(_app, _target):
		if camera.captured:
			app.phone_view.model.state.flags["shot_"+app.walk.scene_id(app.model.state)] = true
			app.phone_view.model.changed.emit()
		layer.queue_free()
		app.remove_meta("story_camera")
		app.show_play())

