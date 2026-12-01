extends RefCounted
const TITLES := {"original_photo": "Исходный снимок", "work_time": "Уточнённое время", "dasha_notes": "Личные заметки", "matvey_account": "Услышанный рассказ", "matvey_message": "Сохранённое сообщение", "yana_report": "Пересказ разговора", "vadim_account": "Отдельный рассказ", "private_work_chat": "Личный рабочий разговор", "demo_note": "План пробной прогулки"}


static func entries(model, shared: bool = false) -> Array:
	var ids: Array = model.state.get("shared_evidence", []) if shared else model.state.get("knowledge", {}).get(model.state.get("hero", ""), [])
	var result: Array = []
	for id: String in ids:
		if model.catalog.evidence.has(id):
			result.append({"id": id, "title": TITLES.get(id, "Наблюдение"), "private": not model.catalog.evidence[id].shareable})
	return result
