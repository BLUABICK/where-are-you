extends RefCounted
signal changed
signal notification_received(item: Dictionary)
signal dialogue_requested(request: Dictionary)
signal event_applied(id: String)
signal choice_committed(thread_id: String, node_id: String, option_id: String)
const Data = preload("res://scripts/phone/phone_data.gd")
var data = Data.new()
var state: Dictionary = {}
var last_error := ""
var viewed_thread := ""
var nearby_contacts: Array[String] = []


func call_block_reason(id: String) -> String:
	if state.get("flags", {}).get("morning_called", false) and not state.flags.get("home_returned", false) and id == data.PARTNERS.get(state.get("hero", ""), ""): return ""
	return "Рядом с вами — можно поговорить лично" if id in nearby_contacts else ""


func fail(reason: String) -> bool:
	last_error = reason
	return false


func new_phone(hero: String) -> bool:
	nearby_contacts.clear()
	if not data.profiles.has(hero): return fail("unknown_hero")
	state = {"version": 1, "hero": hero, "battery": 76, "powered": true, "signal": 4, "airplane": false, "clock": "19:42", "counter": 0, "threads": data.threads(hero), "flags": {}, "outbox": [], "incoming_queue": [], "notifications": [], "applied_events": [], "news": [], "call_history": [], "call": {"status": "idle"}}
	for id: String in state.threads:
		var seed: Array = state.threads[id].messages.duplicate(true)
		state.threads[id].messages = []
		for item: Dictionary in seed: _message(id, item.get("sender", "contact"), item.body, item.get("author", ""), "read", item.get("image", ""), "authored", false)
		if not state.threads[id].conversation.is_empty(): _advance(id, false)
	for item: Dictionary in data.content.get("news_seed", []):
		var article: Dictionary = item.duplicate(true)
		article.read = false
		state.news.append(article)
	viewed_thread = ""
	last_error = ""
	changed.emit()
	return true


func online() -> bool:
	return not state.is_empty() and state.powered and int(state.battery)>0 and int(state.signal)>0 and not state.airplane


func profile() -> Dictionary:
	return data.profile(state.get("hero", ""))


func contact(id: String) -> Dictionary:
	return data.contacts(state.get("hero", "")).get(id, {})


func can_call(id: String) -> bool:
	var person: Dictionary = contact(id)
	return not person.is_empty() and person.get("callable", true)


func _id(prefix: String) -> String:
	state.counter = int(state.counter)+1
	return "%s_%d" % [prefix, state.counter]


func _message(thread_id: String, sender: String, body: String, author: String = "", delivery: String = "read", image: String = "", provenance: String = "authored", notify: bool = true) -> String:
	if not state.threads.has(thread_id): return ""
	var thread: Dictionary = state.threads[thread_id]
	if author.is_empty(): author = profile().name if sender == "self" else thread.title
	var id := _id("message")
	thread.messages.append({"id": id, "sender": sender, "author": author, "body": body, "delivery": delivery, "image": image, "provenance": provenance, "time": state.clock})
	if thread.messages.size()>500: thread.messages.pop_front()
	if notify and sender != "self" and viewed_thread != thread_id:
		thread.unread = int(thread.unread)+1
		_notify(thread.title, body, "message", thread_id)
	return id


func _notify(title: String, body: String, kind: String, target: String) -> void:
	var item := {"id": _id("notice"), "title": title, "body": body, "kind": kind, "target": target, "time": state.clock, "read": false}
	state.notifications.append(item)
	if state.notifications.size()>50: state.notifications.pop_front()
	if state.powered: notification_received.emit(item.duplicate(true))


func view_thread(id: String) -> bool:
	if not state.threads.has(id) or not state.powered: return fail("thread_unavailable")
	viewed_thread = id
	state.threads[id].unread = 0
	for item: Dictionary in state.notifications:
		if item.kind == "message" and item.target == id: item.read = true
	changed.emit()
	return true


func leave_thread() -> void:
	viewed_thread = ""


func choices(id: String) -> Array:
	if not state.threads.has(id) or not state.powered or state.threads[id].waiting: return []
	var result: Array = []
	for item: Dictionary in data.conversation_node(state.threads[id]).get("choices", []):
		var available := true
		for key: String in item.get("requires", {}):
			if state.flags.get(key) != item.requires[key]: available = false
		if available: result.append(item.duplicate(true))
	return result


