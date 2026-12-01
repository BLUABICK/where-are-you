extends RefCounted
const Story = preload("res://scripts/novel/story_state.gd")


static func conclude(model, relationship_events: Dictionary = {}) -> Array:
	if model.state.is_empty() or int(model.state.act) != 5: return []
	var primary: String = Story.resolve_primary(model.facts())
	if primary.is_empty(): return []
	var results: Array = [primary]
	if relationship_events.is_empty(): relationship_events = model.state.get("relationships", {})
	var hero: String = model.state.hero
	# Only present a personal line that was actually observed in this perspective.
	var prefix: String = model.character(hero).prefix
	for entry: Dictionary in model.state.history:
		if entry.get("actor") == hero and str(entry.get("node", "")).begins_with(prefix+"-"):
			results.append(model.personal_result(hero))
			break
	# Relationship facts come from completed authored events, never a final menu assigning a partner's answer.
	for pair_id: String in model.catalog.pairs:
		var actors: Array = model.catalog.pairs[pair_id]
		if not hero in actors or not relationship_events.get(pair_id) is Dictionary: continue
		var event: Dictionary = relationship_events[pair_id]
		if not event.get("observed", false): continue
		var ready: bool = event.get("time_and_independent_life", false) and model.state.actors.dasha.get("previous_relationship_ended", false) if pair_id == "DG" else true
		results.append(Story.resolve_pair(pair_id, model.state.wishes[pair_id][actors[0]], model.state.wishes[pair_id][actors[1]], event.get("pressure", false), event.get("independent", false), ready))
	for link: String in model.catalog.friendships:
		var key := "F-"+link
		if not hero in model.catalog.friendships[link] or not relationship_events.get(key) is Dictionary: continue
		var event: Dictionary = relationship_events[key]
		if not event.get("observed", false): continue
		var result: int = 3 if event.get("unresolved_harm", false) else 2 if event.get("independent", false) else 1
		results.append("%s-%d" % [key, result])
	return results


static func unlock(profile: Dictionary, model, results: Array) -> bool:
	if results.is_empty() or results != conclude(model): return false
	for id: String in results:
		if not model.catalog.endings.has(id): return false
	for id: String in results:
		if not id in profile.unlocked: profile.unlocked.append(id)
	return true


static func gallery(profile: Dictionary, model) -> Array:
	var result: Array = []
	for id: String in model.catalog.endings:
		var visible: bool = id in profile.unlocked
		result.append({"title": model.catalog.endings[id].title if visible else "Не открыто", "layer": model.catalog.endings[id].layer, "opened": visible})
	return result
