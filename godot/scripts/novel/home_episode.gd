extends RefCounted
const UI = preload("res://scripts/ui/pixel_style.gd")
static func render(app) -> void:
 app.page("play")
 app.portraits.clear()
 app.background.texture=app.cached_texture("res://assets/backgrounds/artem_home_morning.png" if app.model.state.hero=="artem" else "res://assets/backgrounds/bedroom_night.png")
 app.get_node("/root/Audio").music("night" if app.model.state.demo.get("finished",false) else "intimate")
 app.get_node("/root/Audio").ambience("")
 app._ensure_phone()
 app.phone_view.set_process(true)
 var phone = app.phone_view.model
 var f: Dictionary = phone.state.flags
 if not f.get("story_morning",false):
  f["story_morning"]=true
  f["home_step"]="wake"
  phone.state.clock="10:00"
  var thread: Dictionary = phone.state.threads.meetup
  thread.messages=[]
  thread.cursor=""
  thread.done=true
  thread.unread=0
  for id: String in phone.state.threads:
   for message: Dictionary in phone.state.threads[id].messages: message.time="Вчера"
 var step: String = f.get("home_step","call")
 var returned: bool = f.get("home_returned",false)
 if returned: step="photos_done" if f.get("photos_sent",false) else "home"
 elif f.get("walk_ready",false): step="ready" if f.get("ate_breakfast",false) else "eat_after"
 app.set_meta("morning_ui",step)
 var alyona: bool = app.model.state.hero=="alyona"
 var texts := {
  "wake":"Солнечный свет пробивается через занавески. Где-то за стеной шумит вода. Ещё немного полежать — или всё-таки вставать?",
  "bath":"После прохладной воды уже легче открыть глаза. «Ну всё, теперь точно не усну». На столе оживает телефон." if not alyona else "Ты умываешься и возвращаешься в комнату. «Надо бы сегодня с Артёмом выбратьться. А то всё собираемся». Можно ему позвонить.",
  "bed":"Ты ещё минут десять лежишь под одеялом. «Ладно, пора вставать». Рядом начинает вибрировать телефон." if not alyona else "Ты листаешь телефон, ещё сидя на кровати. «А не позвать ли Артёма погулять? Вроде оба сегодня свободны».",
  "call":"Телефон снова под рукой. Надо договорить про вечер.",
  "breakfast":"После звонка ты идёшь на кухню. «Теперь бы позавтракать». Чайник уже шумит." if not alyona else "«Так, погулять договорились. А завтракать-то я ещё не завтракала». Можно сначала поесть, а можно сразу уточнить у Артёма, где встречаться.",
  "chat":"Ты допиваешь чай. На телефоне сообщение от Алёны: надо договориться, во сколько и где встретиться." if not alyona else "Нужно уточнить время и место. Откроешь переписку с Артёмом?",
  "eat_after":"«Договорились. А теперь наконец поем». Ты откладываешь телефон и идёшь завтракать.",
  "ready":"Завтрак съеден, встреча назначена. До вечера ещё полно времени. «Ладно, пойду делами займусь».",
  "home":"Ты возвращаешься в свою квартиру, снимаешь обувь и садишься отдохнуть. «Надо бы у Алёны фотографии попросить»." if not alyona else "Ты возвращаешься домой и кладёшь телефон на стол. «Фотки же остались. Спрошу у Артёма, скинуть ли ему».",
  "photos_done":"На экране — фотографии с прогулки. «Хорошо всё-таки выбрались». Можно заканчивать вечер."}
 var panel := PanelContainer.new()
 panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 panel.offset_left=80
 panel.offset_right=-80
 panel.offset_top=-475
 panel.offset_bottom=-35
 app.page_root.add_child(panel)
 var column := VBoxContainer.new()
 column.add_theme_constant_override("separation",16)
 panel.add_child(column)
 column.add_child(UI.label(("Дома · " if returned else "Утро · ")+phone.state.clock,30,UI.GOLD))
 app.words=RichTextLabel.new()
 app.words.fit_content=true
 app.words.custom_minimum_size.y=100
 app.words.add_theme_font_size_override("normal_font_size",32)
 app.words.text=texts.get(step,texts.call)
 app.words.visible_characters=0
 column.add_child(app.words)
 app.reveal=0
 app.game_actions={}
 var choices: Array = []
 match step:
  "wake": choices=[["Пойти умыться","bath"],["Полежать ещё десять минут","bed"]]
  "bath","bed","call": choices=[["Позвонить Артёму" if alyona else "Посмотреть, кто звонит","call"]]
  "breakfast": choices=[["Сначала позавтракать","eat"],["Сначала написать Артёму","write"]] if alyona else [["Позавтракать","eat"]]
  "chat": choices=[["Открыть переписку","chat"]]
  "eat_after": choices=[["Позавтракать","eat"]]
  "ready": choices=[["Пойти заниматься делами","skip"]]
  "home": choices=[["Написать Артёму про фотографии" if alyona else "Позвонить Алёне и попросить фотографии","photos"]]
  "photos_done": choices=[["Посмотреть переписку","chat"],["Завершить вечер","end"]]
 for item: Array in choices:
  var button := UI.button(item[0],func(): act(app,item[1]))
  column.add_child(button)
  app.game_actions[item[1]]=button
  if not app.game_actions.has("begin"): app.game_actions.begin=button
 preload("res://scripts/ui/game_hud.gd").mount(app)
 phone.changed.emit()
 app.checkpoint()
