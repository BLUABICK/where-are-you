extends Control
signal touched(point: Vector2)
var rules
var photo: Texture2D
var pulse := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	photo = load("res://assets/backgrounds/sea_evening.png")

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: touched.emit(event.position/size)
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT: touched.emit(event.position/size)

func _draw() -> void:
	if rules == null: return
	draw_rect(Rect2(Vector2.ZERO, size), Color("263c43"))
	if rules.hero == "artem":
		for i: int in range(2):
			var left: float = size.x*(.06+i*.49)
			var rect := Rect2(left, size.y*.18, size.x*.39, size.y*.47)
			draw_style_box(preload("res://scripts/phone/ui/ui.gd").style(Color("0f2029"), 18, 0), rect.grow(10))
			draw_rect(Rect2(rect.get_center().x-10, rect.end.y, 20, 24), Color("0f2029"))
			var color := Color("f4dba6").lerp(Color("a75e35"), rules.heat[i])
			draw_style_box(preload("res://scripts/phone/ui/ui.gd").style(color if rules.sides[i] != 2 else Color("8ed7c1"), 12, 0), rect)
			draw_style_box(preload("res://scripts/phone/ui/ui.gd").style(color.lightened(.18), 9, 0), rect.grow(-7))
			for crumb: int in range(18):
				var dot := rect.position+Vector2(14+fmod(crumb*31.0, rect.size.x-28), 14+fmod(crumb*47.0, rect.size.y-28))
				draw_rect(Rect2(dot, Vector2(3, 3)), color.darkened(.12))
			draw_rect(Rect2(rect.get_center()-Vector2(11, 8), Vector2(22, 16)), Color("efd38b"))
			var bar := Rect2(left, size.y*.78, size.x*.39, 16)
			draw_rect(bar, Color("42545b"))
			draw_rect(Rect2(bar.position+Vector2(bar.size.x*.5, 0), Vector2(bar.size.x*.35, 16)), Color("cfb77c"))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x*minf(1, rules.heat[i]), 16)), Color("f4e8bd"))
			var dots: int = mini(2, rules.sides[i])
			for dot: int in range(dots): draw_circle(Vector2(left+12+dot*22, size.y*.1), 6, Color("8ed7c1"))
	else:
		draw_texture_rect(photo, Rect2(Vector2.ZERO, size), false)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.04, .09, .15, .3*(1-rules.light())))
		var goal: Vector2 = rules.target*size
		draw_circle(goal, 12, Color("f4d48e"), false, 3)
		draw_line(goal-Vector2(18, 0), goal+Vector2(18, 0), Color("f4d48e"), 2)
		draw_line(goal-Vector2(0, 18), goal+Vector2(0, 18), Color("f4d48e"), 2)
		var focus := Rect2(rules.frame*size-Vector2(size.x*.14, size.y*.17), Vector2(size.x*.28, size.y*.34))
		draw_rect(focus, Color("fff4d2"), false, 3)
	if pulse>0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, .95, .8, pulse*.3))
