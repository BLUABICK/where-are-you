extends RefCounted
const PROFILE_PATH := "res://resources/phone/profiles.json"
const CONTENT_PATH := "res://resources/phone/demo.json"
const FAMILY_PATH := "res://resources/story/ambient_cast.json"
const MEME := "res://assets/ui/easter_eggs/ulan_ude_exists.png"
const PARTNERS := {"artem": "alyona", "alyona": "artem", "vadim": "artem", "vanya_senior": "alisa", "alisa": "vanya_senior", "gleb": "dasha", "dasha": "gleb", "matvey": "gleb", "vanya_junior": "matvey"}
var profiles: Dictionary = {}
var content: Dictionary = {}
var family: Dictionary = {}


func _init() -> void:
	var source := read_json(PROFILE_PATH)
	for profile: Dictionary in source.get("profiles", []): profiles[profile.id] = profile
	content = read_json(CONTENT_PATH)
	family = read_json(FAMILY_PATH)


static func read_json(path: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK: return {}
	return parser.data if parser.data is Dictionary else {}


func profile(id: String) -> Dictionary:
	return profiles.get(id, {})


func contacts(hero: String) -> Dictionary:
	var result: Dictionary = {}
	for id: String in profiles:
		if id != hero: result[id] = {"id": id, "name": profiles[id].name, "accent": profiles[id].accent}
	result.company = {"id": "company", "name": "Компания", "accent": "8ca8c5", "callable": false}
	for person: Dictionary in content.get("contacts", []): result[person.id] = person.duplicate(true)
	var relative: Dictionary = family.get("draft_private_threads", {}).get(hero, {})
	if not relative.is_empty(): result[relative.id] = {"id": relative.id, "name": relative.title, "accent": profiles[hero].accent}
	return result


func threads(hero: String) -> Dictionary:
	if not profiles.has(hero): return {}
	var partner: String = PARTNERS[hero]
	var result := {
		"meetup": {"id": "meetup", "contact": partner, "title": profiles[partner].name, "subtitle": "Недавно в сети", "conversation": "meetup", "cursor": content.conversations.meetup.entry, "done": false, "waiting": false, "unread": 1, "messages": []},
		"company": {"id": "company", "contact": "company", "title": "Компания", "subtitle": "Общий чат", "conversation": "", "cursor": "", "done": true, "waiting": false, "unread": 1, "messages": [
			{"sender": "contact", "author": "Яна", "body": "Кто уже на улице?"},
			{"sender": "contact", "author": "Ира", "body": "Я попозже выйду, ещё дома застряла"},
			{"sender": "contact", "author": "Мемы компании", "body": "Улан удэ существует", "image": "meme"}]}
	}
	var relative: Dictionary = family.get("draft_private_threads", {}).get(hero, {})
	if not relative.is_empty():
		var messages: Array = []
		for message: Dictionary in relative.messages:
			var own: bool = message.sender == profiles[hero].name or (hero == "vanya_junior" and message.sender == "Ваня")
			messages.append({"sender": "self" if own else "contact", "author": message.sender, "body": message.body})
		result[relative.id] = {"id": relative.id, "contact": relative.id, "title": relative.title, "subtitle": "Личная переписка", "conversation": "", "cursor": "", "done": true, "waiting": false, "unread": 0, "messages": messages}
	var available_contacts: Dictionary = contacts(hero)
	if hero == "artem" and result.has("artem_older_sister"):
		var sister: Dictionary = result.artem_older_sister
		sister.messages = []
		sister.conversation = "sister_artem"
		sister.cursor = "hello"
		sister.done = false
	for template: Dictionary in content.get("threads", []):
		if not "*" in template.get("owners", []) and not hero in template.get("owners", []): continue
		var person_id: String = PARTNERS[hero] if template.contact == "partner" else template.contact
		if not available_contacts.has(person_id) or result.has(template.id): continue
		var conversation: String = template.get("conversation", "")
		result[template.id] = {"id": template.id, "contact": person_id, "title": template.get("title", available_contacts[person_id].name), "subtitle": template.get("subtitle", "Личная переписка"), "conversation": conversation, "cursor": content.conversations.get(conversation, {}).get("entry", ""), "done": conversation.is_empty(), "waiting": false, "unread": int(template.get("unread", 0)), "messages": template.get("messages", []).duplicate(true)}
	return result


func conversation_node(thread: Dictionary) -> Dictionary:
	return content.get("conversations", {}).get(thread.get("conversation", ""), {}).get("nodes", {}).get(thread.get("cursor", ""), {})


func option(thread: Dictionary, id: String) -> Dictionary:
	for item: Dictionary in conversation_node(thread).get("choices", []):
		if item.id == id: return item
	return {}
