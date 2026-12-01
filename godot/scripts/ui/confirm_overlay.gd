extends Control
signal confirmed
signal canceled
const UI = preload("res://scripts/ui/pixel_style.gd")
var dialog_text := "":
	set(value):
		dialog_text = value
		if is_instance_valid(body): body.text = value
var title := ""
var ok_button_text := "Продолжить"
var cancel_button_text := "Отмена"
var min_size := Vector2i(650, 330)
var body: Label
var cancel_button: Button
var cancel_visible := true

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 50
	var view = preload("res://scenes/ui/components/confirmation_body.tscn").instantiate()
	add_child(view)
	view.get_node("Center/Panel").add_theme_stylebox_override("panel", UI.box(Color("14262e"), 36))
	view.get_node("Center/Panel/Column/Title").text = title
	body = view.get_node("Center/Panel/Column/Body")
	body.text = dialog_text
	cancel_button = view.get_node("Center/Panel/Column/Actions/Cancel")
	cancel_button.text = cancel_button_text
	cancel_button.visible = cancel_visible
	cancel_button.pressed.connect(func(): hide(); canceled.emit())
	var accept: Button = view.get_node("Center/Panel/Column/Actions/Confirm")
	accept.text = ok_button_text
	accept.pressed.connect(func(): hide(); confirmed.emit())
	UI.animate_button(cancel_button)
	UI.animate_button(accept)
	hide()


func popup_centered() -> void:
	show()
	move_to_front()

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		hide()
		canceled.emit()
		get_viewport().set_input_as_handled()