func choose(id: String, option_id: String) -> bool:
	var option: Dictionary = {}
	for item: Dictionary in choices(id):
		if item.id == option_id: option = item
	if option.is_empty(): return fail("choice_unavailable")
	var thread: Dictionary = state.threads[id]
	var message_id := _message(id, "self", option.get("reply", option.text), "", "pending")
	state.outbox.append({"thread": id, "node": thread.cursor, "choice": option_id, "message": message_id, "remaining": 0.65})
	thread.waiting = true
	changed.emit()
	return true


func _advance(id: String, notify: bool = true) -> void:
	var thread: Dictionary = state.threads[id]
	for guard: int in range(64):
		var node: Dictionary = data.conversation_node(thread)
		if node.is_empty():
			thread.done = true
			thread.cursor = ""
			return
		for message: Dictionary in node.get("messages", []):
			_message(id, message.get("sender", "contact"), message.text, message.get("author", ""), "read", "", "authored", notify)
		if node.has("choices"): return
		var next: String = node.get("next", "")
		if next.is_empty():
			thread.done = true
			thread.cursor = ""
			return
		thread.cursor = next
	fail("conversation_loop")


func tick(delta: float) -> void:
	if state.is_empty() or delta <= 0: return
	var dirty := false
	if online():
		for index: int in range(state.outbox.size()-1, -1, -1):
			var queued: Dictionary = state.outbox[index]
			queued.remaining = maxf(0, float(queued.remaining)-delta)
			if queued.remaining>0: continue
			var thread: Dictionary = state.threads[queued.thread]
			var node: Dictionary = data.content.conversations[thread.conversation].nodes[queued.node]
			var selected: Dictionary = {}
			for option: Dictionary in node.choices:
				if option.id == queued.choice: selected = option
			for message: Dictionary in thread.messages:
				if message.id == queued.message: message.delivery = "read"
			state.flags.merge(selected.get("effects", {}), true)
			thread.waiting = false
			thread.cursor = selected.get("next", "")
			state.outbox.remove_at(index)
			_advance(queued.thread)
			choice_committed.emit(queued.thread, queued.node, queued.choice)
			dirty = true
		if not state.incoming_queue.is_empty():
			var waiting: Array = state.incoming_queue.duplicate(true)
			state.incoming_queue.clear()
			for queued: Dictionary in waiting: _deliver_event(queued.id, queued.payload)
			dirty = true
	var call: Dictionary = state.call
	if call.status in ["incoming", "outgoing"]:
		call.remaining = float(call.remaining)-delta
		if call.remaining <= 0:
			if call.status == "incoming": end_call("missed")
			elif online(): _connect_call()
			else: end_call("failed")
			dirty = true
	elif call.status == "active":
		var before := int(float(call.elapsed))
		call.elapsed = float(call.elapsed)+delta
		dirty = dirty or int(float(call.elapsed)) != before
	if dirty: changed.emit()


func set_signal(bars: int) -> void:
	if state.is_empty(): return
	state.signal = clampi(bars, 0, 4)
	if not online() and state.call.status != "idle": end_call("missed" if state.call.status == "incoming" else "interrupted")
	tick(0.001)
	changed.emit()


func set_airplane(enabled: bool) -> void:
	if state.is_empty(): return
	state.airplane = enabled
	set_signal(int(state.signal))


func set_battery(value: int) -> void:
	if state.is_empty(): return
	state.battery = clampi(value, 0, 100)
	if int(state.battery) == 0:
		state.powered = false
		viewed_thread = ""
		if state.call.status != "idle": end_call("missed" if state.call.status == "incoming" else "interrupted")
	changed.emit()


func power(enabled: bool) -> bool:
	if state.is_empty() or (enabled and int(state.battery) == 0): return fail("empty_battery")
	state.powered = enabled
	if not enabled:
		viewed_thread = ""
		if state.call.status != "idle": end_call("missed" if state.call.status == "incoming" else "interrupted")
	changed.emit()
	return true


