extends RefCounted
static func mount(app) -> void:
 var hud := HBoxContainer.new()
 hud.name="GameHUD"
 hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 hud.offset_left=-300
 hud.offset_right=-48
 hud.offset_top=32
 hud.offset_bottom=100
 hud.add_theme_constant_override("separation",16)
 app.page_root.add_child(hud)
 for item: Array in [["phone","calls","Телефон",app.show_phone],["journal","news","Записи",app.show_journal],["pause","pause","Пауза",app.show_pause]]:
  var button := preload("res://scripts/ui/pixel_style.gd").button("",func(): app.navigate_to(item[3]) if item[0]=="journal" else item[3].call())
  button.custom_minimum_size=Vector2(68,68)
  button.tooltip_text=item[2]
  button.disabled=item[0]!="pause" and not app.feature(item[0])
  var icon = preload("res://scripts/phone/ui/ui.gd").icon(item[1],Color("ecdfbd") if not button.disabled else Color("64777b"),30)
  icon.position=Vector2(19,19)
  icon.size=Vector2(30,30)
  button.add_child(icon)
  hud.add_child(button)
  app.game_actions[item[0]]=button
