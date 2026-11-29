extends SceneTree
const App = preload("res://scripts/ui/app.gd")
const Phone = preload("res://scripts/novel/phone.gd")
func has_meme(node: Node) -> bool:
 if node is TextureRect and node.texture != null and node.texture.get_width() == 324 and node.texture.get_height() == 235: return true
 for child: Node in node.get_children():
  if has_meme(child): return true
 return false
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var app = App.new()
 root.add_child(app)
 assert(Phone.messages(app.model).is_empty())
 assert(Phone.private_threads(app.model).is_empty())
 assert(app.start_game("artem",false))
 assert(not app.feature("phone"))
 app.unlock_feature("phone")
 app.show_phone("company")
 assert(app.phone_view.is_open and has_meme(app.phone_view.page_node))
 var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Phone.AMBIENT_CAST))
 var people: Dictionary = {}
 for person: Dictionary in cast.people: people[person.id]=person
 assert(people.artem_protagonist_sister.sibling_of == "artem" and people.artem_classmate_sister.sibling_of == "artem_classmate")
 assert(people.vanya_junior_brother_makar.age_years == 12 and people.vanya_junior_brother_makar.school_grade == 7)
 assert(people.gleb_brother_roma.age_years == 12 and people.gleb_brother_roma.school_grade == 5)
 assert(cast.groups[0].nickname_author == "alisa_t" and cast.groups[0].members == ["gleb","matvey","vanya_junior","dasha"])
 for pet: Dictionary in cast.pets:
  if pet.id == "dasha_cat_kokos": assert("Костя" in pet.aliases)
  if pet.id == "matvey_cats": assert(pet.count == 2 and pet.illness_arc.affected_member == null and pet.illness_arc.resolution == "Благополучное выздоровление")
 var expected := {"dasha":"dasha_liza","matvey":"matvey_cat_photos","gleb":"gleb_roma","artem":"artem_older_sister","vadim":"vadim_andrey","vanya_junior":"vanya_makar"}
 var source = preload("res://scripts/phone/phone_state.gd").new()
 for person: Dictionary in app.model.catalog.characters:
  if not person.playable: continue
  assert(source.new_phone(person.id))
  var story = preload("res://scripts/novel/story_state.gd").new()
  story.new_game(person.id)
  var threads: Array = Phone.private_threads(story)
  if expected.has(person.id):
   assert(threads.size()==1 and source.state.threads.has(expected[person.id]))
  else: assert(threads.is_empty())
  for id: String in expected.values(): assert(source.state.threads.has(id)==(expected.get(person.id,"")==id))
 app.show_play()
 app.phone_view.navigate("chat","meetup")
 assert(app.phone_view.model.choose("meetup","walk"))
 app.phone_view.model.tick(1.0)
 assert(app.checkpoint())
 app.show_menu()
 app.select_slot(app.active_slot)
 assert(app.phone_view.model.state.flags.evening_plan=="walk")
 assert(app.model.catalog.characters.size() == 12 and app.model.catalog.nodes.size() == 63)
 print("PHONE_PASS: integrated messenger, unchanged meme, six private family threads, perspective isolation, source canon and phone choices persisted with main slots")
 root.get_node("Audio").quit_game()
