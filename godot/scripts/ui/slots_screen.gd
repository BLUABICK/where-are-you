extends VBoxContainer
const UI = preload("res://scripts/ui/pixel_style.gd")
var app
var slot_buttons: Dictionary = {}
var delete_buttons: Dictionary = {}
var confirmation: Control
var pending_delete := 0

func configure(value) -> void: app = value

func _ready() -> void:
	for slot: int in range(1, 5):
		var info: Dictionary = app.store.slot_info(slot)
		var card = get_node("Center/Grid/Slot%d" % slot)
		card.get_node("Column/Number").text = "%02d" % slot
		card.get_node("Column/Title").text = "Пусто" if info.empty else info.name if info.valid else "Не удалось прочитать"
		card.get_node("Column/Summary").text = "" if info.empty else "Акт %d" % info.act if info.valid else "Можно удалить эту ячейку"
		var select: Button = card.get_node("Column/Actions/Select")
		select.text = "Начать" if info.empty else "Продолжить"
		select.disabled = not info.empty and not info.valid
		select.pressed.connect(func(): app.navigate_to(func(): app.select_slot(slot)))
		UI.animate_button(select)
		slot_buttons[slot] = select
		var erase: Button = card.get_node("Column/Actions/Delete")
		erase.visible = not info.empty
		erase.pressed.connect(func(): request_delete(slot))
		UI.animate_button(erase)
		if not info.empty: delete_buttons[slot] = erase
	confirmation = preload("res://scripts/ui/confirm_overlay.gd").new()
	confirmation.title = "Удалить сохранение?"
	confirmation.dialog_text = "Прогресс в этой ячейке будет удалён."
	confirmation.ok_button_text = "Удалить"
	confirmation.cancel_button_text = "Отмена"
	confirmation.min_size = Vector2i(580, 220)
	confirmation.confirmed.connect(func():
		if app.store.delete_slot(pending_delete):
			if app.active_slot == pending_delete:
				app.active_slot = 0
				app.model.state = {}
				app.discard_phone()
			app.show_slots(false)
		else: app.notification.text = app.store.last_error)
	confirmation.canceled.connect(func(): pending_delete = 0)
	app.page_root.add_child(confirmation)

func request_delete(slot: int) -> void:
	pending_delete = slot
	confirmation.dialog_text = "Удалить сохранение %02d?\nВернуть его не получится." % slot
	confirmation.popup_centered()
