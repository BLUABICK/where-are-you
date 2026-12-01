extends RefCounted
## Compatibility for historical Script.new() callers. New callers instantiate PackedScene.

static func ensure(target: Control, scene_path: String, marker: NodePath) -> void:
	if target.has_node(marker):
		return
	var template: Control = load(scene_path).instantiate()
	var ownership: Array = []
	_collect_owners(template, ownership)
	target.custom_minimum_size = template.custom_minimum_size
	for child: Node in template.get_children():
		template.remove_child(child)
		target.add_child(child)
	for item: Array in ownership:
		item[0].owner = target if item[1] == template else item[1]
	template.free()

static func _collect_owners(node: Node, result: Array) -> void:
	for child: Node in node.get_children():
		result.append([child, child.owner])
		_collect_owners(child, result)
