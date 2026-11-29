extends SceneTree
const Rules = preload("res://scripts/phone/minigames/rules.gd")
const Phone = preload("res://scenes/phone/phone.tscn")
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var r = Rules.new()
 r.start("artem")
 assert(not r.flip(0) and r.sides[0]==0)
 r.tick(7)
 assert(r.heat[0]==0 and r.served==0)
 r.heat[0]=.65
 assert(r.flip(0) and r.score==0)
 r.tick(7)
 assert(r.quality[0]==0 and r.score==0)
 r.running=false
 r.tick(10)
 assert(r.heat[0]==0)
 var phone = Phone.instantiate()
 root.add_child(phone)
 for hero: String in ["artem","alyona"]:
  phone.configure(hero)
  phone.open("games")
  var game = phone.page_node
  game.start_button.pressed.emit()
  assert(game.rules.running and not game.start_button.visible)
  if hero=="artem":
   for batch: int in range(3):
    for side: int in range(2):
     for index: int in range(2):
      game.rules.heat[index]=.65
      game.controls.get_child(0).get_child(index).pressed.emit()
   assert(game.rules.served==6 and game.rules.score==600)
  else:
   game.rules.time=PI*1.5/.9
   game.rules.frame=game.rules.target
   assert(not game.rules.shoot())
   for shot: int in range(3):
    game.rules.time=PI*.5/.9
    game.touch(game.rules.target)
    game.controls.get_child(1).pressed.emit()
   assert(game.rules.round==3 and game.rules.score==300)
  assert(not game.rules.running and game.start_button.visible)
  assert(game.saved and int(phone.model.state.flags["minigame_best_"+hero])==game.rules.score)
  var snapshot: Dictionary = phone.model.export_state()
  assert(preload("res://scripts/phone/phone_state.gd").valid_snapshot(snapshot,hero))
  assert(phone.configure(hero,snapshot))
  phone.open("games")
  game=phone.page_node
  game.start()
  var elapsed: float = game.rules.time
  phone.close()
  await process_frame
  await process_frame
  assert(game.rules.time==elapsed)
  phone.open("games")
  assert(phone.model.state.flags["minigame_best_"+hero]>0)
 var app = preload("res://scripts/ui/app.gd").new()
 root.add_child(app)
 app.start_game("artem",false)
 app.choose_demo("walk")
 app._process(.4)
 assert(app.portraits.artem.scale!=Vector2.ONE)
 app.update_setting("reduced_motion",true)
 app._process(.1)
 assert(app.portraits.artem.scale==Vector2.ONE)
 var audio = root.get_node("Audio")
 audio.settings({"typing_sound":false})
 var previous: int = audio.last_type_msec
 audio.type_tick()
 assert(audio.last_type_msec==previous)
 audio.settings({"typing_sound":true})
 audio.focus_paused=false
 audio.last_type_msec=-1000
 audio.type_tick()
 assert(audio.type_player.stream!=null and audio.last_type_msec>=previous and audio.last_type_msec!=-1000)
 print("MINIGAMES_PASS: two playable UI loops, timing/overheat/light, scores, replay/save, hidden pause, breathing/reduced motion, typing mute")
 audio.quit_game()
