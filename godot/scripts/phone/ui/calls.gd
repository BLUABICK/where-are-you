extends Control
signal navigate(app: String, target: String)
signal call_requested(contact: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var list: VBoxContainer
var section := "contacts"
var contacts_tab: Button
var history_tab: Button
func configure(value, _target: String = "") -> void: model=value
func _ready() -> void:
 var column := UI.column(self)
 UI.header(column,"Звонки",func(): navigate.emit("home",""))
 var tabs := HBoxContainer.new()
 column.add_child(tabs)
 contacts_tab=UI.button("Контакты",func(): select_section("contacts"))
 history_tab=UI.button("История",func(): select_section("history"))
 tabs.add_child(contacts_tab)
 tabs.add_child(history_tab)
 list=UI.scroll_list(column)
 refresh()
func refresh() -> void:
 if not is_instance_valid(list): return
 UI.clear(list)
 contacts_tab.disabled=section=="contacts"
 history_tab.disabled=section=="history"
 var names := {"completed":"Разговор завершён","missed":"Пропущенный","declined":"Отклонён","failed":"Нет соединения","interrupted":"Звонок прерван"}
 for item: Dictionary in model.state.call_history:
  if section!="history": break
  var text: String = model.contact(item.contact).get("name","Контакт")
  list.add_child(UI.label(text,24))
  list.add_child(UI.label(names.get(item.outcome,"Звонок") + " · " + item.time,17,UI.MUTED))
 if section=="history":
  if model.state.call_history.is_empty(): list.add_child(UI.label("Звонков пока нет",22,UI.MUTED))
  return
 for id: String in model.data.contacts(model.state.hero):
  if not model.can_call(id): continue
  var person: Dictionary = model.contact(id)
  var reason: String = model.call_block_reason(id)
  var button := UI.button(person.name+(" · рядом" if not reason.is_empty() else ""),func(): call_requested.emit(id),Color.WHITE)
  button.disabled=not reason.is_empty()
  button.tooltip_text=reason
  list.add_child(button)
func select_section(value: String) -> void:
 section=value
 refresh()