func inject_event(id: String, repeatable: bool = false) -> bool:
	if state.is_empty() or not data.content.events.has(id): return fail("unknown_event")
	if id in state.applied_events and not repeatable: return fail("event_already_applied")
	if not id in state.applied_events: state.applied_events.append(id)
	var event: Dictionary = data.content.events[id].duplicate(true)
	if event.kind in ["message", "news"] and not online(): state.incoming_queue.append({"id": id, "payload": event})
	else: _deliver_event(id, event)
	event_applied.emit(id)
	changed.emit()
	return true


func _deliver_event(id: String, event: Dictionary) -> void:
	match event.kind:
		"message": _message(event.thread, event.get("sender", "contact"), event.text, "", "read", "", event.get("provenance", "authored"))
		"news":
			var article: Dictionary = event.duplicate(true)
			article.id = _id(id)
			article.read = false
			state.news.push_front(article)
			if state.news.size()>50: state.news.pop_back()
			_notify(article.source, article.title, "news", article.id)
		"battery": set_battery(int(event.value))
		"power": power(event.value)
		"call": incoming_call(event.call)


func mark_news_read(id: String) -> void:
	for article: Dictionary in state.get("news", []):
		if article.id == id: article.read = true
	for item: Dictionary in state.get("notifications", []):
		if item.kind == "news" and item.target == id: item.read = true
	changed.emit()


func incoming_call(definition: String = "evening_call", caller: String = "") -> bool:
	if not data.content.calls.has(definition) or state.is_empty(): return fail("unknown_call")
	if caller.is_empty(): caller = data.PARTNERS[state.hero]
	if not can_call(caller): return fail("unknown_contact")
	if state.call.status != "idle":
		state.call_history.push_front({"id": _id("call"), "contact": caller, "definition": definition, "direction": "incoming", "outcome": "missed", "time": state.clock, "status": "incoming", "remaining": 0.0, "elapsed": 0.0, "node": ""})
		if state.call_history.size()>50: state.call_history.pop_back()
		_notify(contact(caller).name, "Пропущенный звонок", "call", caller)
		changed.emit()
		return true
	state.call = {"id": _id("call"), "status": "incoming", "contact": caller, "definition": definition, "direction": "incoming", "remaining": 25.0, "elapsed": 0.0, "node": ""}
	if not online():
		end_call("missed")
		return true
	changed.emit()
	return true


func outgoing_call(caller: String, definition: String = "outgoing_checkin") -> bool:
	if definition == "outgoing_checkin" and state.get("flags", {}).get("story_morning", false) and caller == data.PARTNERS.get(state.get("hero", ""), ""):
		if state.flags.get("morning_called", false) and not state.flags.get("home_returned", false): definition = "line_busy"
		elif state.hero == "artem" and state.flags.get("home_returned", false): definition = "ask_photos"
	if definition == "outgoing_checkin" and state.get("hero", "") == "alyona" and caller == "artem" and state.get("flags", {}).get("story_morning", false) and not state.flags.get("morning_called", false): definition = "morning_alyona"
	if definition == "outgoing_checkin" and state.get("hero", "") == "artem" and caller == "alyona" and state.get("flags", {}).get("story_morning", false) and not state.flags.get("morning_called", false): definition = "morning_artem_return"
	if definition == "outgoing_checkin": definition = data.content.get("calls_by_contact", {}).get(caller, definition)
	if not call_block_reason(caller).is_empty(): return fail("contact_nearby")
	if state.is_empty() or not data.content.calls.has(definition) or not can_call(caller): return fail("unknown_contact")
	if not online(): return fail("no_signal")
	if state.call.status != "idle": return fail("line_busy")
	state.call = {"id": _id("call"), "status": "outgoing", "contact": caller, "definition": definition, "direction": "outgoing", "remaining": 1.2, "elapsed": 0.0, "node": ""}
	changed.emit()
	return true


func accept_call() -> bool:
	if state.is_empty() or state.call.status != "incoming" or not online(): return fail("call_unavailable")
	_connect_call()
	return true


func _connect_call() -> void:
	state.call.status = "active"
	state.call.remaining = 0.0
	var definition: Dictionary = data.content.calls[state.call.definition]
	state.call.node = definition.get("entry", "")
	changed.emit()
	if definition.kind == "dialogic": dialogue_requested.emit({"timeline": definition.timeline, "call": state.call.id})


