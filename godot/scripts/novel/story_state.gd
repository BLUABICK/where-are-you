extends RefCounted
## Data-driven state; story events and player decisions are deliberately separate.
const CATALOG_PATH := "res://resources/story/branch_catalog.json"
const PhoneSnapshot = preload("res://scripts/phone/phone_state.gd")
const Walk = preload("res://scripts/novel/demo_walk.gd")
var catalog: Dictionary = {}
var state: Dictionary = {}
var last_error: String = ""
var actor_rules: Dictionary = {"repeat_position": ["undecided", "stop", "continue"], "coercion_active": [true, false], "involved": [true, false], "repair_axis_0": [true, false], "repair_axis_1": [true, false]}


func _init() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CATALOG_PATH))
	if parsed is Dictionary:
		catalog = parsed
		for decision: Dictionary in catalog.get("nodes", []):
			for option: Dictionary in decision.options:
				for effect: Dictionary in option.effects:
					if effect.op == "actor_flag":
						if not actor_rules.has(effect.key): actor_rules[effect.key] = []
						if effect.value is bool: actor_rules[effect.key] = [true, false]
						elif not effect.value in actor_rules[effect.key]: actor_rules[effect.key].append(effect.value)


func character(id: String) -> Dictionary:
	for item: Dictionary in catalog.get("characters", []):
		if item.id == id:
			return item
	return {}


func new_game(hero: String) -> bool:
	if not character(hero).get("playable", false):
		return fail("not_playable")
	state = {"version": 1, "hero": hero, "act": 1, "actors": {}, "personal": {}, "wishes": {}, "relationships": {}, "knowledge": {}, "permissions": {}, "shared_evidence": [], "history": [], "world": {"serious_incident": false, "contact": "common", "project_continues": true, "question_open": false, "source_preserved": false}, "demo": {"node": 0, "route": "", "finished": false}}
	for item: Dictionary in catalog.characters:
		state.actors[item.id] = {"repeat_position": "undecided", "coercion_active": false, "involved": item.playable}
		state.personal[item.id] = [false, false]
		state.knowledge[item.id] = []
	for pair_id: String in catalog.pairs:
		state.wishes[pair_id] = {}
		for id: String in catalog.pairs[pair_id]:
			state.wishes[pair_id][id] = "undecided"
	last_error = ""
	return true


func fail(reason: String) -> bool:
	last_error = reason
	return false


func node(id: String) -> Dictionary:
	for item: Dictionary in catalog.get("nodes", []):
		if item.id == id:
			return item
	return {}


func apply_choice(id: String, option_id: String) -> bool:
	return _apply(id, option_id, state.get("hero", ""), false)


func apply_npc_choice(id: String, option_id: String, actor: String) -> bool:
	if actor == state.get("hero", ""):
		return fail("cannot_override_player")
	return _apply(id, option_id, actor, true)


func _apply(id: String, option_id: String, actor: String, autonomous: bool) -> bool:
	if state.is_empty(): return fail("no_session")
	var item := node(id)
	if item.is_empty() or not actor in item.actors:
		return fail("wrong_actor")
	if not autonomous and item.mode == "autonomous":
		return fail("autonomous_actor")
	if int(state.act) < int(item.act) or int(state.act) > int(item.get("latest_act", item.act)):
		return fail("wrong_act")
	for existing: Dictionary in state.history:
		if existing.get("node") == id and existing.get("actor") == actor:
			return fail("already_decided")
	var selected: Dictionary = {}
	for option: Dictionary in item.options:
		if option.id == option_id:
			selected = option
	if selected.is_empty():
		return fail("unknown_option")
	for effect: Dictionary in selected.effects:
		match effect.op:
			"actor_flag": state.actors[actor][effect.key] = effect.value
			"personal": state.personal[actor][int(effect.axis)] = effect.value
			"repair_request": state.actors[actor]["repair_axis_%d" % int(effect.axis)] = true
			"relationship_wish": state.wishes[effect.pair][actor] = effect.value
	state.history.append({"node": id, "option": option_id, "actor": actor})
	last_error = ""
	return true


func advance_act() -> bool:
	if state.is_empty() or int(state.act) >= 5:
		return fail("last_act")
	state.act = int(state.act) + 1
	return true


