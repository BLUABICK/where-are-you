extends RefCounted
var nodes: Dictionary

func _init() -> void:
	nodes = JSON.parse_string(FileAccess.get_file_as_string("res://resources/story/demo_walk.json")).nodes

func current(state: Dictionary) -> Dictionary:
	return nodes.get(scene_id(state), {})

func scene_id(state: Dictionary) -> String:
	if int(state.demo.node) == 0: return "intro"
	return state.demo.get("scene", "meet_walk" if state.demo.route == "walk" else "meet_rest")

func text(node: Dictionary, hero: String) -> String:
	var value: Variant = node.get("text", "")
	return value.get(hero, value.get("artem", "")) if value is Dictionary else str(value)

func speaker(node: Dictionary, hero: String) -> String:
	var who: String = node.get("speaker", "narrator")
	return hero if who == "self" else ("alyona" if hero == "artem" else "artem") if who == "partner" else who
