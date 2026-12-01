extends Control
const PhoneScene = preload("res://scenes/phone/phone.tscn")
const Model = preload("res://scripts/phone/phone_state.gd")
const Store = preload("res://scripts/save/save_store.gd")
const UI = preload("res://scripts/phone/ui/ui.gd")
var phone
var hero_picker: OptionButton
var scenario_picker: OptionButton
var signal_slider: HSlider
var battery_slider: HSlider
var summary: Label
var event_log: RichTextLabel
var minigame: Label
var states: Dictionary = {}
var ids: Array = []
var store
var log_lines: Array[String] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	theme = UI.theme()
	store = Store.new()
	var background := TextureRect.new()
	background.texture = load("res://assets/backgrounds/embankment_evening.png")
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var shade := ColorRect.new()
	shade.color = Color(0.018, 0.04, 0.06, 0.9)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_"+side, 32)
	add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 36)
	margin.add_child(row)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 600
	panel.add_theme_stylebox_override("panel", UI.style(Color("102530"), 24, 24))
	row.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	panel.add_child(outer)
	outer.add_child(UI.label("Телефоны", 40, Color.WHITE))
	outer.add_child(UI.label("Тестовый стенд · без сюжетных спойлеров", 20, Color("a9c6c4")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var controls := VBoxContainer.new()
	controls.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_theme_constant_override("separation", 15)
	scroll.add_child(controls)
	controls.add_child(UI.label("Перспектива", 20, Color("c4d8d3")))
	hero_picker = OptionButton.new()
	hero_picker.custom_minimum_size.y = 49
	var source = Model.new()
	ids = source.data.profiles.keys()
	for id: String in ids: hero_picker.add_item(source.data.profiles[id].name)
	hero_picker.item_selected.connect(select_hero)
	controls.add_child(hero_picker)
	scenario_picker = OptionButton.new()
	scenario_picker.custom_minimum_size.y = 49
	for title: String in ["Рабочий стол", "Прочитать общий чат", "Ответить без связи", "Входящий звонок", "Уведомления и новости", "Батарея разряжена", "Сообщение от себя", "Автор отрицает сообщение"]: scenario_picker.add_item(title)
	scenario_picker.item_selected.connect(scenario)
	controls.add_child(scenario_picker)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	controls.add_child(grid)
	for action: Array in [["Звонок", "incoming_call"], ["Dialogic", "dialogic_call"], ["Новость", "news_story"], ["От себя", "self_message"], ["«Не писал»", "denied_message"], ["Разряд", "battery_drop"]]:
		var button := UI.button(action[0], func():
			phone.model.inject_event(action[1], true)
			phone.open(phone.app, phone.target)
			log_event(action[0]))
		button.custom_minimum_size.x = 164
		grid.add_child(button)
	grid.add_child(UI.button("Нет сети", func(): phone.model.set_signal(0)))
	grid.add_child(UI.button("Есть сеть", func(): phone.model.set_signal(4)))
	grid.add_child(UI.button("Зарядить", func():
		phone.model.set_battery(85)
		phone.model.power(true)))
	controls.add_child(UI.label("Связь · 0–4", 19, Color("c4d8d3")))
	signal_slider = HSlider.new()
	signal_slider.min_value = 0
	signal_slider.max_value = 4
	signal_slider.step = 1
	signal_slider.value = 4
	signal_slider.value_changed.connect(func(value): phone.model.set_signal(int(value)))
	controls.add_child(signal_slider)
	controls.add_child(UI.label("Батарея · 0–100%", 19, Color("c4d8d3")))
	battery_slider = HSlider.new()
	battery_slider.max_value = 100
	battery_slider.step = 1
	battery_slider.value = 76
	battery_slider.value_changed.connect(func(value): phone.model.set_battery(int(value)))
	controls.add_child(battery_slider)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 10)
	controls.add_child(buttons)
	buttons.add_child(UI.button("Сброс", func():
		states.erase(ids[hero_picker.selected])
		phone.configure(ids[hero_picker.selected])
		phone.open()
		log_event("Телефон сброшен")))
	buttons.add_child(UI.button("Сохранить", save_lab))
	buttons.add_child(UI.button("Загрузить", load_lab))
	summary = UI.label("", 18, Color("a8c4bc"), true)
	controls.add_child(summary)
	minigame = UI.label("", 19, Color("d8dfb9"), true)
	controls.add_child(minigame)
	event_log = RichTextLabel.new()
	event_log.bbcode_enabled = false
	event_log.custom_minimum_size.y = 100
	event_log.add_theme_color_override("default_color", Color("9fb6b1"))
	event_log.add_theme_font_size_override("normal_font_size", 17)
	controls.add_child(event_log)
	controls.add_child(UI.label("Esc — назад в телефоне. Крестик — закрыть.\nКнопка с чехлом справа — обратная сторона.", 18, Color("9fb6b1"), true))
	var return_row := HBoxContainer.new()
	return_row.add_theme_constant_override("separation", 12)
	outer.add_child(return_row)
	return_row.add_child(UI.button("Открыть телефон", func(): phone.open(phone.app, phone.target)))
	return_row.add_child(UI.button("Главная", func(): get_tree().change_scene_to_file("res://scenes/main.tscn")))
	return_row.add_child(UI.button("Отчёт о баге", save_report))
	var stage := Control.new()
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_child(stage)
	phone = PhoneScene.instantiate()
	phone.overlay_mode = false
	phone.open_on_ready = true
	phone.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phone.configure(ids[0])
	stage.add_child(phone)
	phone.save_changed.connect(func(_snapshot): update_summary())
	phone.model.event_applied.connect(func(id): log_event("Событие: "+id))
	phone.model.choice_committed.connect(func(thread_id, node_id, option_id): log_event("Ответ: %s / %s / %s" % [thread_id, node_id, option_id]))
	update_summary()


func select_hero(index: int) -> void:
	if not phone.model.state.is_empty(): states[phone.model.state.hero] = phone.model.export_state()
	var hero: String = ids[index]
	phone.configure(hero, states.get(hero, {}))
	phone.open()
	update_summary()
	log_event("Перспектива: "+phone.model.profile().name)


func scenario(index: int) -> void:
	phone.configure(ids[hero_picker.selected])
	phone.open()
	match index:
		1: phone.navigate("chat", "company")
		2:
			phone.model.set_signal(0)
			phone.navigate("chat", "meetup")
		3: phone.model.incoming_call()
		4:
			phone.model.inject_event("news_story")
			phone.model.inject_event("news_filler")
			phone.navigate("news")
		5: phone.model.set_battery(0)
		6:
			phone.navigate("chat", "meetup")
			phone.model.inject_event("self_message")
		7:
			phone.navigate("chat", "meetup")
			phone.model.inject_event("denied_message")
	update_summary()


func update_summary() -> void:
	if not is_instance_valid(summary) or phone == null: return
	var state: Dictionary = phone.model.state
	summary.text = "%s · заряд %d%% · сеть %d/4\nВ очереди: %d · новых: %d" % [phone.model.profile().name, int(state.battery), int(state.signal), state.outbox.size(), phone.model.unread_count()]
	signal_slider.set_value_no_signal(float(state.signal))
	battery_slider.set_value_no_signal(float(state.battery))
	var game: Dictionary = phone.model.profile().minigame
	minigame.text = ("Игра доступна: «%s»\n%s" if game.implemented else "Миниигра в плане: «%s»\n%s") % [game.title, game.concept]


func log_event(text: String) -> void:
	log_lines.push_front(text)
	if log_lines.size()>5: log_lines.pop_back()
	if is_instance_valid(event_log): event_log.text = "\n".join(log_lines)


func save_lab() -> void:
	var ok: bool = store.write_json(store.directory.path_join("phone_lab.json"), {"version": 1, "hero": phone.model.state.hero, "phone": phone.model.export_state()})
	log_event("Тестовый телефон сохранён" if ok else store.last_error)


func load_lab() -> void:
	var saved: Dictionary = store.read_json(store.directory.path_join("phone_lab.json"))
	if saved.get("version") != 1 or not saved.get("hero") is String or not saved.get("phone") is Dictionary or not Model.valid_snapshot(saved.phone, saved.hero):
		log_event("Тестовое сохранение отсутствует или повреждено")
		return
	var index: int = ids.find(saved.hero)
	if index<0: return
	hero_picker.select(index)
	phone.configure(saved.hero, saved.phone)
	phone.open()
	update_summary()
	log_event("Тестовый телефон загружен")


func save_report() -> void:
	var report := {"version": 1, "engine": Engine.get_version_info().string, "hero": phone.model.state.hero, "screen": phone.app, "target": phone.target, "scenario": scenario_picker.selected, "recent_actions": log_lines.duplicate(), "phone": phone.model.export_state()}
	var path: String = store.directory.path_join("phone_bug_report.json")
	if store.write_json(path, report):
		if DisplayServer.get_name() != "headless": DisplayServer.clipboard_set("Телефон: %s · экран %s/%s · сеть %d · заряд %d%%\nОтчёт: %s\nЧто нажимал: %s\nОжидал: …\nПолучилось: …" % [phone.model.state.hero, phone.app, phone.target, int(phone.model.state.signal), int(phone.model.state.battery), path, " → ".join(log_lines)])
		log_event("Отчёт сохранён; шаблон описания скопирован")
	else: log_event(store.last_error)