func confirm_personal_action(actor: String, axis: int, opportunity: bool, completed: bool, response: bool) -> bool:
	if state.is_empty(): return fail("no_session")
	if not state.actors.has(actor) or axis not in [0, 1] or not opportunity or not completed or not response:
		return fail("action_not_confirmed")
	if not state.actors[actor].get("repair_axis_%d" % axis, false): return fail("action_not_requested")
	state.personal[actor][axis] = true
	state.actors[actor]["repair_axis_%d" % axis] = false
	state.history.append({"event": "personal_action", "actor": actor, "axis": axis})
	return true


func involve_actor(actor: String) -> bool:
	if state.is_empty(): return fail("no_session")
	if not state.actors.has(actor): return fail("unknown_actor")
	state.actors[actor].involved = true
	return true


func observe(evidence_id: String, actor: String) -> bool:
	if state.is_empty(): return fail("no_session")
	if not catalog.evidence.has(evidence_id) or not state.knowledge.has(actor):
		return fail("unknown_evidence_or_actor")
	if not evidence_id in state.knowledge[actor]:
		state.knowledge[actor].append(evidence_id)
	return true


func set_permission(evidence_id: String, actor: String, allowed: bool) -> bool:
	if state.is_empty(): return fail("no_session")
	if not catalog.evidence.has(evidence_id) or catalog.evidence[evidence_id].owner != actor:
		return fail("not_owner")
	state.permissions[evidence_id] = allowed
	return true


func share(evidence_id: String, actor: String) -> bool:
	if state.is_empty(): return fail("no_session")
	if not catalog.evidence.has(evidence_id) or not evidence_id in state.knowledge.get(actor, []):
		return fail("not_known")
	var info: Dictionary = catalog.evidence[evidence_id]
	if not info.shareable or (not info.owner.is_empty() and info.owner != actor and not state.permissions.get(evidence_id, false)):
		return fail("no_consent")
	if not evidence_id in state.shared_evidence:
		state.shared_evidence.append(evidence_id)
	return true


func sufficient_evidence() -> bool:
	var known: Array = state.get("shared_evidence", [])
	if not "original_photo" in known or not "work_time" in known:
		return false
	var groups: Array = []
	for id: String in known:
		var info: Dictionary = catalog.evidence.get(id, {})
		if info.get("kind") == "ending" and not info.group in groups:
			groups.append(info.group)
	return groups.size() >= 2


func record_world_fact(key: String, value: Variant) -> bool:
	if state.is_empty(): return fail("no_session")
	# Called by authored story events, never by the ordinary choice UI.
	match key:
		"contact":
			if not value in ["common", "circles", "lost"]: return fail("bad_contact")
		"project_continues", "question_open", "source_preserved":
			if not value is bool: return fail("bad_fact")
		_:
			return fail("not_a_world_fact")
	state.world[key] = value
	return true


func record_serious_incident(context: Dictionary) -> bool:
	if state.is_empty(): return fail("no_session")
	for prerequisite: String in ["late_return", "risk_prepared", "risk_taken", "no_effective_help"]:
		if not context.get(prerequisite) is bool or not context[prerequisite]: return fail("incident_not_causal")
	state.world.serious_incident = true
	return true


func confirm_repair(actor: String, other: String) -> bool:
	if state.is_empty(): return fail("no_session")
	if actor == other or not state.actors.has(other) or not state.actors.get(actor, {}).get("repair_requested", false):
		return fail("repair_not_confirmed")
	state.actors[actor].coercion_active = false
	state.actors[actor].repair_requested = false
	state.history.append({"event": "repair_confirmed", "actor": actor, "by": other})
	return true


func record_relationship(link: String, event: Dictionary) -> bool:
	if state.is_empty(): return fail("no_session")
	if not catalog.pairs.has(link) and not (link.begins_with("F-") and catalog.friendships.has(link.trim_prefix("F-"))): return fail("unknown_relationship")
	var allowed: Array = ["observed", "pressure", "independent", "time_and_independent_life"] if catalog.pairs.has(link) else ["observed", "unresolved_harm", "independent"]
	for key: Variant in event:
		if not key in allowed or not event[key] is bool: return fail("bad_relationship_event")
	var combined: Dictionary = state.relationships.get(link, {}).duplicate(true)
	combined.merge(event, true)
	state.relationships[link] = combined
	return true


