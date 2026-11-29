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
func configure(value, _target: String = "") -> void: model=value
func _ready() -> void:
 var column := UI.column(self,16,10)
 UI.header(column,model.profile().minigame.title,func(): navigate.emit("home",""))
 if model.state.hero not in ["artem","alyona"]:
  column.add_child(UI.label("Пока не установлено",24,UI.MUTED,true))
  return
 rules.hero=model.state.hero
 status=UI.label("",22,UI.INK,true)
 column.add_child(status)
 hint=UI.label("Два тоста, по две стороны. Нажимай на тост, когда полоска в золотой зоне. Собери 3 завтрака." if rules.hero=="artem" else "Перетащи рамку на золотую метку. Дождись света и сделай 3 снимка.",20,UI.MUTED,true)
 column.add_child(hint)
 instructions=hint.text
 board=Board.new()
 board.rules=rules
 board.custom_minimum_size=Vector2(0,280)
 column.add_child(board)
 board.touched.connect(touch)
 if rules.hero=="alyona":
  column.add_child(UI.label("Свет",18,UI.MUTED))
  meter=ProgressBar.new()
  meter.custom_minimum_size.y=14
  meter.show_percentage=false
  column.add_child(meter)
 controls=VBoxContainer.new()
 column.add_child(controls)
 if rules.hero=="artem":
  var row := HBoxContainer.new()
  controls.add_child(row)
  for i: int in range(2):
   var button := UI.button("Левый" if i==0 else "Правый",act.bind(i))
   button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   row.add_child(button)
 else:
  var row := HBoxContainer.new()
  controls.add_child(row)
  for pair: Array in [["←",Vector2(-.05,0)],["↑",Vector2(0,-.05)],["↓",Vector2(0,.05)],["→",Vector2(.05,0)]]:
   var button := UI.button(pair[0],func(): rules.move_frame(rules.frame+pair[1]))
   button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
   row.add_child(button)
  controls.add_child(UI.primary("Снять",act.bind(0),Color(model.profile().accent)))
 start_button=UI.primary("Играть",start,Color(model.profile().accent))
 column.add_child(start_button)
 controls.visible=false
 refresh()
func start() -> void:
 rules.start(model.state.hero)
 saved=false
 hint.text=instructions
 controls.visible=true
 start_button.visible=false
 refresh()
func touch(point: Vector2) -> void:
 if not rules.running: return
 if rules.hero=="artem": act(0 if point.x<.5 else 1)
 else: rules.move_frame(point)
func act(index: int) -> void:
 var accepted: bool = rules.flip(index) if rules.hero=="artem" else rules.shoot()
 if accepted:
  board.pulse=1.0
  var audio := get_node_or_null("/root/Audio")
  if audio!=null: audio.feedback("success")
 refresh()
func refresh() -> void:
 if not is_instance_valid(status): return
 var key: String = "minigame_best_"+model.state.hero
 if not rules.running and not saved and (rules.served==6 or rules.round==3):
  saved=true
  model.state.flags[key]=maxi(int(model.state.flags.get(key,0)),rules.score)
  model.changed.emit()
  controls.visible=false
  start_button.text="Ещё раз"
  start_button.visible=true
 status.text="%s · %d очков\nРекорд: %d" % [("Тосты %d / 6" % rules.served) if rules.hero=="artem" else ("Кадры %d / 3" % rules.round),rules.score,int(model.state.flags.get(key,0))]
 if not rules.note.is_empty(): hint.text=rules.note
 if is_instance_valid(board): board.queue_redraw()
func _process(delta: float) -> void:
 if not is_instance_valid(board) or not is_visible_in_tree(): return
 if DisplayServer.get_name()!="headless" and not get_window().has_focus(): return
 rules.tick(minf(delta,.1))
 board.pulse=maxf(0,board.pulse-delta*4)
 if is_instance_valid(meter): meter.value=rules.light()*100
 refresh()
func _unhandled_key_input(event: InputEvent) -> void:
 if not is_visible_in_tree() or not rules.running or not event is InputEventKey or event.echo: return
 if event.is_action_pressed("ui_left"):
  if rules.hero=="artem": act(0)
  else: rules.move_frame(rules.frame+Vector2(-.05,0))
 elif event.is_action_pressed("ui_right"):
  if rules.hero=="artem": act(1)
  else: rules.move_frame(rules.frame+Vector2(.05,0))
 elif rules.hero=="alyona" and event.is_action_pressed("ui_up"): rules.move_frame(rules.frame+Vector2(0,-.05))
 elif rules.hero=="alyona" and event.is_action_pressed("ui_down"): rules.move_frame(rules.frame+Vector2(0,.05))
 elif rules.hero=="alyona" and event.keycode==KEY_SPACE and event.pressed: act(0)
 else: return
 get_viewport().set_input_as_handled()
