extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var unread: Label
func configure(value, _target: String = "") -> void: model=value
func _ready() -> void:
 var column := UI.column(self,26,12)
 column.add_child(UI.label("Летний вечер",24,Color("e0ede7")))
 column.add_child(UI.label(model.state.clock,78,Color.WHITE))
 column.add_child(UI.label("Калининград",23,Color("dbe8e3")))
 var spacer := Control.new()
 spacer.custom_minimum_size.y=18
 column.add_child(spacer)
 var card := PanelContainer.new()
 card.add_theme_stylebox_override("panel",UI.style(Color(0.06,0.16,0.18,0.64),22,18))
 column.add_child(card)
 var stack := VBoxContainer.new()
 stack.add_theme_constant_override("separation",7)
 card.add_child(stack)
 stack.add_child(UI.label(model.profile().name,26,Color.WHITE))
 unread=UI.label("",20,Color("dfede6"))
 stack.add_child(unread)
 var gap := Control.new()
 gap.custom_minimum_size.y=36
 column.add_child(gap)
 var center := CenterContainer.new()
 column.add_child(center)
 var grid := GridContainer.new()
 grid.columns=3
 grid.add_theme_constant_override("h_separation",22)
 grid.add_theme_constant_override("v_separation",22)
 center.add_child(grid)
 var colors := [Color("58a78e"),Color("6e9b75"),Color("d19a68"),Color("8c9fbd"),Color("7e8f9f"),Color("b39ac4"),Color("718a9e")]
 var apps := [["messages","Чаты"],["calls","Звонки"],["news","Новости"],["notifications","События"],["settings","Настройки"],["games","Игры"],["camera","Камера"]]
 for index: int in range(apps.size()):
  var app: Array = apps[index]
  var item := VBoxContainer.new()
  item.add_theme_constant_override("separation",8)
  grid.add_child(item)
  var button := UI.button("",func(): navigate.emit(app[0],""),colors[index])
  button.custom_minimum_size=Vector2(64,64)
  button.tooltip_text=app[1]
  var glyph := UI.icon(app[0],Color.WHITE,28)
  glyph.position=Vector2(18,18)
  glyph.size=Vector2(28,28)
  button.add_child(glyph)
  var icon_center := CenterContainer.new()
  item.add_child(icon_center)
  button.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
  button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
  icon_center.add_child(button)
  var name_label := UI.label(app[1],18,Color.WHITE)
  name_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  item.add_child(name_label)
 refresh()

func refresh() -> void:
 if not is_instance_valid(unread): return
 var count: int = model.unread_count()
 unread.text="Новых сообщений: %d" % count if count>0 else "Можно никуда не торопиться"