func facts() -> Dictionary:
	if state.is_empty(): return {"repeat": "pending"}
	var result: Dictionary = state.get("world", {}).duplicate(true)
	var positions: Array = []
	var forced := false
	for id: String in state.get("actors", {}):
		if state.actors[id].get("involved", false):
			positions.append(state.actors[id].get("repeat_position", "undecided"))
		forced = forced or state.actors[id].get("coercion_active", false)
	result["coercion_active"] = forced
	result["evidence_sufficient"] = sufficient_evidence()
	result["repeat"] = "pending" if "undecided" in positions else "none" if not "continue" in positions else "all" if not "stop" in positions else "split"
	return result


static func resolve_primary(s: Dictionary) -> String:
	if s.get("serious_incident", false): return "E07"
	if s.get("coercion_active", false): return "E06"
	if s.get("repeat", "pending") not in ["none", "all", "split"]: return ""
	if s.get("repeat") == "all": return "E04"
	if s.get("repeat") == "split": return "E05"
	var contact: String = s.get("contact", "common")
	if s.get("evidence_sufficient", false):
		if contact == "circles": return "E11"
		if contact == "lost": return "E02"
		return "E01" if s.get("project_continues", true) else "E12"
	var opened: bool = s.get("source_preserved", false) and s.get("question_open", false)
	if opened: return "E10" if contact == "common" else "E14"
	return "E08" if contact == "common" else "E13"


static func resolve_pair(prefix: String, a: String, b: String, pressure: bool = false, independent: bool = false, ready: bool = true) -> String:
	if prefix not in ["AA", "VA", "DG"]: return ""
	var allowed: Array = ["first_step", "friend", "later", "distance", "undecided"] if prefix == "DG" else ["continue", "pause", "end", "undecided"]
	if not a in allowed or not b in allowed: return ""
	var ending := 0
	if prefix == "DG":
		if a in ["distance", "end"] or b in ["distance", "end"]: ending = 4
		elif pressure: ending = 5
		elif a == "first_step" and b == "first_step" and ready: ending = 1
		elif a == "later" or b == "later" or "undecided" in [a, b] or ("first_step" in [a, b] and (a != b or not ready)): ending = 3
		else: ending = 2
	else:
		if "end" in [a, b]: ending = 4
		elif a != "continue" or b != "continue": ending = 3
		elif pressure: ending = 5
		elif independent: ending = 2
		else: ending = 1
	return "%s-%02d" % [prefix, ending]


func personal_result(actor: String) -> String:
	if state.is_empty() or not state.personal.has(actor): return ""
	var axes: Array = state.personal[actor]
	var number: int = 1 if axes[0] and axes[1] else 2 if axes[0] else 3 if axes[1] else 4
	return "P-%s-%d" % [character(actor).prefix, number]


func export_state() -> Dictionary:
	return state.duplicate(true)


