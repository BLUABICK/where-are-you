extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var list: VBoxContainer
func configure(value, _target: String = "") -> void: model=value
func _ready() -> void:
 var column := UI.column(self)
 var header := UI.header(column,"Диалоги",func(): navigate.emit("home",""))
 header.add_child(UI.icon_button("calls",func(): navigate.emit("calls",""),"Звонки"))
 list=UI.scroll_list(column)
 refresh()

func refresh() -> void:
 if not is_instance_valid(list): return
 UI.clear(list)
 for id: String in model.state.threads:
  var thread: Dictionary = model.state.threads[id]
  var button := UI.button("",func(): navigate.emit("chat",id),Color.WHITE)
  button.custom_minimum_size.y=92
  list.add_child(button)
  var margin := MarginContainer.new()
  margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  for side: String in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,12)
  margin.mouse_filter=Control.MOUSE_FILTER_IGNORE
  button.add_child(margin)
  var row := HBoxContainer.new()
  row.mouse_filter=Control.MOUSE_FILTER_IGNORE
  row.add_theme_constant_override("separation",12)
  margin.add_child(row)
  var accent := Color(model.contact(thread.contact).get("accent","8da5a3"))
  row.add_child(UI.avatar(thread.title,accent.darkened(0.15)))
  var stack := VBoxContainer.new()
  stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  stack.mouse_filter=Control.MOUSE_FILTER_IGNORE
  row.add_child(stack)
  var title := UI.label(thread.title,25)
  title.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  stack.add_child(title)
  var preview: String = thread.messages.back().body if not thread.messages.is_empty() else "Начать разговор"
  var text := UI.label(preview,18,UI.MUTED)
  text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  stack.add_child(text)
  var right := VBoxContainer.new()
  right.mouse_filter=Control.MOUSE_FILTER_IGNORE
  row.add_child(right)
  right.add_child(UI.label(model.state.clock,15,UI.MUTED))
  if int(thread.unread)>0:
   var badge := UI.label(str(thread.unread),20,accent.darkened(0.35))
   badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
   right.add_child(badge)
