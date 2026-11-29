extends SceneTree
const Phone = preload("res://scenes/phone/phone.tscn")
var phone
var lines := 0
var active := false
func _initialize() -> void: call_deferred("run")
func run() -> void:
 phone=Phone.instantiate()
 phone.configure("gleb")
 root.add_child(phone)
 var handler = root.get_node("Dialogic")
 handler.Text.text_started.connect(on_text)
 assert(phone.model.incoming_call("dialogic_call"))
 assert(phone.model.accept_call())
 active=true
 for frame: int in range(500):
  await process_frame
  if phone.model.state.call.status == "idle": break
 print("PHONE_DIALOGIC_STATE: ",phone.model.state.call.status," lines=",lines)
 assert(phone.model.state.call.status == "idle" and lines == 2)
 assert(phone.model.state.call_history.front().outcome == "completed")
 assert(phone.model.incoming_call("dialogic_call"))
 assert(phone.model.accept_call())
 await process_frame
 phone.model.set_battery(0)
 await process_frame
 await process_frame
 assert(phone.model.state.call.status == "idle")
 assert(handler.current_timeline == null)
 phone.model.set_battery(80)
 phone.model.power(true)
 assert(phone.model.incoming_call("dialogic_call"))
 assert(phone.model.accept_call())
 await process_frame
 phone.close()
 await process_frame
 assert(handler.current_timeline == null and phone.model.state.call.status == "idle")
 assert(phone.model.state.call_history.front().outcome == "interrupted")
 print("PHONE_DIALOGIC_PASS: actual timeline launched, two lines completed, power loss and closing phone interrupted owned dialogue")
 root.get_node("Audio").quit_game()

func on_text(_info: Dictionary) -> void:
 lines+=1
 await create_timer(0.5).timeout
 var handler = root.get_node("Dialogic")
 if handler.current_timeline == null: return
 handler.Text.skip_text_reveal()
 await process_frame
 var press := InputEventAction.new()
 press.action="dialogic_default_action"
 press.pressed=true
 Input.parse_input_event(press)
 await process_frame
 press.pressed=false
 Input.parse_input_event(press)
