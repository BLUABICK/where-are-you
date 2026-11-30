extends Control
const Story = preload("res://scripts/novel/story_state.gd")
const Store = preload("res://scripts/save/save_store.gd")
const Picker = preload("res://scripts/ui/hero_picker.gd")
const Roster = preload("res://scripts/ui/hero_roster.gd")
const UI = preload("res://scripts/ui/pixel_style.gd")
const Journal = preload("res://scripts/novel/journal.gd")
const Phone = preload("res://scripts/novel/phone.gd")
const Outcomes = preload("res://scripts/novel/outcomes.gd")
const PhoneScene = preload("res://scenes/phone/phone.tscn")
const Walk = preload("res://scripts/novel/demo_walk.gd")
var walk = Walk.new()
var portraits: Dictionary = {}
var breath_clock := 0.0
var visual_cache: Dictionary = {}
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
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	theme=UI.theme()
	store=Store.new()
	profile=store.load_profile()
	if get_tree().has_meta("novella_session"):
		model.import_state(get_tree().get_meta("novella_session"))
		active_slot=int(get_tree().get_meta("novella_active_slot",0))
	background=TextureRect.new()
	background.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	shade=ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	page_root=Control.new()
	page_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(page_root)
	transition_layer=CanvasLayer.new()
	transition_layer.layer=110
	add_child(transition_layer)
	curtain=ColorRect.new()
	curtain.color=Color(0.01,0.02,0.03,0)
	curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	transition_layer.add_child(curtain)
	apply_settings()
	get_tree().root.close_requested.connect(checkpoint)
	show_menu()
	if "--verify-build" in OS.get_cmdline_user_args() and not get_tree().has_meta("build_verification_started"):
		get_tree().set_meta("build_verification_started",true)
		build_runner=preload("res://tests/build_smoke.gd").new()
		get_tree().set_meta("build_verifier",build_runner)
		build_runner.run.call_deferred(self)

