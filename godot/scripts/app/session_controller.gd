extends Node
## Session controller; injected facade owns session state.
var app
const Roster = preload("res://scripts/ui/hero_roster.gd")
const Outcomes = preload("res://scripts/novel/outcomes.gd")


func select_slot(slot: int) -> void:
	app.selected_slot = slot
	var info: Dictionary = app.store.slot_info(slot)
	if info.empty: app.show_picker()
	elif info.valid and app.store.load_slot(slot, app.model):
		app.active_slot = slot
		app.discard_phone()
		app.show_play()


func start_game(hero: String, morning: bool = true) -> bool:
	if not Roster.available(hero) or not app.model.character(hero).get("playable", false): return false
	app.discard_phone()
	if not app.model.new_game(hero): return false
	app.active_slot = app.selected_slot
	app.model.state.features = {"phone": false, "journal": false}
	app.model.state.demo.morning = morning
	if morning: app.model.state.features.phone = true
	app.checkpoint()
	app.show_play()
	return true


func feature(id: String) -> bool:
	return not app.model.state.is_empty() and app.model.state.get("features", {}).get(id, false)


func unlock_feature(id: String) -> void:
	if app.model.state.is_empty() or id not in ["phone", "journal"]: return
	if not app.model.state.has("features"): app.model.state.features = {}
	app.model.state.features[id] = true
	if id == "phone": app._ensure_phone()
	app.checkpoint()


func checkpoint() -> bool:
	if app.model.state.is_empty(): return true
	var candidate: Dictionary = app.profile.duplicate(true)
	if not candidate.has("branches"): candidate.branches = []
	if not app.model.state.demo.route.is_empty():
		var seen = {"hero": app.model.state.hero, "node": "demo_evening", "option": app.model.state.demo.route}
		if not seen in candidate.branches: candidate.branches.append(seen)
	for beat_id: String in app.model.state.demo.get("decisions", {}):
		var seen = {"hero": app.model.state.hero, "node": "demo_walk:"+beat_id, "option": app.model.state.demo.decisions[beat_id]}
		if not seen in candidate.branches: candidate.branches.append(seen)
	for entry: Dictionary in app.model.state.history:
		if entry.get("actor") != app.model.state.hero or not entry.has("node") or not entry.has("option"): continue
		var item = {"hero": entry.actor, "node": entry.node, "option": entry.option}
		if not item in candidate.branches: candidate.branches.append(item)
	if candidate != app.profile:
		if not app.store.save_profile(candidate): return false
		app.profile = candidate
	if app.active_slot>0: return app.store.save_slot(app.active_slot, app.model)
	return true


func show_story_result() -> bool:
	var results: Array = Outcomes.conclude(app.model)
	if results.is_empty(): return false
	var candidate: Dictionary = app.profile.duplicate(true)
	if not Outcomes.unlock(candidate, app.model, results) or not app.store.save_profile(candidate): return false
	app.profile = candidate
	app.checkpoint()
	app.show_gallery()
	return true


func update_setting(key: String, value: Variant) -> void:
	if not app.profile.settings.has(key): return
	var candidate: Dictionary = app.profile.duplicate(true)
	candidate.settings[key] = value
	if app.store.save_profile(candidate):
		app.profile = candidate
		app.apply_settings()
	elif is_instance_valid(app.notification): app.notification.text = app.store.last_error


func apply_settings() -> void:
	get_tree().root.set_meta("reduced_motion", app.profile.settings.get("reduced_motion", false))
	get_node("/root/Audio").settings(app.profile.settings)
	get_node("/root/Visual").configure(app.profile.settings)
	if DisplayServer.get_name() == "headless": return
	var target: int = DisplayServer.WINDOW_MODE_FULLSCREEN if app.profile.settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != target: DisplayServer.window_set_mode(target)
	if target == DisplayServer.WINDOW_MODE_WINDOWED:
		var parts: PackedStringArray = app.profile.settings.resolution.split("x")
		var desired = Vector2i(int(parts[0]), int(parts[1]))
		if DisplayServer.window_get_size() != desired:
			DisplayServer.window_set_size(desired)
			var area: Rect2i = DisplayServer.screen_get_usable_rect()
			DisplayServer.window_set_position(area.position+(area.size-desired)/2)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if app.profile.settings.vsync else DisplayServer.VSYNC_DISABLED)


func open_lab() -> void:
	app.checkpoint()
	get_tree().set_meta("novella_session", app.model.export_state())
	get_tree().set_meta("novella_active_slot", app.active_slot)
	get_tree().change_scene_to_file("res://tests/sprite_lab.tscn")


