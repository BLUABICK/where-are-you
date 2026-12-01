extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var list: VBoxContainer

func configure(value, _target: String = "") -> void: model = value

func _ready() -> void:
	list = get_node("%List")
	get_node("%Header").get_child(0).pressed.connect(func(): navigate.emit("home", ""))
	get_node("%Header").get_child(2).pressed.connect(func(): navigate.emit("calls", ""))
	refresh()


func refresh() -> void:
	if not is_instance_valid(list): return
	UI.clear(list)
	for id: String in model.state.threads:
		var card = preload("res://scenes/phone/components/thread_card.tscn").instantiate()
		card.configure(model, id)
		card.pressed.connect(func(): navigate.emit("chat", id))
		list.add_child(card)
