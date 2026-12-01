extends Control
signal navigate(app: String, target: String)
const UI = preload("res://scripts/phone/ui/ui.gd")
const Rules = preload("res://scripts/phone/minigames/rules.gd")
const Board = preload("res://scripts/phone/minigames/board.gd")
var model
var rules = Rules.new()
var board
var status: Label
var hint: Label
var meter: ProgressBar
var start_button: Button
var controls: VBoxContainer
var saved := false
var instructions := ""

func configure(value, _target: String = "") -> void: model = value

func _ready() -> void:
	board = get_node("%Board")
	controls = get_node("%Controls")
	hint = get_node("%Hint")
	meter = get_node("%Meter")
	start_button = get_node("%StartButton")
	status = get_node("%Status")
	var column = get_node("%Column")
	column.get_node("Header/Button0").pressed.connect(func(): navigate.emit("home", ""))
	column.get_node("Header/Label1").text = model.profile().minigame.title
	if model.state.hero not in ["artem", "alyona"]:
		for node in [board, controls, meter, start_button]: node.hide()
		hint.text = "Пока не установлено"
		return
	rules.hero = model.state.hero
	board.rules = rules
	board.touched.connect(touch)
	var photo_controls = controls
	if rules.hero == "artem":
		photo_controls.hide()
		controls = column.get_node("ToastControls")
		meter.hide()
		column.get_node("Label4").hide()
		hint.text = "Два тоста, по две стороны. Нажимай на тост, когда полоска в золотой зоне. Собери 3 завтрака."
		for i: int in range(2): controls.get_child(0).get_child(i).pressed.connect(act.bind(i))
	else:
		for i: int in range(4):
			var shift: Vector2 = [Vector2(-.05, 0), Vector2(0, -.05), Vector2(0, .05), Vector2(.05, 0)][i]
			controls.get_child(0).get_child(i).pressed.connect(func(): rules.move_frame(rules.frame+shift))
		controls.get_child(1).pressed.connect(act.bind(0))
	instructions = hint.text
	controls.hide()
	start_button.pressed.connect(start)
	refresh()


func start() -> void:
	rules.start(model.state.hero)
	saved = false
	hint.text = instructions
	controls.visible = true
	start_button.visible = false
	refresh()

func touch(point: Vector2) -> void:
	if not rules.running: return
	if rules.hero == "artem": act(0 if point.x<.5 else 1)
	else: rules.move_frame(point)

func act(index: int) -> void:
	var accepted: bool = rules.flip(index) if rules.hero == "artem" else rules.shoot()
	if accepted:
		board.pulse = 1.0
		var audio := get_node_or_null("/root/Audio")
		if audio != null: audio.feedback("success")
	refresh()

func refresh() -> void:
	if not is_instance_valid(status): return
	var key: String = "minigame_best_"+model.state.hero
	if not rules.running and not saved and (rules.served == 6 or rules.round == 3):
		saved = true
		model.state.flags[key] = maxi(int(model.state.flags.get(key, 0)), rules.score)
		model.changed.emit()
		controls.visible = false
		start_button.text = "Ещё раз"
		start_button.visible = true
	status.text = "%s · %d очков\nРекорд: %d" % [("Тосты %d / 6" % rules.served) if rules.hero == "artem" else ("Кадры %d / 3" % rules.round), rules.score, int(model.state.flags.get(key, 0))]
	if not rules.note.is_empty(): hint.text = rules.note
	if is_instance_valid(board): board.queue_redraw()

func _process(delta: float) -> void:
	if not is_instance_valid(board) or not is_visible_in_tree(): return
	if DisplayServer.get_name() != "headless" and not get_window().has_focus(): return
	rules.tick(minf(delta, .1))
	board.pulse = maxf(0, board.pulse-delta*4)
	if is_instance_valid(meter): meter.value = rules.light()*100
	refresh()

func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not rules.running or not event is InputEventKey or event.echo: return
	if event.is_action_pressed("ui_left"):
		if rules.hero == "artem": act(0)
		else: rules.move_frame(rules.frame+Vector2(-.05, 0))
	elif event.is_action_pressed("ui_right"):
		if rules.hero == "artem": act(1)
		else: rules.move_frame(rules.frame+Vector2(.05, 0))
	elif rules.hero == "alyona" and event.is_action_pressed("ui_up"): rules.move_frame(rules.frame+Vector2(0, -.05))
	elif rules.hero == "alyona" and event.is_action_pressed("ui_down"): rules.move_frame(rules.frame+Vector2(0, .05))
	elif rules.hero == "alyona" and event.keycode == KEY_SPACE and event.pressed: act(0)
	else: return
	get_viewport().set_input_as_handled()