func import_state(value: Dictionary) -> bool:
	if value.get("version") != 1 or not value.get("hero") is String: return fail("bad_save_version_or_hero")
	if not character(value.hero).get("playable", false): return fail("bad_save_version_or_hero")
	if not value.get("act") is float and not value.get("act") is int: return fail("bad_act")
	if not is_finite(value.act) or float(value.act) != floorf(float(value.act)) or int(value.act) < 1 or int(value.act) > 5: return fail("bad_act")
	for field: String in ["actors", "personal", "wishes", "knowledge", "permissions", "world", "demo"]:
		if not value.get(field) is Dictionary: return fail("bad_save_shape")
	if value.has("relationships") and not value.relationships is Dictionary: return fail("bad_relationships")
	for link: String in value.get("relationships", {}):
		var pair: bool = catalog.pairs.has(link)
		if not pair and not (link.begins_with("F-") and catalog.friendships.has(link.trim_prefix("F-"))): return fail("bad_relationship")
		if not value.relationships[link] is Dictionary: return fail("bad_relationship")
		for key: String in value.relationships[link]:
			if key not in (["observed", "pressure", "independent", "time_and_independent_life"] if pair else ["observed", "unresolved_harm", "independent"]) or not value.relationships[link][key] is bool: return fail("bad_relationship")
	for field: String in ["shared_evidence", "history"]:
		if not value.get(field) is Array: return fail("bad_save_shape")
	if value.has("phone") and (not value.phone is Dictionary or not PhoneSnapshot.valid_snapshot(value.phone, value.hero)): return fail("bad_phone_state")
	if value.has("features"):
		if not value.features is Dictionary: return fail("bad_features")
		for key: Variant in value.features:
			if key not in ["phone", "journal"] or not value.features[key] is bool: return fail("bad_features")
	for field: String in ["actors", "personal", "knowledge"]:
		if value[field].size() != catalog.characters.size(): return fail("unexpected_actor")
	for item: Dictionary in catalog.characters:
		if not value.actors.get(item.id) is Dictionary or not value.knowledge.get(item.id) is Array: return fail("missing_actor")
		var actor: Dictionary = value.actors[item.id]
		if actor.get("repeat_position") not in ["undecided", "stop", "continue"] or not actor.get("coercion_active") is bool or not actor.get("involved") is bool: return fail("bad_actor")
		for key: String in actor:
			if not actor_rules.has(key) or not actor[key] in actor_rules[key]: return fail("bad_actor_flag")
		for id: Variant in value.knowledge[item.id]:
			if not id is String or not catalog.evidence.has(id): return fail("bad_knowledge")
		var axes: Variant = value.personal.get(item.id)
		if not axes is Array or axes.size() != 2 or not axes[0] is bool or not axes[1] is bool: return fail("bad_personal_axes")
	for pair_id: String in catalog.pairs:
		if not value.wishes.get(pair_id) is Dictionary: return fail("bad_pair")
		for actor: String in catalog.pairs[pair_id]:
			if value.wishes[pair_id].get(actor) not in (["first_step", "friend", "later", "distance", "undecided"] if pair_id == "DG" else ["continue", "pause", "end", "undecided"]): return fail("bad_wish")
	if value.world.get("contact") not in ["common", "circles", "lost"]: return fail("bad_contact")
	for field: String in ["serious_incident", "project_continues", "question_open", "source_preserved"]:
		if not value.world.get(field) is bool: return fail("bad_world")
	for id: Variant in value.shared_evidence:
		if not id is String or not catalog.evidence.has(id) or not catalog.evidence[id].shareable: return fail("bad_shared_evidence")
	for id: String in value.permissions:
		if not catalog.evidence.has(id) or not value.permissions[id] is bool: return fail("bad_permission")
	if not value.demo.get("node") is float and not value.demo.get("node") is int: return fail("bad_demo")
	if not is_finite(value.demo.node) or float(value.demo.node) != floorf(float(value.demo.node)) or int(value.demo.node) not in [0, 1, 2] or value.demo.get("route") not in ["", "walk", "rest"] or not value.demo.get("finished") is bool: return fail("bad_demo")
	if value.demo.get("choice_kind", "action") not in ["action", "speech"]: return fail("bad_choice_kind")
	var walk = Walk.new()
	if value.demo.has("scene") and (not value.demo.scene is String or not walk.nodes.has(value.demo.scene)): return fail("bad_demo_scene")
	if value.demo.has("decisions"):
		if not value.demo.decisions is Dictionary: return fail("bad_demo_decisions")
		for key: Variant in value.demo.decisions:
			if not key is String or not walk.nodes.has(key) or not value.demo.decisions[key] is String: return fail("bad_demo_decisions")
			var found := false
			for option: Dictionary in walk.nodes[key].get("choices", []):
				if option.id == value.demo.decisions[key]: found = true
			if not found: return fail("bad_demo_decisions")
	if (int(value.demo.node) == 0) != (value.demo.route == "") or value.demo.finished != (int(value.demo.node) == 2): return fail("inconsistent_demo")
	var decisions: Array = []
	for entry: Variant in value.history:
		if not entry is Dictionary: return fail("bad_history")
		if entry.has("node"):
			if not entry.get("node") is String or not entry.get("actor") is String or not entry.get("option") is String: return fail("bad_decision")
			var decision := node(entry.node)
			if decision.is_empty() or not entry.actor in decision.actors: return fail("bad_decision")
			var valid := false
			for option: Dictionary in decision.options:
				if entry.option == option.id: valid = true
			var key: String = entry.node + ":" + entry.actor
			if not valid or key in decisions: return fail("bad_decision")
			decisions.append(key)
		elif entry.get("event") == "personal_action":
			if not entry.get("actor") is String or not value.actors.has(entry.actor) or entry.get("axis") not in [0, 1]: return fail("bad_action")
		elif entry.get("event") == "repair_confirmed":
			if not entry.get("actor") is String or not entry.get("by") is String or not value.actors.has(entry.actor) or not value.actors.has(entry.by) or entry.actor == entry.by: return fail("bad_repair")
		else: return fail("unknown_history_event")
	state = value.duplicate(true)
	if not state.has("relationships"): state.relationships = {}
	state.version = int(state.version)
	state.act = int(state.act)
	state.demo.node = int(state.demo.node)
	last_error = ""
	return true
