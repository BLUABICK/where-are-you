extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var app := "notifications"
var list: VBoxContainer
func configure(value, target: String = "") -> void:
 model=value
 app=target
func _ready() -> void:
 var column := UI.column(self)
 var titles := {"notifications":"События","settings":"Настройки","games":"Игры","off":""}
 if app == "off":
  var label := UI.label("Батарея разряжена" if int(model.state.battery)==0 else "Экран выключен",24,Color("778a85"),true)
  label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  label.size_flags_vertical=Control.SIZE_EXPAND_FILL
  column.add_child(label)
  return
 UI.header(column,titles.get(app,""),func(): navigate.emit("home",""))
 list=UI.scroll_list(column)
 refresh()
func refresh() -> void:
 if not is_instance_valid(list): return
 UI.clear(list)
 if app == "settings":
  var toggle := CheckButton.new()
  toggle.text="Авиарежим"
  toggle.button_pressed=model.state.airplane
  toggle.toggled.connect(func(value): model.set_airplane(value))
  list.add_child(toggle)
  list.add_child(UI.label("Заряд: %d%%" % int(model.state.battery),23))
  list.add_child(UI.label("Связь есть" if model.online() else "Подключения к сети нет",21,UI.MUTED,true))
  list.add_child(UI.button("Выключить телефон",func(): model.power(false)))
 elif app == "games":
  list.add_child(UI.label("Здесь появится ваша игра",28,UI.INK,true))
  list.add_child(UI.label("Пока не установлено",22,UI.MUTED))
 else:
  if model.state.notifications.is_empty(): list.add_child(UI.label("Пока всё спокойно",24,UI.MUTED,true))
  for item: Dictionary in model.state.notifications.duplicate(true):
   var card := UI.button(item.title+"\n"+item.body.left(75),func(): navigate.emit("chat" if item.kind == "message" else "news" if item.kind == "news" else "calls",item.target if item.kind != "call" else ""),Color.WHITE)
   card.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   card.add_theme_font_size_override("font_size",21)
   list.add_child(card)
