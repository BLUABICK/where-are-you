extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var unread: Label

func configure(value, _target: String = "") -> void: model = value

func _ready() -> void:
	unread = get_node("%Unread")
	var apps: Array[String] = ["messages", "calls", "news", "notifications", "settings", "games", "camera"]
	var grid = get_node("%GridContainer0")
	for i: int in range(apps.size()):
		var button: Button = grid.get_child(i).get_child(0).get_child(0)
		var destination: String = apps[i]
		button.pressed.connect(func(): navigate.emit(destination, ""))
	refresh()


func refresh() -> void:
	if not is_instance_valid(unread): return
	get_node("Margin/Column/Label1").text = model.state.clock
	get_node("Margin/Column/PanelContainer4/Column/Label0").text = model.profile().name
	var count: int = model.unread_count()
	unread.text = "Новых сообщений: %d" % count if count>0 else "Можно никуда не торопиться"
