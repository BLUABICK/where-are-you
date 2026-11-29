extends VBoxContainer
const UI = preload("res://scripts/ui/pixel_style.gd")
var app
var slot_buttons: Dictionary = {}
var delete_buttons: Dictionary = {}
var confirmation: Control
var pending_delete := 0
func configure(value) -> void: app=value
func _ready() -> void:
 add_theme_constant_override("separation",26)
 custom_minimum_size.y=790
 var center := CenterContainer.new()
 center.custom_minimum_size.y=790
 center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 add_child(center)
 var grid := GridContainer.new()
 grid.columns=2
 grid.add_theme_constant_override("h_separation",30)
 grid.add_theme_constant_override("v_separation",30)
 center.add_child(grid)
 for slot: int in range(1,5):
  var info: Dictionary = app.store.slot_info(slot)
  var panel := PanelContainer.new()
  panel.custom_minimum_size=Vector2(760,310)
  panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  grid.add_child(panel)
  var column := VBoxContainer.new()
  column.add_theme_constant_override("separation",18)
  panel.add_child(column)
  column.add_child(UI.label("%02d" % slot,28,UI.GOLD))
  column.add_child(UI.label("Пусто" if info.empty else info.name if info.valid else "Не удалось прочитать",46))
  column.add_child(UI.label("" if info.empty else "Акт %d" % info.act if info.valid else "Можно удалить эту ячейку",28,UI.MUTED))
  var row := HBoxContainer.new()
  row.add_theme_constant_override("separation",20)
  column.add_child(row)
  var select := UI.button("Начать" if info.empty else "Продолжить",func(): app.navigate_to(func(): app.select_slot(slot)))
  select.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  select.disabled=not info.empty and not info.valid
  row.add_child(select)
  slot_buttons[slot]=select
  if not info.empty:
   var erase := UI.button("Удалить",func(): request_delete(slot))
   row.add_child(erase)
   delete_buttons[slot]=erase
 confirmation=preload("res://scripts/ui/confirm_overlay.gd").new()
 confirmation.title="Удалить сохранение?"
 confirmation.dialog_text="Прогресс в этой ячейке будет удалён."
 confirmation.ok_button_text="Удалить"
 confirmation.cancel_button_text="Отмена"
 confirmation.min_size=Vector2i(580,220)
 confirmation.confirmed.connect(func():
  if app.store.delete_slot(pending_delete):
   if app.active_slot == pending_delete:
    app.active_slot=0
    app.model.state={}
    app.discard_phone()
   app.show_slots(false)
  else: app.notification.text=app.store.last_error)
 confirmation.canceled.connect(func(): pending_delete=0)
 app.page_root.add_child(confirmation)
func request_delete(slot: int) -> void:
 pending_delete=slot
 confirmation.dialog_text="Удалить сохранение %02d?\nВернуть его не получится." % slot
 confirmation.popup_centered()
