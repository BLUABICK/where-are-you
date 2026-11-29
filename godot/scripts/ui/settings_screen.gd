extends VBoxContainer
const UI = preload("res://scripts/ui/pixel_style.gd")
var app
var sliders: Dictionary = {}
var switches: Dictionary = {}
var values: Dictionary = {}
var sizes: OptionButton
func configure(value) -> void: app=value
func _ready() -> void:
 add_theme_constant_override("separation",12)
 var tabs := TabContainer.new()
 tabs.size_flags_vertical=Control.SIZE_EXPAND_FILL
 tabs.custom_minimum_size.y=590
 add_child(tabs)
 var sound := VBoxContainer.new()
 sound.name="Звук и текст"
 sound.add_theme_constant_override("separation",12)
 tabs.add_child(sound)
 for pair: Array in [["master","Общая громкость"],["music","Музыка"],["ambience","Окружение"],["sfx","Звуки"],["text_speed","Скорость текста"]]: add_slider(sound,pair[0],pair[1])
 add_toggle(sound,"muted","Без звука")
 add_toggle(sound,"typing_sound","Звук появления текста")
 var picture := VBoxContainer.new()
 picture.name="Изображение"
 picture.add_theme_constant_override("separation",22)
 tabs.add_child(picture)
 add_toggle(picture,"fullscreen","Полный экран")
 var row := HBoxContainer.new()
 picture.add_child(row)
 var label := UI.label("Размер окна")
 label.custom_minimum_size.x=450
 row.add_child(label)
 sizes=OptionButton.new()
 sizes.custom_minimum_size=Vector2(420,64)
 for value: String in ["1280x720","1600x900","1920x1080"]: sizes.add_item(value)
 sizes.select(["1280x720","1600x900","1920x1080"].find(app.profile.settings.resolution))
 sizes.item_selected.connect(func(index): app.update_setting("resolution",sizes.get_item_text(index)))
 row.add_child(sizes)
 add_toggle(picture,"vsync","Вертикальная синхронизация")
 add_toggle(picture,"reduced_motion","Уменьшить анимацию")
 add_slider(picture,"crt","Лёгкий CRT")
 add_slider(picture,"grain","Зерно")
 var footer := HBoxContainer.new()
 footer.add_theme_constant_override("separation",30)
 add_child(footer)
 footer.add_child(UI.button("По умолчанию",reset_defaults))
 footer.add_child(UI.label("Esc — назад    Пробел — показать текст",28,UI.MUTED))
 footer.add_child(UI.button("Музыка и авторы",show_music_credits))

func reset_defaults() -> void:
 var defaults: Dictionary = app.store.defaults().settings
 app.profile.settings=defaults
 app.store.save_profile(app.profile)
 app.apply_settings()
 for key: String in sliders:
  sliders[key].set_value_no_signal(defaults[key])
  values[key].text=str(int(defaults[key])) if key=="text_speed" else "%d%%" % roundi(defaults[key]*100)
 for key: String in switches: switches[key].set_pressed_no_signal(defaults[key])
 sizes.select(["1280x720","1600x900","1920x1080"].find(defaults.resolution))

func show_music_credits() -> void:
 var dialog := AcceptDialog.new()
 dialog.title="Музыка и авторы"
 dialog.min_size=Vector2i(1080,680)
 var text := RichTextLabel.new()
 text.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 text.offset_left=24
 text.offset_top=20
 text.offset_right=-24
 text.offset_bottom=-90
 text.add_theme_font_size_override("normal_font_size",28)
 text.text=FileAccess.get_file_as_string("res://resources/audio/CREDITS.txt")
 dialog.add_child(text)
 dialog.close_requested.connect(dialog.queue_free)
 dialog.confirmed.connect(dialog.queue_free)
 add_child(dialog)
 dialog.popup_centered()
func add_slider(parent: Control, key: String, title: String) -> void:
 var row := HBoxContainer.new()
 row.add_theme_constant_override("separation",20)
 parent.add_child(row)
 var name_label := UI.label(title)
 name_label.custom_minimum_size.x=450
 row.add_child(name_label)
 var slider := HSlider.new()
 slider.custom_minimum_size=Vector2(550,60)
 slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 slider.min_value=10 if key == "text_speed" else 0
 slider.max_value=120 if key == "text_speed" else 1
 slider.step=5 if key == "text_speed" else 0.01
 slider.value=app.profile.settings[key]
 row.add_child(slider)
 var number := UI.label("",32,UI.GOLD)
 number.custom_minimum_size.x=100
 row.add_child(number)
 number.text=str(int(slider.value)) if key == "text_speed" else "%d%%" % roundi(slider.value*100)
 slider.value_changed.connect(func(value):
  number.text=str(int(value)) if key == "text_speed" else "%d%%" % roundi(value*100)
  app.update_setting(key,value))
 sliders[key]=slider
 values[key]=number
func add_toggle(parent: Control, key: String, title: String) -> void:
 var toggle := CheckButton.new()
 toggle.text=title
 toggle.custom_minimum_size.y=62
 toggle.button_pressed=app.profile.settings[key]
 toggle.toggled.connect(func(value): app.update_setting(key,value))
 parent.add_child(toggle)
 switches[key]=toggle
