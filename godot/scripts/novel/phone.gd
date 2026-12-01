extends RefCounted
const MEME := "res://assets/ui/easter_eggs/ulan_ude_exists.png"
const AMBIENT_CAST := "res://resources/story/ambient_cast.json"
const MESSAGES := [
	{"sender": "Общий чат", "body": "Как насчёт короткой прогулки?"},
	{"sender": "Общий чат", "body": "Можно решить на месте. Без спешки."},
	{"sender": "Мемы компании", "body": "Улан удэ существует", "image": MEME}
]


static func messages(model) -> Array:
	return [] if model.state.is_empty() else MESSAGES.duplicate(true)


static func private_threads(model) -> Array:
	if model.state.is_empty(): return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(AMBIENT_CAST))
	if not parsed is Dictionary: return []
	var thread: Dictionary = parsed.get("draft_private_threads", {}).get(model.state.hero, {})
	return [] if thread.is_empty() else [thread.duplicate(true)]
