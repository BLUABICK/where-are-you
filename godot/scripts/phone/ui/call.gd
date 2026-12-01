extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var status: Label
var caption: Label
var speaker: Label
var prompt: Label
var actions: VBoxContainer
var signature := ""

func configure(value, _target: String = "") -> void: model = value

func _ready() -> void:
	actions = get_node("%Actions")
	caption = get_node("%Caption")
	prompt = get_node("%Prompt")
	speaker = get_node("%Speaker")
	status = get_node("%Status")
	var column = get_node("%Column")
	column.get_child(2).text = model.contact(model.state.call.contact).name
	refresh()


func refresh() -> void:
	if not is_instance_valid(status) or model.state.call.status == "idle": return
	var call: Dictionary = model.state.call
	status.text = "Входящий звонок" if call.status == "incoming" else "Вызов…" if call.status == "outgoing" else "%02d:%02d" % [int(call.elapsed)/60, int(call.elapsed)%60]
	var node: Dictionary = model.call_node()
	var key := str(call.status)+":"+str(call.get("node", ""))
	if key == signature: return
	signature = key
	UI.clear(actions)
	caption.text = ""
	speaker.text = ""
	prompt.visible = call.status == "active" and node.has("choices")
	caption.visible = not prompt.visible
	speaker.visible = not prompt.visible
	if call.status == "incoming": actions.add_child(UI.primary("Принять звонок", func(): model.accept_call(), Color("58ad85")))
	elif call.status == "active":
		if call.definition == "line_busy":
			status.text = "Занято"
			caption.text = "Линия занята. Попробуйте позже."
			actions.add_child(UI.button("Закрыть", func(): model.end_call("failed")))
			return
		var definition: Dictionary = model.data.content.calls[call.definition]
		if definition.kind == "embedded": speaker.text = model.profile().name if node.get("speaker", "contact") == "self" else model.contact(call.contact).name
		if definition.kind == "free": caption.text = "На линии"
		elif definition.kind == "dialogic": caption.text = "Разговор продолжается…"
		elif node.has("choices"):
			caption.text = ""
			for choice: Dictionary in node.choices: actions.add_child(UI.primary(choice.text, func(): model.choose_call(choice.id), Color(model.profile().accent)))
		else:
			caption.text = node.get("text", "")
			actions.add_child(UI.primary("Далее" if node.has("next") else "Попрощаться", func(): model.advance_call(), Color(model.profile().accent)))
	var hangup := UI.button("Отклонить" if call.status == "incoming" else "Завершить звонок", func(): model.end_call("declined" if model.state.call.status == "incoming" else "interrupted"), Color("f0d3d2"))
	hangup.add_theme_color_override("font_color", Color("9d3c43"))
	actions.add_child(hangup)
