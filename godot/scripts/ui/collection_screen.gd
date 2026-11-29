extends VBoxContainer
const UI = preload("res://scripts/ui/pixel_style.gd")
var app
func configure(value) -> void: app=value
func _ready() -> void:
 var tabs := TabContainer.new()
 tabs.custom_minimum_size.y=680
 add_child(tabs)
 for kind: String in ["Ветки","Концовки"]:
  var scroll := ScrollContainer.new()
  scroll.name=kind
  scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
  tabs.add_child(scroll)
  var list := VBoxContainer.new()
  list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  list.add_theme_constant_override("separation",16)
  scroll.add_child(list)
  var items: Array = app.profile.get("branches",[]) if kind == "Ветки" else app.profile.unlocked
  if items.is_empty(): list.add_child(UI.label("Пока пусто",40,UI.MUTED))
  for value: Variant in items:
   var title: String
   if value is String: title=app.model.catalog.endings[value].title
   else:
    var node: Dictionary = app.model.node(value.node)
    title=app.model.character(value.hero).name+" · "+("У воды" if value.option=="walk" else "Тихий вечер") if value.node=="demo_evening" else app.model.character(value.hero).name+" · "+node.get("title",value.node)
    if value.node.begins_with("demo_walk:"):
     title=app.model.character(value.hero).name+" · Прогулка"
     var beat: Dictionary = app.walk.nodes.get(value.node.trim_prefix("demo_walk:"),{})
     for choice: Dictionary in beat.get("choices",[]):
      if choice.id==value.option: title+="\n"+choice.text
    for option: Dictionary in node.get("options",[]):
     if option.id == value.option: title+="\n"+option.get("label",option.get("text",option.id))
   var card := PanelContainer.new()
   list.add_child(card)
   var row := HBoxContainer.new()
   row.add_theme_constant_override("separation",24)
   card.add_child(row)
   var text := UI.label(title,34)
   text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
   text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   row.add_child(text)
   var replay := UI.button("Пересмотр",func(): pass)
   replay.disabled=true
   replay.tooltip_text="Появится после добавления сюжетных сцен"
   row.add_child(replay)
