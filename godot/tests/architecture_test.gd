extends SceneTree
## Assert the scene/model boundary and both supported creation paths.
const App = preload("res://scripts/ui/app.gd")
const MAIN = preload("res://scenes/main.tscn")
const PHONE = preload("res://scenes/phone/phone.tscn")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	# These children must exist before _ready: editor layouts cannot depend on constructors.
	var layouts = {
		"ui/main_menu": "Buttons/Play",
		"ui/save_slots": "Center/Grid/Slot4/Column/Actions/Delete",
		"ui/character_select": "Details/Navigation/StartButton",
		"ui/settings": "TabContainer0/Изображение",
		"ui/pause_menu": "Buttons/Resume",
		"ui/pause_overlay": "Frame/Column/Header",
		"ui/settings_overlay": "Frame/Column/Header",
		"novel/character_stage": "Left",
		"novel/dialogue_view": "Column/Choices",
		"novel/home_view": "Column/Text",
		"novel/time_skip": "Black/Title",
		"phone/phone": "Frame/Front/PageHolder",
		"phone/chat": "Margin/Column/Scroll/Messages",
		"phone/messenger": "Margin/Column/ScrollList/List",
		"phone/calls": "Margin/Column/Tabs/HistoryTab",
		"phone/components/message_bubble": "Bubble/Stack/Attachments",
		"phone/components/thread_card": "Margin/Row/Avatar/Circle"
	}
	for path: String in layouts:
		var packed: PackedScene = load("res://scenes/" + path + ".tscn")
		var view = packed.instantiate()
		assert(view.has_node(layouts[path]), "Missing editor node: " + path)
		view.free()
	var home: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://resources/story/home_episode.json"))
	var actions = ["bath", "bed", "call", "eat", "write", "chat", "skip", "photos", "end"]
	for step: String in home.lines:
		for hero: String in ["artem", "alyona"]:
			assert(home.lines[step][hero] is String)
			assert(home.choices.has(step) and not home.choices[step][hero].is_empty())
			for choice: Array in home.choices[step][hero]:
				assert(choice.size() == 2 and choice[1] in actions)
	var pixel: Theme = load("res://resources/themes/pixel_theme.tres")
	assert(pixel.default_font.has_char("Я".unicode_at(0)))
	for factory in [MAIN, null]:
		var app = factory.instantiate() if factory != null else App.new()
		app.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(app)
		var controllers = app.get_node("AppShell/Controllers")
		assert(controllers.get_child_count() == 5)
		for name: String in ["Navigation", "Session", "Gameplay", "Phone", "Home"]:
			assert(controllers.has_node(name))
		assert(app.start_game("artem", false))
		var base: Control = app.page_root
		app.show_pause()
		app.open_settings_from_pause()
		assert(base.is_inside_tree() and app.overlay_stack.size() == 2)
		app.go_back()
		app.go_back()
		assert(app.page_root == base and app.overlay_stack.is_empty())
		app.free()
	var phone = PHONE.instantiate()
	phone.configure("alyona")
	root.add_child(phone)
	assert(phone.get_child_count() == 3) # Native dim/frame plus the dialogue adapter.
	assert(phone.root == phone.get_node("Frame"))
	phone.free()
	await process_frame
	print("ARCHITECTURE_PASS: native layouts, Cyrillic theme, authored home actions, controllers, legacy creation and nested overlays")
	root.get_node("Audio").quit_game()
