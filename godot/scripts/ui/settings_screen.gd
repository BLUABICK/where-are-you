extends VBoxContainer
const UI = preload("res://scripts/ui/pixel_style.gd")
var app
var sliders: Dictionary = {}
var switches: Dictionary = {}
var values: Dictionary = {}
var sizes: OptionButton

func configure(value) -> void: app = value

func _ready() -> void:
	sizes = get_node("TabContainer0/Изображение/HBoxContainer1/Sizes")
	bind_slider(get_node("TabContainer0/Звук и текст/HBoxContainer0"), "master")
	bind_slider(get_node("TabContainer0/Звук и текст/HBoxContainer1"), "music")
	bind_slider(get_node("TabContainer0/Звук и текст/HBoxContainer2"), "ambience")
	bind_slider(get_node("TabContainer0/Звук и текст/HBoxContainer3"), "sfx")
	bind_slider(get_node("TabContainer0/Звук и текст/HBoxContainer4"), "text_speed")
	bind_toggle(get_node("TabContainer0/Звук и текст/CheckButton5"), "muted")
	bind_toggle(get_node("TabContainer0/Звук и текст/CheckButton6"), "typing_sound")
	bind_toggle(get_node("TabContainer0/Изображение/CheckButton0"), "fullscreen")
	bind_toggle(get_node("TabContainer0/Изображение/CheckButton2"), "vsync")
	bind_toggle(get_node("TabContainer0/Изображение/CheckButton3"), "reduced_motion")
	bind_slider(get_node("TabContainer0/Изображение/HBoxContainer4"), "crt")
	bind_slider(get_node("TabContainer0/Изображение/HBoxContainer5"), "grain")
	sizes.select(["1280x720", "1600x900", "1920x1080"].find(app.profile.settings.resolution))
	sizes.item_selected.connect(func(index): app.update_setting("resolution", sizes.get_item_text(index)))
	get_node("HBoxContainer1/Button0").pressed.connect(reset_defaults)
	get_node("HBoxContainer1/Button2").pressed.connect(show_music_credits)


func reset_defaults() -> void:
	var defaults: Dictionary = app.store.defaults().settings
	app.profile.settings = defaults
	app.store.save_profile(app.profile)
	app.apply_settings()
	for key: String in sliders:
		sliders[key].set_value_no_signal(defaults[key])
		values[key].text = str(int(defaults[key])) if key == "text_speed" else "%d%%" % roundi(defaults[key]*100)
	for key: String in switches: switches[key].set_pressed_no_signal(defaults[key])
	sizes.select(["1280x720", "1600x900", "1920x1080"].find(defaults.resolution))


func show_music_credits() -> void:
	var dialog := AcceptDialog.new()
	dialog.title = "Музыка и авторы"
	dialog.min_size = Vector2i(1080, 680)
	var text := RichTextLabel.new()
	text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	text.offset_left = 24
	text.offset_top = 20
	text.offset_right = -24
	text.offset_bottom = -90
	text.add_theme_font_size_override("normal_font_size", 28)
	text.text = FileAccess.get_file_as_string("res://resources/audio/CREDITS.txt")
	dialog.add_child(text)
	dialog.close_requested.connect(dialog.queue_free)
	dialog.confirmed.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func bind_slider(row: HBoxContainer, key: String) -> void:
	var slider: HSlider = row.get_child(1)
	var number: Label = row.get_child(2)
	slider.set_value_no_signal(app.profile.settings[key])
	number.text = str(int(slider.value)) if key == "text_speed" else "%d%%" % roundi(slider.value*100)
	slider.value_changed.connect(func(value):
		number.text = str(int(value)) if key == "text_speed" else "%d%%" % roundi(value*100)
		app.update_setting(key, value))
	sliders[key] = slider
	values[key] = number

func bind_toggle(toggle: CheckButton, key: String) -> void:
	toggle.set_pressed_no_signal(app.profile.settings[key])
	toggle.toggled.connect(func(value): app.update_setting(key, value))
	switches[key] = toggle
