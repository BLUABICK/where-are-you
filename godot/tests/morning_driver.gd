extends RefCounted
static func prepare(app, route: String = "walk", write_first: bool = false) -> void:
 var Home = preload("res://scripts/novel/home_episode.gd")
 if app.phone_view.model.state.flags.get("home_step","wake")=="wake": Home.act(app,"bath")
 Home.act(app,"call")
 var phone = app.phone_view.model
 if phone.state.call.status=="incoming": phone.accept_call()
 else: phone.tick(2)
 for guard: int in range(12):
  if phone.state.call.status=="idle": break
  if phone.call_node().has("choices"): phone.choose_call(phone.call_node().choices[0].id)
  else: assert(phone.advance_call())
 preload("res://scripts/novel/morning.gd").sync(app)
 app.phone_view.close()
 preload("res://scripts/novel/morning.gd").sync(app)
 var partner: String = "artem" if app.model.state.hero=="alyona" else "alyona"
 assert(phone.outgoing_call(partner))
 phone.tick(2)
 assert(phone.state.call.definition=="line_busy")
 phone.end_call("failed")
 Home.act(app,"write" if write_first else "eat")
 Home.act(app,"chat")
 if app.model.state.hero=="alyona":
  assert(phone.choose("meetup","ask"))
  phone.tick(1)
 assert(phone.choose("meetup",route))
 phone.tick(1)
 app.phone_view.close()
 preload("res://scripts/novel/morning.gd").sync(app)
 if write_first: Home.act(app,"eat")
 Home.act(app,"skip")
 while app.transition_running: await app.get_tree().process_frame
 assert(app.model.state.demo.node==1 and phone.state.clock=="18:00")