func call_node() -> Dictionary:
	if state.is_empty() or state.call.status != "active": return {}
	return data.content.calls[state.call.definition].get("nodes", {}).get(state.call.node, {})


func advance_call() -> bool:
	var node := call_node()
	if node.is_empty() or node.has("choices"): return fail("call_choice_required")
	if node.get("next", "").is_empty(): end_call("completed")
	else:
		state.call.node = node.next
		changed.emit()
	return true


func choose_call(id: String) -> bool:
	for option: Dictionary in call_node().get("choices", []):
		if option.id != id: continue
		state.flags.merge(option.get("effects", {}), true)
		state.call.node = option.get("next", "")
		changed.emit()
		return true
	return fail("call_choice_unavailable")


func end_call(outcome: String = "interrupted") -> bool:
	if state.is_empty() or state.call.status == "idle": return fail("no_call")
	if outcome not in ["completed", "missed", "declined", "failed", "interrupted"]: return fail("bad_call_outcome")
	var record: Dictionary = state.call.duplicate(true)
	record.outcome = outcome
	record.time = state.clock
	state.call_history.push_front(record)
	if state.call_history.size()>50: state.call_history.pop_back()
	state.call = {"status": "idle"}
	if outcome == "missed": _notify(contact(record.contact).name, "Пропущенный звонок", "call", record.contact)
	changed.emit()
	return true


func unread_count() -> int:
	var count := 0
	for thread: Dictionary in state.get("threads", {}).values(): count += int(thread.unread)
	return count


func export_state() -> Dictionary:
	return state.duplicate(true)


static func whole(value: Variant, minimum: int, maximum: int) -> bool:
	return (value is float or value is int) and is_finite(value) and float(value) == floorf(float(value)) and value >= minimum and value <= maximum


