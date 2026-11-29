extends Control
signal confirmed
signal canceled
const UI = preload("res://scripts/ui/pixel_style.gd")
var dialog_text := "":
 set(value):
  dialog_text=value
  if is_instance_valid(body): body.text=value
var title := ""
var ok_button_text := "Продолжить"
var cancel_button_text := "Отмена"
var min_size := Vector2i(650,330)
var body: Label
var cancel_button: Button
var cancel_visible := true
func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 z_index=50
 var dim := ColorRect.new()
 dim.color=Color(0.01,0.025,0.04,0.8)
 dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(dim)
 var center := CenterContainer.new()
 center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(center)
 var panel := PanelContainer.new()
 panel.custom_minimum_size=Vector2(650,330)
 panel.add_theme_stylebox_override("panel",UI.box(Color("14262e"),36))
 center.add_child(panel)
 var column := VBoxContainer.new()
 column.add_theme_constant_override("separation",28)
 panel.add_child(column)
 column.add_child(UI.label(title,34,UI.GOLD))
 body=UI.label(dialog_text,30)
 body.custom_minimum_size.x=570
 body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 column.add_child(body)
 var row := HBoxContainer.new()
 row.alignment=BoxContainer.ALIGNMENT_END
 row.add_theme_constant_override("separation",24)
 column.add_child(row)
 cancel_button=UI.button(cancel_button_text,func(): hide(); canceled.emit())
 cancel_button.visible=cancel_visible
 row.add_child(cancel_button)
 row.add_child(UI.button(ok_button_text,func(): hide(); confirmed.emit()))
 hide()
func popup_centered() -> void:
 show()
 move_to_front()
func _input(event: InputEvent) -> void:
 if visible and event.is_action_pressed("ui_cancel"):
  hide()
  canceled.emit()
  get_viewport().set_input_as_handled()
