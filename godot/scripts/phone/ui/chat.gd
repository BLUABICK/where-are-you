extends Control
signal navigate(app: String, target: String)
signal call_requested(contact: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
var model
var thread_id := ""
var messages: VBoxContainer
var options: VBoxContainer
var scroll: ScrollContainer
var hint: Label
var message_count := -1
var choice_key := ""

func configure(value, target: String = "") -> void:
	model = value
	thread_id = target


func _ready() -> void:
	hint = get_node("%Hint")
	messages = get_node("%Messages")
	options = get_node("%Options")
	scroll = get_node("%Scroll")
	get_node("%Header").get_child(0).pressed.connect(func(): navigate.emit("messages", ""))
	var header = get_node("%Header")
	header.get_child(1).text = model.state.threads[thread_id].title
	header.get_child(2).visible = model.can_call(model.state.threads[thread_id].contact)
	header.get_child(2).pressed.connect(func(): call_requested.emit(model.state.threads[thread_id].contact))
	refresh()


func refresh() -> void:
	if not is_instance_valid(messages): return
	var thread: Dictionary = model.state.threads[thread_id]
	hint.text = "Нет связи · история доступна" if not model.online() else "Сообщение отправляется…" if thread.waiting else thread.subtitle
	if message_count != thread.messages.size():
		var old_scroll: int = scroll.scroll_vertical
		var stick: bool = message_count<0 or scroll.get_v_scroll_bar().max_value-scroll.scroll_vertical-scroll.size.y<55
		UI.clear(messages)
		for message: Dictionary in thread.messages: add_message(message)
		message_count = thread.messages.size()
		restore_scroll.call_deferred(old_scroll, stick)
	else:
		for row: Node in messages.get_children():
			if row.has_meta("delivery_label"):
				var message_id: String = row.get_meta("message_id")
				for message: Dictionary in thread.messages:
					if message.id == message_id: row.get_meta("delivery_label").text = stamp(message)
	var available: Array = model.choices(thread_id)
	var key := JSON.stringify([available, thread.waiting, model.online()])
	if key != choice_key:
		choice_key = key
		UI.clear(options)
		for option: Dictionary in available:
			var button := UI.primary(option.text, func(): model.choose(thread_id, option.id), Color(model.profile().accent))
			button.add_theme_font_size_override("font_size", 21)
			options.add_child(button)
		if thread.waiting: options.add_child(UI.label("Доставим, когда появится связь" if not model.online() else "Ожидаем ответ…", 17, UI.MUTED, true))
		elif available.is_empty(): options.add_child(UI.label("История переписки" if thread.done else "", 17, UI.MUTED))


func stamp(message: Dictionary) -> String:
	return message.time + ("  ◷" if message.delivery == "pending" else "  ✓✓" if message.sender == "self" else "")


func add_message(message: Dictionary) -> void:
	var row = preload("res://scenes/phone/components/message_bubble.tscn").instantiate()
	row.configure(model, message, stamp(message))
	messages.add_child(row)


func restore_scroll(previous: int, stick: bool) -> void:
	if is_instance_valid(scroll): scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value) if stick else previous
