extends RefCounted
const Story = preload("res://scripts/novel/story_state.gd")
var directory: String
var last_error := ""
var recovered := false


func _init(path: String = "") -> void:
	directory = path
	if directory.is_empty():
		directory = OS.get_executable_path().get_base_dir().path_join("user_data") if OS.has_feature("portable") else "res://user_data"
		# PCK launches use an executable-relative directory, including the portable editor runner.
		if OS.get_cmdline_args().has("--main-pack"): directory = OS.get_executable_path().get_base_dir().path_join("user_data")
		for arg: String in OS.get_cmdline_user_args():
			if arg.begins_with("--data-dir="): directory = arg.trim_prefix("--data-dir=")
	directory = ProjectSettings.globalize_path(directory)
	if DirAccess.make_dir_recursive_absolute(directory) != OK: last_error = "Не удалось создать папку сохранений."


func slot_path(slot: int) -> String:
	return directory.path_join("slot_%d.json" % slot)


func write_json(path: String, data: Dictionary) -> bool:
	last_error = ""
	var temporary := path + ".tmp"
	var file := FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		last_error = "Не удалось записать файл."
		return false
	file.store_string(JSON.stringify(data, "  "))
	file.flush()
	var error := file.get_error()
	file.close()
	if error != OK:
		last_error = "Запись не завершена."
		return false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			if DirAccess.remove_absolute(path + ".bak") != OK:
				last_error = "Не удалось обновить резервную копию."
				return false
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			last_error = "Не удалось сохранить резервную копию."
			return false
	if DirAccess.rename_absolute(temporary, path) != OK:
		if FileAccess.file_exists(path + ".bak"): DirAccess.rename_absolute(path + ".bak", path)
		last_error = "Не удалось завершить запись."
		return false
	return true


func read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path): return {}
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK: return {}
	var value: Variant = parser.data
	return value if value is Dictionary else {}


func save_slot(slot: int, model) -> bool:
	if slot < 1 or slot > 4:
		last_error = "Нет такого слота."
		return false
	var validator = Story.new()
	if not validator.import_state(model.export_state()):
		last_error = "Состояние не прошло проверку."
		return false
	return write_json(slot_path(slot), {"format": 1, "saved_at": Time.get_datetime_string_from_system(), "state": model.export_state()})


func load_slot(slot: int, model) -> bool:
	recovered = false
	if slot < 1 or slot > 4: return false
	for suffix: String in ["", ".bak"]:
		var value := read_json(slot_path(slot) + suffix)
		if value.get("format") == 1 and value.get("state") is Dictionary and model.import_state(value.state):
			recovered = suffix == ".bak"
			last_error = "Восстановлена резервная копия." if recovered else ""
			return true
	last_error = "Сохранение отсутствует или повреждено."
	return false


func slot_label(slot: int) -> String:
	var model = Story.new()
	if not load_slot(slot, model): return "Пусто / недоступно"
	return "%s · акт %d%s" % [model.character(model.state.hero).name, model.state.act, " · копия" if recovered else ""]


func defaults() -> Dictionary:
	return {"version": 1, "settings": {"master": 0.8, "music": 0.6, "ambience": 0.6, "sfx": 0.7, "text_speed": 40.0, "fullscreen": false, "muted": false, "crt": 0.24, "grain": 0.18, "vsync": true, "resolution": "1280x720", "typing_sound": true, "reduced_motion": false}, "unlocked": [], "branches": []}


func valid_profile(value: Dictionary) -> bool:
	if value.get("version") != 1 or not value.get("settings") is Dictionary or not value.get("unlocked") is Array: return false
	for key: String in ["music", "ambience", "sfx", "text_speed"]:
		var v: Variant = value.settings.get(key)
		if not (v is float or v is int) or not is_finite(v): return false
		if float(v) < (10.0 if key == "text_speed" else 0.0) or float(v) > (120.0 if key == "text_speed" else 1.0): return false
	for key: String in ["fullscreen", "muted"]:
		if not value.settings.get(key) is bool: return false
	for key: String in ["master", "crt", "grain"]:
		var number: Variant = value.settings.get(key, defaults().settings[key])
		if not (number is int or number is float) or not is_finite(number) or number<0 or number>1: return false
	if not value.settings.get("vsync", true) is bool or value.settings.get("resolution", "1280x720") not in ["1280x720", "1600x900", "1920x1080"]: return false
	var catalog = Story.new().catalog
	for key: String in ["typing_sound", "reduced_motion"]:
		if value.settings.has(key) and not value.settings[key] is bool: return false
	for id: Variant in value.unlocked:
		if not id is String or not catalog.endings.has(id): return false
	if not value.get("branches", []) is Array: return false
	var story = Story.new()
	var ids: Array = []
	for item: Variant in value.get("branches", []):
		if not item is Dictionary or not item.get("hero") is String or not story.character(item.hero).get("playable", false): return false
		if not item.get("node") is String or not item.get("option") is String: return false
		var node: Dictionary = story.node(item.node)
		var found: bool = item.node == "demo_evening" and item.option in ["walk", "rest"]
		if item.node.begins_with("demo_walk:"):
			var beat: Dictionary = preload("res://scripts/novel/demo_walk.gd").new().nodes.get(item.node.trim_prefix("demo_walk:"), {})
			for option: Dictionary in beat.get("choices", []):
				if option.id == item.option: found = true
		for option: Dictionary in node.get("options", []):
			if option.id == item.option: found = true
		var id: String = item.hero+":"+item.node+":"+item.option
		if not found or id in ids: return false
		ids.append(id)
	return true


func load_profile() -> Dictionary:
	for suffix: String in ["", ".bak"]:
		var value := read_json(directory.path_join("profile.json") + suffix)
		if valid_profile(value):
			var settings: Dictionary = defaults().settings
			settings.merge(value.settings, true)
			value.settings = settings
			if not value.has("branches"): value.branches = []
			return value
	return defaults()


func save_profile(value: Dictionary) -> bool:
	if not valid_profile(value):
		last_error = "Настройки не прошли проверку."
		return false
	return write_json(directory.path_join("profile.json"), value)


func slot_info(slot: int) -> Dictionary:
	var exists := FileAccess.file_exists(slot_path(slot)) or FileAccess.file_exists(slot_path(slot)+".bak")
	if not exists: return {"empty": true, "valid": false}
	var model = Story.new()
	if not load_slot(slot, model): return {"empty": false, "valid": false}
	return {"empty": false, "valid": true, "hero": model.state.hero, "name": model.character(model.state.hero).name, "act": model.state.act}


func delete_slot(slot: int) -> bool:
	if slot<1 or slot>4: return false
	# Only exact, numbered save files in the verified store directory are removed.
	for suffix: String in ["", ".bak", ".tmp"]:
		var path := slot_path(slot)+suffix
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			last_error = "Не удалось удалить сохранение."
			return false
	return true
