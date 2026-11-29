extends SceneTree
const Story = preload("res://scripts/novel/story_state.gd")
func _initialize() -> void:
 var model = Story.new()
 assert(not model.apply_npc_choice("YN-01","YN-01.1","yana"))
 assert(not model.observe("original_photo","artem"))
 assert(not model.record_world_fact("contact","lost"))
 assert(model.personal_result("artem").is_empty())
 assert(Story.resolve_primary(model.facts()).is_empty())
 model.new_game("artem")
 var good: Dictionary = model.export_state()
 var cases: Array = []
 for field: String in ["hero","actors","wishes","world","demo","permissions","knowledge","personal","history","act"]:
  for bad: Variant in [null,17,"unexpected",[],{}]:
   var copy: Dictionary = good.duplicate(true)
   copy[field]=bad
   cases.append(copy)
 var fractional: Dictionary = good.duplicate(true)
 fractional.act=1.5;cases.append(fractional)
 var demo: Dictionary = good.duplicate(true)
 demo.demo.finished=true;cases.append(demo)
 var extra: Dictionary = good.duplicate(true)
 extra.actors.bogus={};cases.append(extra)
 var history: Dictionary = good.duplicate(true)
 history.history=[{"node":"G-01","actor":"bogus","option":"G-01.1"}];cases.append(history)
 var flag: Dictionary = good.duplicate(true)
 flag.actors.artem.repair_requested="pretend";cases.append(flag)
 var relationship: Dictionary = good.duplicate(true)
 relationship.relationships={"AA":{"pressure":17}};cases.append(relationship)
 for copy: Dictionary in cases:
  if copy == good: continue
  assert(not model.import_state(copy))
  assert(model.export_state() == good)
 print("CORRUPTION_PASS: malformed state matrix, fractional acts, inconsistent demo, unknown history, no partial mutation")
 quit()
