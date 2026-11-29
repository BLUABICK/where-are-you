extends RefCounted
const INK := Color("ecdfbd")
const MUTED := Color("9ba9ad")
const GOLD := Color("d7aa67")
static func box(color: Color = Color("14262e"), padding: int = 20) -> StyleBoxFlat:
 var b := StyleBoxFlat.new()
 b.bg_color=color
 b.border_color=Color("566970")
 b.set_border_width_all(2)
 b.set_content_margin_all(padding)
 b.shadow_color=Color(0.01,0.025,0.035,0.7)
 b.shadow_size=4
 b.shadow_offset=Vector2(4,4)
 return b
static func theme() -> Theme:
 var t := Theme.new()
 var f: FontFile = load("res://assets/ui/fonts/PixelifySans.ttf")
 f.antialiasing=TextServer.FONT_ANTIALIASING_GRAY
 f.subpixel_positioning=TextServer.SUBPIXEL_POSITIONING_AUTO
 t.default_font=f
 t.default_font_size=36
 for kind: String in ["Label","Button","CheckButton","OptionButton"]:
  t.set_color("font_color",kind,INK)
 for state: String in ["normal","hover","pressed","focus","disabled"]:
  var b := box(Color("1b333d") if state == "normal" else Color("34515a") if state in ["hover","focus"] else Color("0d1d25"),16)
  b.border_color=GOLD if state in ["hover","focus"] else Color("526268")
  t.set_stylebox(state,"Button",b)
  t.set_stylebox(state,"OptionButton",b)
 t.set_color("font_disabled_color","Button",Color("64777b"))
 t.set_color("font_hover_color","Button",Color("fff1cb"))
 t.set_color("font_focus_color","Button",Color("fff1cb"))
 t.set_stylebox("panel","PanelContainer",box())
 t.set_stylebox("slider","HSlider",box(Color("32474e"),2))
 t.set_stylebox("grabber_area","HSlider",box(GOLD,2))
 t.set_stylebox("panel","TabContainer",box(Color("10222b"),24))
 for state: String in ["tab_selected","tab_unselected","tab_hovered","tab_disabled"]:
  t.set_stylebox(state,"TabContainer",box(Color("28424c") if state=="tab_selected" else Color("10222b"),18))
 t.set_color("font_selected_color","TabContainer",INK)
 t.set_color("font_unselected_color","TabContainer",MUTED)
 return t
static func label(text: String, size: int = 36, color: Color = INK) -> Label:
 var l := Label.new()
 l.text=text
 l.add_theme_font_size_override("font_size",size)
 l.add_theme_color_override("font_color",color)
 l.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return l
static func button(text: String, action: Callable) -> Button:
 var b := Button.new()
 b.text=text
 b.custom_minimum_size.y=64
 animate_button(b)
 b.pressed.connect(action)
 return b
static func animate_button(b: Button) -> void:
 b.pressed.connect(func():
  var audio := (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Audio")
  if audio!=null and not b.disabled: audio.tap())
 b.mouse_entered.connect(func():
  var audio := (Engine.get_main_loop() as SceneTree).root.get_node_or_null("Audio")
  if audio!=null and not b.disabled: audio.feedback("hover"))
 b.resized.connect(func(): b.pivot_offset=b.size/2)
 b.mouse_entered.connect(func(): button_scale(b,1.035))
 b.mouse_exited.connect(func(): button_scale(b,1.0))
 b.button_down.connect(func(): button_scale(b,0.98))
 b.button_up.connect(func(): button_scale(b,1.035 if b.is_hovered() else 1.0))
static func button_scale(b: Button, amount: float) -> void:
 if b.disabled or not b.is_inside_tree(): return
 if b.get_tree().root.get_meta("reduced_motion",false):
  b.scale=Vector2.ONE
  return
 if b.has_meta("hover_tween"):
  var old: Tween = b.get_meta("hover_tween")
  if is_instance_valid(old): old.kill()
 var tw := b.create_tween()
 b.set_meta("hover_tween",tw)
 tw.tween_property(b,"scale",Vector2.ONE*amount,0.08 if amount<1.0 else 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
static func clear(parent: Node) -> void:
 for n: Node in parent.get_children():
  parent.remove_child(n)
  n.queue_free()