static func valid_snapshot(value: Dictionary, expected_hero: String = "") -> bool:
	var source = Data.new()
	if value.get("version") != 1 or not value.get("hero") is String or not source.profiles.has(value.hero): return false
	if not expected_hero.is_empty() and value.hero != expected_hero: return false
	if not whole(value.get("battery"), 0, 100) or not whole(value.get("signal"), 0, 4) or not whole(value.get("counter"), 0, 10000000): return false
	if not value.get("powered") is bool or not value.get("airplane") is bool or (value.battery == 0 and value.powered): return false
	if not value.get("clock") is String or value.clock.length() != 5: return false
	var clock_parts: PackedStringArray = value.clock.split(":")
	if clock_parts.size() != 2 or not clock_parts[0].is_valid_int() or not clock_parts[1].is_valid_int(): return false
	if not whole(int(clock_parts[0]), 0, 23) or not whole(int(clock_parts[1]), 0, 59): return false
	for field: String in ["threads", "flags", "call"]:
		if not value.get(field) is Dictionary: return false
	for field: String in ["outbox", "incoming_queue", "notifications", "applied_events", "news", "call_history"]:
		if not value.get(field) is Array or value[field].size()>500: return false
	for key: Variant in value.flags:
		if not key is String or not (value.flags[key] is bool or value.flags[key] is String or value.flags[key] is int or value.flags[key] is float): return false
	var defaults: Dictionary = source.threads(value.hero)
	if value.threads.size() != defaults.size(): return false
	var ids: Array = []
	for id: Variant in value.threads:
		if not id is String or not defaults.has(id) or not value.threads[id] is Dictionary: return false
		var thread: Dictionary = value.threads[id]
		for field: String in ["id", "contact", "title", "subtitle", "conversation", "cursor"]:
			if not thread.get(field) is String: return false
		var legacy_sister: bool = id == "artem_older_sister" and thread.conversation == "" and thread.cursor == ""
		if thread.contact != defaults[id].contact or (thread.conversation != defaults[id].conversation and not legacy_sister) or thread.id != id: return false
		if not thread.get("done") is bool or not thread.get("waiting") is bool or not whole(thread.get("unread"), 0, 100000): return false
		if not thread.get("messages") is Array or thread.messages.size()>500: return false
		if not thread.cursor.is_empty() and not source.content.conversations.get(thread.conversation, {}).get("nodes", {}).has(thread.cursor): return false
		for message: Variant in thread.messages:
			if not message is Dictionary: return false
			for field: String in ["id", "sender", "author", "body", "delivery", "image", "provenance", "time"]:
				if not message.get(field) is String or message[field].length()>4000: return false
			if message.id in ids or message.sender not in ["self", "contact"] or message.delivery not in ["pending", "read", "delivered"] or message.image not in ["", "meme", "walk_photo"]: return false
			ids.append(message.id)
	var queued_threads: Array = []
	for queued: Variant in value.outbox:
		if not queued is Dictionary or not queued.get("thread") is String or not value.threads.has(queued.thread): return false
		var thread: Dictionary = value.threads[queued.thread]
		if queued.thread in queued_threads or not thread.waiting or queued.get("node") != thread.cursor: return false
		queued_threads.append(queued.thread)
		if not queued.get("node") is String or not queued.get("choice") is String or not queued.get("message") is String: return false
		var pending_found := false
		for message: Dictionary in thread.messages:
			if message.id == queued.message and message.sender == "self" and message.delivery == "pending": pending_found = true
		if not pending_found: return false
		var node: Dictionary = source.content.conversations.get(thread.conversation, {}).get("nodes", {}).get(queued.node, {})
		var valid := false
		for option: Dictionary in node.get("choices", []):
			if option.id == queued.choice: valid = true
		var remaining: Variant = queued.get("remaining")
		if not valid or not (remaining is int or remaining is float) or not is_finite(float(remaining)) or remaining<0 or remaining>10: return false
	for id: String in value.threads:
		if value.threads[id].waiting != (id in queued_threads): return false
	for queued: Variant in value.incoming_queue:
		if not queued is Dictionary or not queued.get("id") is String or not source.content.events.has(queued.id) or queued.get("payload") != source.content.events[queued.id]: return false
	for id: Variant in value.applied_events:
		if not id is String or not source.content.events.has(id): return false
	for item: Variant in value.notifications:
		if not item is Dictionary: return false
		for field: String in ["id", "title", "body", "kind", "target", "time"]:
			if not item.get(field) is String: return false
		if item.kind not in ["message", "news", "call"] or not item.get("read") is bool: return false
	for item: Variant in value.news:
		if not item is Dictionary: return false
		for field: String in ["id", "title", "body", "source", "category"]:
			if not item.get(field) is String: return false
		if not item.get("read") is bool or not item.get("story") is bool: return false
	var available_contacts: Dictionary = source.contacts(value.hero)
	for item: Variant in value.call_history:
		if not item is Dictionary or not available_contacts.has(item.get("contact", "")) or item.get("outcome") not in ["completed", "missed", "declined", "failed", "interrupted"]: return false
	if value.call.get("status") not in ["idle", "incoming", "outgoing", "active"]: return false
	if value.call.status != "idle":
		if not available_contacts.has(value.call.get("contact", "")) or not source.content.calls.has(value.call.get("definition", "")): return false
		for field: String in ["id", "node", "direction"]:
			if not value.call.get(field) is String: return false
		if value.call.direction not in ["incoming", "outgoing"]: return false
		if not (value.call.get("elapsed") is float or value.call.get("elapsed") is int) or not (value.call.get("remaining") is float or value.call.get("remaining") is int): return false
		if not is_finite(float(value.call.elapsed)) or value.call.elapsed<0 or value.call.elapsed>86400: return false
		if not is_finite(float(value.call.remaining)) or value.call.remaining<0 or value.call.remaining>25: return false
		var definition: Dictionary = source.content.calls[value.call.definition]
		if value.call.status == "active" and definition.kind == "embedded" and not definition.nodes.has(value.call.node): return false
	return true


func import_state(value: Dictionary, expected_hero: String = "") -> bool:
	if not valid_snapshot(value, expected_hero): return fail("invalid_phone_save")
	state = value.duplicate(true)
	if state.hero == "artem" and state.threads.artem_older_sister.conversation == "":
		state.threads.artem_older_sister.conversation = "sister_artem"
		state.threads.artem_older_sister.cursor = "hello"
		state.threads.artem_older_sister.done = false
		_advance("artem_older_sister", false)
	for field: String in ["version", "counter", "battery", "signal"]: state[field] = int(state[field])
	viewed_thread = ""
	if state.call.status == "active" and data.content.calls[state.call.definition].kind == "dialogic": end_call("interrupted")
	last_error = ""
	changed.emit()
	return true