func page(id: String, title: String = "") -> void:
	if is_instance_valid(phone_view):
		phone_view.close()
		phone_view.set_process(false)
	var overlay_mode: bool = id in ["pause","settings"]
	if overlay_mode:
		overlay_stack.append({"root":page_root,"process_mode":page_root.process_mode,"screen":screen,"content":content,"words":words,"actions":game_actions.duplicate(),"heading":heading,"notification":notification,"reveal":reveal,"focus":get_viewport().gui_get_focus_owner()})
		if get_viewport().gui_get_focus_owner()!=null: get_viewport().gui_get_focus_owner().release_focus()
		page_root.process_mode=Node.PROCESS_MODE_DISABLED
		page_root=Control.new()
		page_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(page_root)
		var dim := ColorRect.new()
		dim.color=Color(0.01,0.02,0.03,0.62)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		page_root.add_child(dim)
	else:
		drop_overlays()
		UI.clear(page_root)
	screen=id
	words=null
	game_actions={}
	content=null
	heading=null
	notification=null

	if not overlay_mode:
		var backdrops := {"menu":"res://assets/ui/menu/title_evening_v2.png","saves":"res://assets/ui/menu/saves_desk.png","heroes":"res://assets/ui/menu/character_studio.png"}
		background.texture=cached_texture(backdrops.get(id,"res://assets/backgrounds/embankment_evening.png"))
		shade.color=Color(0.02,0.04,0.065,0.0 if id=="menu" else 0.12 if id in ["saves","heroes"] else 0.17 if id=="play" else 0.82)
		get_node("/root/Audio").scene(id) if id!="play" else null
	if id in ["menu","play"]: return
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,64)
	page_root.add_child(margin)
	var shell: Panel
	if overlay_mode:
		var extent := Vector2(720,760) if id=="pause" else Vector2(1640,920)
		var origin := (Vector2(1920,1080)-extent)/2.0
		shell=Panel.new()
		shell.position=origin
		shell.size=extent
		shell.add_theme_stylebox_override("panel",UI.box(Color("14262e"),0))
		page_root.add_child(shell)
		page_root.move_child(shell,1)
		margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		margin.position=origin+Vector2(28,28)
		margin.size=extent-Vector2(56,56)
		for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,0)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",24)
	margin.add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation",30)
	column.add_child(header)
	var back := UI.button("< Назад",func(): navigate_to(go_back))
	header.add_child(back)
	if overlay_mode: back.grab_focus()
	heading=UI.label(title,48)
	header.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	content=VBoxContainer.new()
	content.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation",20)
	scroll.add_child(content)
	notification=UI.label("",28,UI.GOLD)
	notification.position=Vector2(70,1005)
	page_root.add_child(notification)
	if overlay_mode and DisplayServer.get_name()!="headless":
		var destination: float = margin.position.x
		margin.position.x=destination+100
		page_root.modulate.a=0.0
		var slide := create_tween().set_parallel(true)
		slide.tween_property(margin,"position:x",destination,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		var shell_destination: float = shell.position.x
		shell.position.x+=100
		slide.tween_property(shell,"position:x",shell_destination,0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		slide.tween_property(page_root,"modulate:a",1.0,0.2)

func cached_texture(path: String) -> Texture2D:
	if not visual_cache.has(path): visual_cache[path]=load(path)
	return visual_cache[path]

func show_menu() -> void:
	checkpoint()
	settings_return="menu"
	page("menu")
	menu_buttons.clear()
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	column.position=Vector2(185,490)
	column.custom_minimum_size.x=400
	column.add_theme_constant_override("separation",20)
	page_root.add_child(column)
	for item: Array in [["Играть",func(): show_slots(false)],["Коллекция",show_gallery],["Настройки",show_settings],["Выйти",func():
		checkpoint()
		get_node("/root/Audio").quit_game()]]:
		var b := UI.button(item[0],func(): navigate_to(item[1]))
		for state_name: String in ["normal","hover","pressed","focus","disabled"]:
			b.add_theme_stylebox_override(state_name,StyleBoxEmpty.new())
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_color_override("font_hover_color",UI.GOLD)
		b.add_theme_color_override("font_focus_color",UI.GOLD)
		b.add_theme_color_override("font_shadow_color",Color("08121b"))
		b.add_theme_constant_override("shadow_offset_x",2)
		b.add_theme_constant_override("shadow_offset_y",2)
		b.add_theme_font_size_override("font_size",46)
		b.custom_minimum_size.y=78
		column.add_child(b)
		menu_buttons[item[0]]=b

func show_slots(_writing: bool = false) -> void:
	page("saves","Играть")
	var slots = preload("res://scenes/ui/save_slots.tscn").instantiate()
	slots.configure(self)
	content.add_child(slots)

func select_slot(slot: int) -> void:
	selected_slot=slot
	var info: Dictionary = store.slot_info(slot)
	if info.empty: show_picker()
	elif info.valid and store.load_slot(slot,model):
		active_slot=slot
		discard_phone()
		show_play()

func show_picker() -> void:
	page("heroes","Выбор персонажа")
	var picker = preload("res://scenes/ui/character_select.tscn").instantiate()
	picker.selected.connect(func(hero): navigate_to(func(): start_game(hero)))
	content.add_child(picker)

func start_game(hero: String, morning: bool = true) -> bool:
	if not Roster.available(hero) or not model.character(hero).get("playable",false): return false
	discard_phone()
	if not model.new_game(hero): return false
	active_slot=selected_slot
	model.state.features={"phone":false,"journal":false}
	model.state.demo.morning=morning
	if morning: model.state.features.phone=true
	checkpoint()
	show_play()
	return true

func feature(id: String) -> bool:
	return not model.state.is_empty() and model.state.get("features",{}).get(id,false)

func unlock_feature(id: String) -> void:
	if model.state.is_empty() or id not in ["phone","journal"]: return
	if not model.state.has("features"): model.state.features={}
	model.state.features[id]=true
	if id=="phone": _ensure_phone()
	checkpoint()

func show_play() -> void:
	if not overlay_stack.is_empty():
		while not overlay_stack.is_empty(): restore_overlay()
		return
	if model.state.is_empty():
		show_slots(false)
		return
	if model.state.demo.get("morning",false) and int(model.state.demo.node) in [0,2]:
		if int(model.state.demo.node)==2 and is_instance_valid(phone_view) and phone_view.model.state.flags.get("episode_complete",false):
			show_demo_result()
			return
		preload("res://scripts/novel/morning.gd").render(self)
		return
	page("play")
	var stage: int = int(model.state.demo.node)
	var beat: Dictionary = walk.current(model.state)
	background.texture=cached_texture("res://assets/backgrounds/%s.png" % beat.get("background","embankment_evening"))
	portraits.clear()
	get_node("/root/Audio").location(beat.get("background","embankment_evening"))
	var speaking: String = walk.speaker(beat,model.state.hero)
	for id: String in beat.get("poses",{}):
		if not Roster.available(id): continue
		var sprite := TextureRect.new()
		var pose: int = int(beat.poses[id])
		var pose_names: Array = preload("res://tests/sprite_lab_data.gd").POSES
		sprite.texture=cached_texture("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,pose,pose_names[pose-1]])
		sprite.position=Vector2(210 if id=="artem" else 1050,50)
		sprite.size=Vector2(620,930)
		sprite.pivot_offset=Vector2(310,930)
		sprite.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		sprite.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sprite.mouse_filter=Control.MOUSE_FILTER_IGNORE
		sprite.modulate=Color.WHITE if speaking in [id,"narrator"] else Color("a7adb8")
		page_root.add_child(sprite)
		portraits[id]=sprite
	preload("res://scripts/ui/game_hud.gd").mount(self)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left=80
	panel.offset_right=-80
	panel.offset_top=-440
	panel.offset_bottom=-35
	panel.add_theme_stylebox_override("panel",UI.box(Color(0.04,0.09,0.12,0.95),24))
	page_root.add_child(panel)
	content=VBoxContainer.new()
	content.add_theme_constant_override("separation",14)
	panel.add_child(content)
	dialogue_panel=panel
	speaker_label=UI.label("",30)
	content.add_child(speaker_label)
	words=RichTextLabel.new()
	words.bbcode_enabled=false
	words.fit_content=true
	words.custom_minimum_size.y=72
	words.add_theme_font_size_override("normal_font_size",32)
	content.add_child(words)
	var actions := VBoxContainer.new()
	actions.add_theme_constant_override("separation",8)
	content.add_child(actions)
	if stage==0:
		for option: Dictionary in beat.choices:
			game_actions[option.id]=add_choice(actions,option.text,option.kind,choose_demo.bind(option.id))
	elif stage==1:
		if beat.has("choices"):
			for option: Dictionary in beat.choices:
				game_actions[option.id]=add_choice(actions,option.text,option.kind,choose_walk.bind(option.id))
		else:
			var next_button := UI.button("Сделать снимок" if beat.get("camera",false) and not model.state.get("phone",{}).get("flags",{}).get("shot_"+walk.scene_id(model.state),false) else "Дальше",advance_demo)
			next_button.custom_minimum_size.x=300
			next_button.size_flags_horizontal=Control.SIZE_SHRINK_END
			actions.add_child(next_button)
			game_actions["next" if beat.has("next") else "finish"]=next_button
	else:
		add_button(actions,"К выбору сохранения",func(): show_slots(false))
	set_dialogue(speaking,walk.text(beat,model.state.hero))
	reveal=0
	words.visible_characters=0
	notification=UI.label("",28,UI.GOLD)
	notification.position=Vector2(80,1040)
	page_root.add_child(notification)
	if feature("phone"):
		_ensure_phone()
		phone_view.model.nearby_contacts.clear()
		for id: String in beat.get("poses",{}):
			if id!=model.state.hero: phone_view.model.nearby_contacts.append(id)
		phone_view.set_process(true)

func add_button(parent: Node, text: String, callback: Callable) -> Button:
	var b := UI.button(text,func(): navigate_to(callback))
	b.pressed.connect(func(): get_node("/root/Audio").tap())
	parent.add_child(b)
	return b

func choose_demo(route: String, kind: String = "action") -> void:
	if route not in ["walk","rest"] or int(model.state.demo.node)!=0: return
	model.state.demo.choice_kind=kind
	model.state.demo.route=route
	model.state.demo.node=1
	model.state.demo.scene="meet_walk" if route=="walk" else "meet_rest"
	model.state.demo.decisions={}
	model.observe("demo_note",model.state.hero)
	unlock_feature("phone")
	checkpoint()
	show_play()
	var intro = preload("res://scripts/ui/confirm_overlay.gd").new()
	if model.state.demo.get("morning",false):
		intro.free()
		return
	intro.title="Телефон открыт"
	intro.dialog_text="Теперь можно открыть телефон кнопкой в правом верхнем углу."
	intro.ok_button_text="Понятно"
	intro.cancel_visible=false
	page_root.add_child(intro)
	intro.confirmed.connect(intro.queue_free)
	intro.canceled.connect(intro.queue_free)
	intro.popup_centered()

func choose_walk(option_id: String) -> void:
	var beat: Dictionary = walk.current(model.state)
	for option: Dictionary in beat.get("choices",[]):
		if option.id!=option_id: continue
		if not model.state.demo.has("decisions"): model.state.demo.decisions={}
		model.state.demo.decisions[walk.scene_id(model.state)]=option_id
		model.state.demo.choice_kind=option.kind
		move_walk(option.next)
		return

func advance_demo() -> void:
	if words.visible_characters>=0 and words.visible_characters<words.get_total_character_count():
		reveal=words.get_total_character_count()
		words.visible_characters=-1
		return
	var beat: Dictionary = walk.current(model.state)
	if beat.has("choices"): return
	if walk.current(model.state).get("camera",false) and not model.state.get("phone",{}).get("flags",{}).get("shot_"+walk.scene_id(model.state),false):
		open_story_camera()
		return
	if beat.has("next"): move_walk(beat.next)
	else: finish_demo()

func move_walk(scene_id: String) -> void:
	if not walk.nodes.has(scene_id) or int(model.state.demo.node)!=1: return
	var before: String = walk.current(model.state).get("background","")
	model.state.demo.scene=scene_id
	checkpoint()
	if walk.current(model.state).get("background","")==before: show_play()
	else: navigate_to(show_play)

func finish_demo() -> void:
	if int(model.state.demo.node)!=1: return
	model.state.demo.node=2
	model.state.demo.finished=true
	preload("res://scripts/novel/morning.gd").after_walk(self)
	unlock_feature("journal")
	checkpoint()
	show_demo_result()

func show_demo_result() -> void:
	if is_instance_valid(phone_view) and phone_view.model.state.flags.get("story_morning",false) and not phone_view.model.state.flags.get("episode_complete",false):
		preload("res://scripts/novel/home_episode.gd").render(self)
		return
	page("result","Вечер у воды")
	background.texture=cached_texture("res://assets/backgrounds/%s.png" % walk.current(model.state).get("background","embankment_evening"))
	if is_instance_valid(phone_view) and phone_view.model.state.flags.get("home_returned",false): background.texture=cached_texture("res://assets/backgrounds/artem_home_morning.png" if model.state.hero=="artem" else "res://assets/backgrounds/bedroom_night.png")
	content.add_child(UI.label("Прогулка закончилась."))
	add_button(content,"Продолжить",show_play)
	add_button(content,"В меню",show_menu)

func checkpoint() -> bool:
	if model.state.is_empty(): return true
	var candidate: Dictionary = profile.duplicate(true)
	if not candidate.has("branches"): candidate.branches=[]
	if not model.state.demo.route.is_empty():
		var seen := {"hero":model.state.hero,"node":"demo_evening","option":model.state.demo.route}
		if not seen in candidate.branches: candidate.branches.append(seen)
	for beat_id: String in model.state.demo.get("decisions",{}):
		var seen := {"hero":model.state.hero,"node":"demo_walk:"+beat_id,"option":model.state.demo.decisions[beat_id]}
		if not seen in candidate.branches: candidate.branches.append(seen)
	for entry: Dictionary in model.state.history:
		if entry.get("actor") != model.state.hero or not entry.has("node") or not entry.has("option"): continue
		var item := {"hero":entry.actor,"node":entry.node,"option":entry.option}
		if not item in candidate.branches: candidate.branches.append(item)
	if candidate != profile:
		if not store.save_profile(candidate): return false
		profile=candidate
	if active_slot>0: return store.save_slot(active_slot,model)
	return true

func show_gallery() -> void:
	page("gallery","Коллекция")
	var view = preload("res://scenes/ui/collection.tscn").instantiate()
	view.configure(self)
	content.add_child(view)

func show_story_result() -> bool:
	var results: Array = Outcomes.conclude(model)
	if results.is_empty(): return false
	var candidate: Dictionary = profile.duplicate(true)
	if not Outcomes.unlock(candidate,model,results) or not store.save_profile(candidate): return false
	profile=candidate
	checkpoint()
	show_gallery()
	return true

func show_journal() -> void:
	if not feature("journal"): return
	page("journal","Записи")
	for entry: Dictionary in Journal.entries(model):
		content.add_child(UI.label(entry.title))
		if not entry.id in model.state.shared_evidence:
			add_button(content,"Поделиться",share_journal.bind(entry.id))

func share_journal(id: String) -> void:
	model.share(id,model.state.hero)
	checkpoint()
	show_journal()

func show_pause() -> void:
	checkpoint()
	page("pause","Пауза")
	var center := CenterContainer.new()
	center.custom_minimum_size.y=500
	center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	content.add_child(center)
	var column := VBoxContainer.new()
	column.custom_minimum_size.x=420
	column.add_theme_constant_override("separation",22)
	center.add_child(column)
	for item: Array in [["Продолжить",show_play],["Сохранить",func():
		notification.text="Сохранено" if checkpoint() else store.last_error],["Настройки",open_settings_from_pause],["В меню",show_menu]]: add_button(column,item[0],item[1])

func open_settings_from_pause() -> void:
	settings_return="play"
	show_settings()

func show_settings() -> void:
	page("settings","Настройки")
	var view = preload("res://scenes/ui/settings.tscn").instantiate()
	view.configure(self)
	content.add_child(view)

func update_setting(key: String, value: Variant) -> void:
	if not profile.settings.has(key): return
	var candidate: Dictionary = profile.duplicate(true)
	candidate.settings[key]=value
	if store.save_profile(candidate):
		profile=candidate
		apply_settings()
	elif is_instance_valid(notification): notification.text=store.last_error

func apply_settings() -> void:
	get_tree().root.set_meta("reduced_motion",profile.settings.get("reduced_motion",false))
	get_node("/root/Audio").settings(profile.settings)
	get_node("/root/Visual").configure(profile.settings)
	if DisplayServer.get_name()=="headless": return
	var target: int = DisplayServer.WINDOW_MODE_FULLSCREEN if profile.settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode()!=target: DisplayServer.window_set_mode(target)
	if target==DisplayServer.WINDOW_MODE_WINDOWED:
		var parts: PackedStringArray = profile.settings.resolution.split("x")
		var desired := Vector2i(int(parts[0]),int(parts[1]))
		if DisplayServer.window_get_size()!=desired:
			DisplayServer.window_set_size(desired)
			var area: Rect2i = DisplayServer.screen_get_usable_rect()
			DisplayServer.window_set_position(area.position+(area.size-desired)/2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if profile.settings.vsync else DisplayServer.VSYNC_DISABLED)

func go_back() -> void:
	if not overlay_stack.is_empty():
		restore_overlay()
		return
	match screen:
		"heroes": show_slots(false)
		"settings": show_play() if settings_return=="play" and not model.state.is_empty() else show_menu()
		"journal","pause": show_play()
		"play": show_pause()
		_: show_menu()

func open_lab() -> void:
	checkpoint()
	get_tree().set_meta("novella_session",model.export_state())
	get_tree().set_meta("novella_active_slot",active_slot)
	get_tree().change_scene_to_file("res://tests/sprite_lab.tscn")

func discard_phone() -> void:
	if not is_instance_valid(phone_view): return
	remove_child(phone_view)
	phone_view.queue_free()
	phone_view=null

func _process(delta: float) -> void:
	if screen in ["play","phone"] and not model.state.is_empty(): preload("res://scripts/novel/morning.gd").sync(self)
	if phone_save_delay>=0:
		phone_save_delay-=delta
		if phone_save_delay<0: checkpoint()
	if not overlay_stack.is_empty(): return
	if is_instance_valid(phone_view) and phone_view.is_open: return
	breath_clock+=delta
	for id: String in portraits:
		var sprite = portraits[id]
		if not is_instance_valid(sprite): continue
		var wave: float = sin(breath_clock*1.65+(0.9 if id=="alyona" else 0.0))
		sprite.scale=Vector2.ONE if profile.settings.get("reduced_motion",false) else Vector2(1.0+wave*.001,1.0+wave*.0025)
	if is_instance_valid(words):
		var before: int = words.visible_characters
		reveal+=delta*float(profile.settings.text_speed)
		words.visible_characters=int(reveal)
		var after: int = words.visible_characters
		if before>=0 and after>before and after<=words.get_total_character_count() and after-before<5:
			if not words.text.substr(maxi(0,after-1),1).strip_edges().is_empty(): get_node("/root/Audio").type_tick()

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
	if event is InputEventKey and event.pressed and event.keycode==KEY_SPACE and is_instance_valid(words):
		reveal=words.get_total_character_count()
		words.visible_characters=-1
		get_viewport().set_input_as_handled()

func _ensure_phone(force: bool = false) -> void:
	if model.state.is_empty() or not feature("phone"): return
	if is_instance_valid(phone_view):
		if not force and phone_view.model.state.hero == model.state.hero: return
		phone_view.save_changed.disconnect(_store_phone_snapshot)
		phone_view.opened.disconnect(_phone_opened)
		phone_view.closed.disconnect(_phone_closed)
		phone_view.notification_received.disconnect(_phone_notice)
		remove_child(phone_view)
		phone_view.queue_free()
	phone_view=PhoneScene.instantiate()
	phone_view.open_on_ready=false
	phone_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	phone_view.configure(model.state.hero,model.state.get("phone",{}))
	add_child(phone_view)
	phone_view.save_changed.connect(_store_phone_snapshot)
	phone_view.opened.connect(_phone_opened)
	phone_view.closed.connect(_phone_closed)
	phone_view.notification_received.connect(_phone_notice)
	model.state.phone=phone_view.model.export_state()

func _store_phone_snapshot(snapshot: Dictionary) -> void:
	if not model.state.is_empty() and snapshot.get("hero") == model.state.hero:
		model.state.phone=snapshot
		phone_save_delay=0.5

func _phone_opened() -> void:
	if screen not in ["play","phone"]:
		phone_view.close()
		return
	if screen != "phone": phone_return_screen=screen
	screen="phone"

func _phone_closed() -> void:
	screen=phone_return_screen

func _phone_notice(item: Dictionary) -> void:
	if is_instance_valid(notification) and not phone_view.is_open: notification.text=item.title+": "+item.body.left(90)

func show_phone(tab: String = "home") -> void:
	if model.state.is_empty() or not feature("phone") or screen not in ["play","phone"]: return
	_ensure_phone()
	if background.texture!=null: phone_view.model.state.flags["camera_scene"]=background.texture.resource_path
	if tab == "company": phone_view.open("chat","company")
	elif tab == "personal":
		var relative: Array = Phone.private_threads(model)
		var id: String = relative[0].id if not relative.is_empty() else ""
		phone_view.open("chat",id) if not id.is_empty() else phone_view.open("messages")
	else: phone_view.open("home")

func deliver_phone_event(event_id: String) -> bool:
	if model.state.is_empty() or not feature("phone") or screen not in ["play","phone"]: return false
	_ensure_phone()
	return phone_view.model.inject_event(event_id)


func add_choice(parent: Node, text: String, kind: String, action: Callable) -> Button:
	var caption: String = "«"+text+"»" if kind=="speech" else text
	var b := UI.button(caption,action)
	parent.add_child(b)
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y=48
	b.add_theme_font_size_override("font_size",28)
	b.add_theme_color_override("font_color",UI.INK if kind=="speech" else UI.MUTED)
	b.tooltip_text="Сказать" if kind=="speech" else "Сделать"
	b.set_meta("choice_kind",kind)
	return b

func speaker_color(id: String) -> Color:
	var colors := {"artem":"8ed7c1","alyona":"c5a7ef","vadim":"edaf8b","gleb":"74c9f3","dasha":"f1b6b8","alisa":"b9d5a0","matvey":"8fd1c7","vanya_senior":"a5bdd5","vanya_junior":"f3b45f","yana":"bd8d6d","ira":"a3d9fa","varya":"e8a3d1"}
	return Color(colors.get(id,"d7aa67"))

func set_dialogue(id: String, text: String) -> void:
	var color := speaker_color(id)
	speaker_label.text="Рассказчик" if id=="narrator" else model.character(id).get("name",id)
	speaker_label.add_theme_color_override("font_color",color)
	var box := UI.box(Color("101e27"),24)
	box.border_color=color
	dialogue_panel.add_theme_stylebox_override("panel",box)
	words.text=text
	reveal=0
	words.visible_characters=0

func restore_overlay() -> void:
	if overlay_stack.is_empty(): return
	var old := page_root
	var state: Dictionary = overlay_stack.pop_back()
	page_root=state.root
	page_root.process_mode=state.process_mode
	screen=state.screen
	content=state.content
	words=state.words
	game_actions=state.actions
	heading=state.heading
	notification=state.notification
	reveal=state.reveal
	if is_instance_valid(phone_view): phone_view.set_process(screen=="play")
	if is_instance_valid(state.get("focus")): state.focus.grab_focus()
	if DisplayServer.get_name()=="headless": old.queue_free()
	else:
		var exit := create_tween().set_parallel(true)
		exit.tween_property(old,"position:x",100.0,0.18)
		exit.tween_property(old,"modulate:a",0.0,0.18)
		exit.chain().tween_callback(old.queue_free)

func drop_overlays() -> void:
	while not overlay_stack.is_empty():
		var old := page_root
		var state: Dictionary = overlay_stack.pop_back()
		page_root=state.root
		page_root.process_mode=state.process_mode
		old.queue_free()

func navigate_to(action: Callable) -> void:
	if DisplayServer.get_name()=="headless":
		action.call()
		return
	if transition_running: return
	# Overlay panels own their slide animation; returning from them preserves the scene.
	if action.get_method() in ["show_pause","show_settings","open_settings_from_pause","show_play","go_back"] and (action.get_method() in ["show_pause","show_settings","open_settings_from_pause"] or not overlay_stack.is_empty()):
		action.call()
		return
	transition_running=true
	curtain.mouse_filter=Control.MOUSE_FILTER_STOP
	var fade := create_tween()
	fade.tween_property(curtain,"color:a",1.0,0.15)
	await fade.finished
	action.call()
	await get_tree().process_frame
	fade=create_tween()
	fade.tween_property(curtain,"color:a",0.0,0.22)
	await fade.finished
	curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	transition_running=false

func open_story_camera() -> void:
	if has_meta("story_camera"): return
	_ensure_phone()
	var camera = preload("res://scenes/phone/camera.tscn").instantiate()
	camera.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	var layer := CanvasLayer.new()
	layer.layer=105
	add_child(layer)
	var backdrop := ColorRect.new()
	backdrop.color=Color(0.02,0.03,0.05,.97)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(backdrop)
	camera.position=Vector2(700,110)
	camera.size=Vector2(520,850)
	camera.theme=preload("res://scripts/phone/ui/ui.gd").theme()
	camera.configure(phone_view.model,"story")
	layer.add_child(camera)
	set_meta("story_camera",camera)
	camera.navigate.connect(func(_app,_target):
		if camera.captured:
			phone_view.model.state.flags["shot_"+walk.scene_id(model.state)]=true
			phone_view.model.changed.emit()
		layer.queue_free()
		remove_meta("story_camera")
		show_play())