static func act(app, action: String) -> void:
 var phone = app.phone_view.model
 var f: Dictionary = phone.state.flags
 match action:
  "bath","bed":
   f["home_step"]=action
   phone.state.clock="10:10"
   render(app)
   if app.model.state.hero=="artem" and not f.get("morning_rung",false):
    f["morning_rung"]=true
    phone.incoming_call("morning_artem","alyona")
  "call":
   if phone.state.call.status=="idle": phone.outgoing_call("artem" if app.model.state.hero=="alyona" else "alyona","morning_alyona" if app.model.state.hero=="alyona" else "morning_artem_return")
   app.phone_view.open()
  "eat","write":
   if action=="eat": f["ate_breakfast"]=true
   f["home_step"]="chat"
   phone.state.clock="10:40"
   if not f.get("chat_started",false):
    f["chat_started"]=true
    var thread: Dictionary = phone.state.threads.meetup
    thread.cursor="prep_"+app.model.state.hero
    thread.done=false
    phone._advance("meetup")
   phone.changed.emit()
   render(app)
  "chat": app.phone_view.open("chat","meetup")
  "skip": skip(app)
  "photos":
   if app.model.state.hero=="artem": phone.outgoing_call("alyona")
   app.phone_view.open("chat","meetup" ) if app.model.state.hero=="alyona" else app.phone_view.open()
  "end":
   f["episode_complete"]=true
   phone.changed.emit()
   app.show_demo_result()
static func sync(app) -> void:
 if not is_instance_valid(app.phone_view) or not app.model.state.demo.get("morning",false): return
 var phone = app.phone_view.model
 var f: Dictionary = phone.state.flags
 if not f.get("morning_called",false):
  for call: Dictionary in phone.state.call_history:
   if call.definition in ["morning_artem","morning_alyona","morning_artem_return"] and call.outcome=="completed":
    f["morning_called"]=true
    f["home_step"]="breakfast"
    phone.changed.emit()
    break
 if f.get("home_returned",false) and not f.get("photos_sent",false):
  var request_finished := false
  for call: Dictionary in phone.state.call_history:
   if call.definition=="ask_photos" and call.outcome=="completed": request_finished=true
  if (f.get("photos_requested",false) and request_finished) or f.get("send_photos",false):
   f["photos_sent"]=true
   phone._message("meetup","self" if app.model.state.hero=="alyona" else "contact","Держи :)","","read","walk_photo")
   phone.state.threads.meetup.done=true
   phone.state.threads.meetup.cursor=""
   phone.changed.emit()
 if f.get("episode_complete",false): return
 var stage: String = ("photos_done" if f.get("photos_sent",false) else "home") if f.get("home_returned",false) else ("ready" if f.get("ate_breakfast",false) else "eat_after") if f.get("walk_ready",false) else f.get("home_step","wake")
 if (int(app.model.state.demo.node)==0 or f.get("home_returned",false)) and app.screen=="play" and not app.phone_view.is_open and app.get_meta("morning_ui","")!=stage: render(app)
static func after_walk(app) -> void:
 if not is_instance_valid(app.phone_view): return
 var phone = app.phone_view.model
 var f: Dictionary = phone.state.flags
 if not f.get("story_morning",false) or f.get("home_returned",false): return
 f["walk_followup"]=true
 f["home_returned"]=true
 phone.nearby_contacts.clear()
 phone.state.clock="20:40"
 phone.state.threads.meetup.done=false
 phone.state.threads.meetup.cursor="send_offer" if app.model.state.hero=="alyona" else ""
 if app.model.state.hero=="alyona": phone._advance("meetup")
 phone.changed.emit()
static func skip(app) -> void:
 var phone = app.phone_view.model
 if not phone.state.flags.get("walk_ready",false) or not phone.state.flags.get("ate_breakfast",false): return
 var layer := CanvasLayer.new()
 layer.layer=112
 var black := ColorRect.new()
 black.color=Color.BLACK
 black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 layer.add_child(black)
 layer.name="TimeSkip"
 var title := UI.label("Несколько часов спустя\n18:00",52)
 title.add_theme_font_override("font",UI.theme().default_font)
 title.visible_characters=0
 title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 title.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 black.add_child(title)
 app.add_child(layer)
 app.transition_running=true
 if DisplayServer.get_name()!="headless":
  black.modulate.a=0
  await app.create_tween().tween_property(black,"modulate:a",1.0,.3).finished
  var type_in: Tween = app.create_tween()
  type_in.tween_property(title,"visible_characters",title.text.length(),1.35)
  await type_in.finished
  await app.get_tree().create_timer(.6).timeout
 phone.state.clock="18:00"
 phone.state.flags["walk_started"]=true
 phone.state.threads.meetup.done=true
 phone.state.threads.meetup.cursor=""
 phone.changed.emit()
 app.choose_demo(phone.state.flags.walk_route)
 if DisplayServer.get_name()!="headless": await app.create_tween().tween_property(black,"modulate:a",0.0,.4).finished
 layer.queue_free()
 app.transition_running=false
