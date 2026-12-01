extends Node
var model
var owns_timeline := false
var call_id := ""
var handler


func configure(value) -> void:
	model = value
	model.dialogue_requested.connect(_start)
	model.changed.connect(_check_call)


func _start(request: Dictionary) -> void:
	handler = get_node_or_null("/root/Dialogic")
	if handler == null or handler.current_timeline != null:
		model.end_call("interrupted")
		return
	var timeline: Resource = load(request.timeline)
	if timeline == null:
		model.end_call("failed")
		return
	owns_timeline = true
	call_id = request.call
	handler.timeline_ended.connect(_finished, CONNECT_ONE_SHOT)
	handler.start(timeline)


func _finished() -> void:
	if not owns_timeline: return
	owns_timeline = false
	if model.state.call.get("id", "") == call_id and model.state.call.status == "active": model.end_call("completed")


func _check_call() -> void:
	if owns_timeline and (model.state.call.get("id", "") != call_id or model.state.call.status != "active"): cancel()


func cancel() -> void:
	if not owns_timeline: return
	owns_timeline = false
	if is_instance_valid(handler):
		if handler.timeline_ended.is_connected(_finished): handler.timeline_ended.disconnect(_finished)
		handler.end_timeline(true)


func _exit_tree() -> void:
	cancel()
