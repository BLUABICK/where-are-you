extends SceneTree
const Story = preload("res://scripts/novel/story_state.gd")
const Outcomes = preload("res://scripts/novel/outcomes.gd")
const Store = preload("res://scripts/save/save_store.gd")
func _initialize() -> void:
 var model = Story.new()
 var profile: Dictionary = Store.new("res://temp/verification/outcomes").defaults()
 assert(Outcomes.gallery(profile,model).size() == 90)
 for card: Dictionary in Outcomes.gallery(profile,model): assert(card.title == "Не открыто")
 model.new_game("artem")
 assert(not Outcomes.unlock(profile,model,["E01"]))
 assert(model.state.wishes.AA.artem == "undecided" and model.state.wishes.AA.alyona == "undecided")
 assert(Story.resolve_pair("AA","undecided","continue") == "AA-03")
 assert(Story.resolve_pair("DG","undecided","first_step") == "DG-03")
 model.state.demo.finished=true
 assert(Outcomes.conclude(model).is_empty() and profile.unlocked.is_empty())
 model.state.act=5
 assert(Outcomes.conclude(model).is_empty())
 for actor: String in model.state.actors:
  if model.state.actors[actor].involved: model.state.actors[actor].repeat_position="stop"
 var results: Array = Outcomes.conclude(model)
 assert(results.size() == 1 and results[0] == "E08")
 assert(Outcomes.unlock(profile,model,results))
 var opened := 0
 for card: Dictionary in Outcomes.gallery(profile,model):
  if card.opened: opened += 1
 assert(opened == 1)
 assert(not Outcomes.unlock(profile,model,["bogus"]))
 model.new_game("dasha")
 model.state.act=5
 for actor: String in model.state.actors:
  if model.state.actors[actor].involved: model.state.actors[actor].repeat_position="stop"
 model.state.wishes.DG={"dasha":"first_step","gleb":"first_step"}
 results = Outcomes.conclude(model,{"DG":{"observed":true,"time_and_independent_life":true}})
 assert("DG-03" in results and not "DG-01" in results)
 model.state.actors.dasha.previous_relationship_ended=true
 assert("DG-01" in Outcomes.conclude(model,{"DG":{"observed":true,"time_and_independent_life":true}}))
 assert("DG-05" in Outcomes.conclude(model,{"DG":{"observed":true,"pressure":true,"time_and_independent_life":true}}))
 print("OUTCOMES_PASS: 90 hidden cards, earned reveal only, pending safeguards, relationship prerequisites")
 quit()
