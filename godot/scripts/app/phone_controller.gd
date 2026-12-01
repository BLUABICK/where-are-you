extends Node
## Phone controller; injected facade owns session state.
var app
const Phone = preload("res://scripts/novel/phone.gd")
const PhoneScene = preload("res://scenes/phone/phone.tscn")


func discard_phone() -> void:
	if not is_instance_valid(app.phone_view): return
	app.remove_child(app.phone_view)
	app.phone_view.queue_free()
	app.phone_view = null


func _ensure_phone(force: bool = false) -> void:
	if app.model.state.is_empty() or not app.feature("phone"): return
	if is_instance_valid(app.phone_view):
		if not force and app.phone_view.model.state.hero == app.model.state.hero: return
		app.phone_view.save_changed.disconnect(app._store_phone_snapshot)
		app.phone_view.opened.disconnect(app._phone_opened)
		app.phone_view.closed.disconnect(app._phone_closed)
		app.phone_view.notification_received.disconnect(app._phone_notice)
		app.remove_child(app.phone_view)
		app.phone_view.queue_free()
	app.phone_view = PhoneScene.instantiate()
	app.phone_view.open_on_ready = false
	app.phone_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	app.phone_view.configure(app.model.state.hero, app.model.state.get("phone", {}))
	app.add_child(app.phone_view)
	app.phone_view.save_changed.connect(app._store_phone_snapshot)
	app.phone_view.opened.connect(app._phone_opened)
	app.phone_view.closed.connect(app._phone_closed)
	app.phone_view.notification_received.connect(app._phone_notice)
	app.model.state.phone = app.phone_view.model.export_state()


func _store_phone_snapshot(snapshot: Dictionary) -> void:
	if not app.model.state.is_empty() and snapshot.get("hero") == app.model.state.hero:
		app.model.state.phone = snapshot
		app.phone_save_delay = 0.5


func _phone_opened() -> void:
	if app.screen not in ["play", "phone"]:
		app.phone_view.close()
		return
	if app.screen != "phone": app.phone_return_screen = app.screen
	app.screen = "phone"


func _phone_closed() -> void:
	app.screen = app.phone_return_screen


func _phone_notice(item: Dictionary) -> void:
	if is_instance_valid(app.notification) and not app.phone_view.is_open: app.notification.text = item.title+": "+item.body.left(90)


func show_phone(tab: String = "home") -> void:
	if app.model.state.is_empty() or not app.feature("phone") or app.screen not in ["play", "phone"]: return
	app._ensure_phone()
	if app.background.texture != null: app.phone_view.model.state.flags["camera_scene"] = app.background.texture.resource_path
	if tab == "company": app.phone_view.open("chat", "company")
	elif tab == "personal":
		var relative: Array = Phone.private_threads(app.model)
		var id: String = relative[0].id if not relative.is_empty() else ""
		app.phone_view.open("chat", id) if not id.is_empty() else app.phone_view.open("messages")
	else: app.phone_view.open("home")


func deliver_phone_event(event_id: String) -> bool:
	if app.model.state.is_empty() or not app.feature("phone") or app.screen not in ["play", "phone"]: return false
	app._ensure_phone()
	return app.phone_view.model.inject_event(event_id)


