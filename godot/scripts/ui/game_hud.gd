extends RefCounted

static func mount(app) -> void:
	var hud = preload("res://scenes/ui/components/game_hud.tscn").instantiate()
	hud.name = "GameHUD"
	app.page_root.add_child(hud)
	var index := 0
	for item: Array in [["phone", "calls", "Телефон", app.show_phone], ["journal", "news", "Записи", app.show_journal], ["pause", "pause", "Пауза", app.show_pause]]:
		var button: Button = hud.get_child(index)
		index += 1
		preload("res://scripts/ui/pixel_style.gd").animate_button(button)
		button.pressed.connect(func(): app.navigate_to(item[3]) if item[0] == "journal" else item[3].call())
		button.disabled = item[0] != "pause" and not app.feature(item[0])
		var icon = button.get_child(0)
		icon.kind = item[1]
		icon.ink = Color("ecdfbd") if not button.disabled else Color("64777b")
		app.game_actions[item[0]] = button
