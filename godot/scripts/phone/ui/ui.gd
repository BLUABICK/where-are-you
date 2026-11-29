extends RefCounted
const Icon = preload("res://scripts/phone/ui/icon.gd")
const INK := Color("213433")
const MUTED := Color("718581")
const PAGE := Color("f4f7f5")

static func style(color: Color, radius: int = 16, padding: int = 12) -> StyleBoxFlat:
 var result := StyleBoxFlat.new()
 result.bg_color=color
 result.set_corner_radius_all(radius)
 result.set_content_margin_all(padding)
 return result

static func theme() -> Theme:
 var result := Theme.new()
 result.default_font=preload("res://scripts/ui/pixel_style.gd").theme().default_font
 result.default_font_size=23
 result.set_color("font_color","Label",INK)
 result.set_color("font_color","Button",INK)
 for state: String in ["hover","pressed","focus","hover_pressed"]:
  result.set_color("font_"+state+"_color","Button",INK)
 for state: String in ["normal","hover","pressed","focus","disabled"]:
  var box := style(Color("e8eeeb") if state == "normal" else Color("d9e6e0") if state != "disabled" else Color("e2e7e4"),3,12)
  if state == "focus":
   box.border_color=Color("4d8f7c")
   box.set_border_width_all(2)
  result.set_stylebox(state,"Button",box)
 result.set_color("font_disabled_color","Button",MUTED)
 return result

static func label(text: String, font_size: int = 23, color: Color = INK, wrap: bool = false) -> Label:
 var result := Label.new()
 result.text=text
 result.add_theme_font_size_override("font_size",font_size)
 result.add_theme_color_override("font_color",color)
 if wrap: result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 result.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return result

static func column(parent: Control, margin: int = 18, separation: int = 14) -> VBoxContainer:
 var outer := MarginContainer.new()
 outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for side: String in ["left","right","top","bottom"]: outer.add_theme_constant_override("margin_"+side,margin)
 parent.add_child(outer)
 var result := VBoxContainer.new()
 result.add_theme_constant_override("separation",separation)
 outer.add_child(result)
 return result

static func button(text: String, callback: Callable, tint: Color = Color("e8eeeb")) -> Button:
 var result := Button.new()
 result.text=text
 result.custom_minimum_size.y=48
 for state: String in ["font_color","font_hover_color","font_pressed_color","font_focus_color","font_hover_pressed_color"]:
  result.add_theme_color_override(state,INK)
 result.add_theme_stylebox_override("normal",style(tint,3,12))
 result.add_theme_stylebox_override("hover",style(tint.darkened(0.05),3,12))
 result.add_theme_stylebox_override("pressed",style(tint.darkened(0.12),3,12))
 result.pressed.connect(callback)
 preload("res://scripts/ui/pixel_style.gd").animate_button(result)
 return result

static func icon(kind: String, color: Color = Color.WHITE, extent: int = 30) -> Control:
 var result = Icon.new()
 result.kind=kind
 result.ink=color
 result.custom_minimum_size=Vector2(extent,extent)
 return result

static func icon_button(kind: String, callback: Callable, tooltip: String = "") -> Button:
 var result := button("",callback)
 result.custom_minimum_size=Vector2(46,46)
 result.tooltip_text=tooltip
 var glyph := icon(kind,INK,27)
 glyph.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
 glyph.position=Vector2(-13.5,-13.5)
 glyph.size=Vector2(27,27)
 result.add_child(glyph)
 return result

static func header(parent: VBoxContainer, title: String, back: Callable) -> HBoxContainer:
 var row := HBoxContainer.new()
 row.add_theme_constant_override("separation",10)
 parent.add_child(row)
 row.add_child(icon_button("back",back,"Назад"))
 var text := label(title,28)
 text.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
 row.add_child(text)
 return row

static func avatar(text: String, color: Color, extent: int = 54) -> Control:
 var result := CenterContainer.new()
 result.custom_minimum_size=Vector2(extent,extent)
 result.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 result.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
 var circle := Panel.new()
 circle.custom_minimum_size=Vector2(extent,extent)
 circle.add_theme_stylebox_override("panel",style(color,extent/2,0))
 circle.mouse_filter=Control.MOUSE_FILTER_IGNORE
 result.add_child(circle)
 var initial := label(text.left(1).to_upper(),int(extent*0.43),Color.WHITE)
 initial.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 initial.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 initial.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 circle.add_child(initial)
 result.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return result

static func clear(parent: Node) -> void:
 for child: Node in parent.get_children():
  parent.remove_child(child)
  child.queue_free()

static func scroll_list(parent: VBoxContainer) -> VBoxContainer:
 var scroll := ScrollContainer.new()
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 parent.add_child(scroll)
 var result := VBoxContainer.new()
 result.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 result.add_theme_constant_override("separation",12)
 scroll.add_child(result)
 return result

static func primary(text: String, callback: Callable, accent: Color) -> Button:
 var result := button(text,callback,accent.darkened(0.3))
 result.add_theme_color_override("font_color",Color.WHITE)
 result.add_theme_color_override("font_hover_color",Color.WHITE)
 result.add_theme_color_override("font_pressed_color",Color.WHITE)
 result.add_theme_color_override("font_focus_color",Color.WHITE)
 result.add_theme_color_override("font_hover_pressed_color",Color.WHITE)
 result.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 return result
