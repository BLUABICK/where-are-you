extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var article_id := ""
var list: VBoxContainer
func configure(value, target: String = "") -> void:
 model=value
 article_id=target
func _ready() -> void:
 var column := UI.column(self)
 UI.header(column,"Город рядом",func(): navigate.emit("home",""))
 column.add_child(UI.label("Сохранённая лента" if not model.online() else "Новости и маленькие события",17,UI.MUTED))
 list=UI.scroll_list(column)
 refresh()
func refresh() -> void:
 if not is_instance_valid(list): return
 UI.clear(list)
 for article: Dictionary in model.state.news:
  var card := PanelContainer.new()
  card.add_theme_stylebox_override("panel",UI.style(Color.WHITE,20,16))
  list.add_child(card)
  var stack := VBoxContainer.new()
  stack.add_theme_constant_override("separation",10)
  card.add_child(stack)
  stack.add_child(UI.label(article.source + " · " + article.category,16,UI.MUTED))
  stack.add_child(UI.label(article.title,26,UI.INK,true))
  if article_id == article.id:
   stack.add_child(UI.label(article.body,22,UI.INK,true))
  else:
   stack.add_child(UI.button("Открыть" + (" · новое" if not article.read else ""),func():
    article_id=article.id
    model.mark_news_read(article.id)))
