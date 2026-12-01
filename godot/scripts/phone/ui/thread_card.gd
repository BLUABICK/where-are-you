extends Button
## A reusable messenger row. Its dimensions and children live in thread_card.tscn.
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var thread_id: String


func configure(value, id: String) -> void:
	model = value
	thread_id = id


func _ready() -> void:
	var thread: Dictionary = model.state.threads[thread_id]
	var accent = Color(model.contact(thread.contact).get("accent", "8da5a3"))
	%Circle.add_theme_stylebox_override("panel", UI.style(accent.darkened(0.15), 27, 0))
	%Initial.text = thread.title.left(1).to_upper()
	%Title.text = thread.title
	%Preview.text = thread.messages.back().body if not thread.messages.is_empty() else "Начать разговор"
	%Clock.text = model.state.clock
	%Unread.visible = int(thread.unread) > 0
	%Unread.text = str(thread.unread)
	%Unread.add_theme_color_override("font_color", accent.darkened(0.35))
	add_theme_stylebox_override("normal", UI.style(Color.WHITE, 3, 12))
	add_theme_stylebox_override("hover", UI.style(Color.WHITE.darkened(0.05), 3, 12))
	add_theme_stylebox_override("pressed", UI.style(Color.WHITE.darkened(0.12), 3, 12))
	preload("res://scripts/ui/pixel_style.gd").animate_button(self)
