extends SceneTree
const Story = preload("res://scripts/novel/story_state.gd")
var failures: Array[String] = []
func check(ok: bool, reason: String) -> void:
 if not ok: failures.append(reason)

func _initialize() -> void:
 var model = Story.new()
 var fixtures: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/branch_fixtures.json"))
 for item: Dictionary in fixtures.primary:
  check(Story.resolve_primary(item.facts) == item.expected, "primary:" + str(item))
 for item: Dictionary in fixtures.pairs:
  check(Story.resolve_pair(item.prefix,item.a,item.b,item.pressure,item.independent,item.ready) == item.expected, "pair:" + str(item))
 check(model.catalog.nodes.size() == 63 and model.catalog.endings.size() == 90, "catalog counts")
 for item: Dictionary in model.catalog.characters:
  check(model.new_game(item.id) == item.playable, "hero eligibility:" + item.id)
 for item: Dictionary in model.catalog.nodes:
  for actor: String in item.actors:
   for option: Dictionary in item.options:
    model.new_game(actor if model.character(actor).playable else "artem")
    model.state.act = item.act
    var applied: bool = model.apply_choice(item.id,option.id) if model.character(actor).playable else model.apply_npc_choice(item.id,option.id,actor)
    check(applied, "option:" + option.id + ":" + actor)
    check(not (model.apply_choice(item.id,option.id) if model.character(actor).playable else model.apply_npc_choice(item.id,option.id,actor)), "duplicate decision")
 model.new_game("artem")
 check(not model.apply_choice("YN-01","YN-01.1"), "cannot choose for Yana")
 check(not model.apply_npc_choice("AR-01","AR-01.1","artem"), "cannot override player")
 check(not model.apply_choice("G-17","G-17.1"), "act gate")
 check(Story.resolve_primary(model.facts()) == "", "silence is pending")
 model.state.act = 5
 for actor: String in model.state.actors:
  if model.character(actor).playable:
   if actor == "artem": model.apply_choice("G-17","G-17.1")
   else: model.apply_npc_choice("G-17","G-17.1",actor)
 check(model.facts().repeat == "none", "individual decisions aggregate")
 model.involve_actor("yana")
 check(model.facts().repeat == "pending", "involved NPC has voice")
 model.apply_npc_choice("G-17","G-17.2","yana")
 check(model.facts().repeat == "split", "NPC answer affects outcome")
 model.new_game("gleb")
 check(model.apply_choice("G-06","G-06.1"), "early disclosure")
 check(model.state.actors.gleb.date_explained, "fact disclosed")
 for id: String in ["original_photo","work_time","matvey_account","matvey_message","yana_report"]:
  model.observe(id,"gleb")
  check(not model.share(id,"gleb"), "consent required")
  model.set_permission(id,model.catalog.evidence[id].owner,true)
  check(model.share(id,"gleb"), "consented share")
 check(not model.sufficient_evidence(), "copies do not multiply sources")
 model.observe("vadim_account","vadim");model.share("vadim_account","vadim")
 check(model.sufficient_evidence(), "independent evidence")
 model.observe("private_work_chat","vanya_senior")
 check(not model.share("private_work_chat","vanya_senior"), "private chat excluded")
 check(model.state.knowledge.artem.is_empty(), "knowledge stays separate")
 model.state.act=4
 model.apply_choice("GL-03","GL-03.2")
 check(not model.state.personal.gleb[0], "promise is not repair")
 check(not model.confirm_personal_action("gleb",0,true,true,false), "response matters")
 check(model.confirm_personal_action("gleb",0,true,true,true), "real action accepted")
 check(not model.record_serious_incident({}), "no uncaused incident")
 var snapshot: Dictionary = model.export_state()
 check(model.import_state(snapshot), "state roundtrip")
 snapshot.world.contact = "bogus"
 check(not model.import_state(snapshot), "invalid nested save")
 if failures.is_empty():
  print("SYSTEMS_PASS: independent ending fixtures, all choices, autonomy, consent, chronology, state validation")
  quit(0)
 else:
  for failure: String in failures: printerr(failure)
  quit(1)
