extends Control
@export var kind := "messages"
@export var ink := Color.WHITE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func box(rect: Rect2, radius: int, fill: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)


func _draw() -> void:
	var s: float = minf(size.x, size.y)/32.0
	draw_set_transform((size-Vector2(32, 32)*s)/2.0, 0, Vector2(s, s))
	match kind:
		"pause":
			draw_rect(Rect2(7, 5, 6, 22), ink)
			draw_rect(Rect2(19, 5, 6, 22), ink)
		"messages":
			box(Rect2(3, 5, 26, 20), 6, ink)
			draw_colored_polygon(PackedVector2Array([Vector2(7, 22), Vector2(7, 29), Vector2(15, 23)]), ink)
			for y: int in [11, 17]: draw_line(Vector2(9, y), Vector2(23, y), Color(0, 0, 0, 0.3), 2, true)
		"calls":
			draw_polyline(PackedVector2Array([Vector2(7, 3), Vector2(3, 7), Vector2(7, 17), Vector2(16, 26), Vector2(25, 29), Vector2(29, 25), Vector2(23, 19), Vector2(18, 23), Vector2(9, 14), Vector2(13, 9), Vector2(7, 3)]), ink, 3, true)
		"news":
			box(Rect2(4, 3, 24, 26), 3, ink)
			box(Rect2(8, 7, 7, 7), 1, Color(0, 0, 0, 0.25))
			for y: int in [9, 13, 19, 24]: draw_line(Vector2(18 if y<15 else 8, y), Vector2(24, y), Color(0, 0, 0, 0.3), 2, true)
		"notifications":
			draw_arc(Vector2(16, 15), 9, PI, TAU, 24, ink, 3, true)
			draw_line(Vector2(7, 15), Vector2(5, 25), ink, 3, true)
			draw_line(Vector2(25, 15), Vector2(27, 25), ink, 3, true)
			draw_line(Vector2(5, 25), Vector2(27, 25), ink, 3, true)
			draw_circle(Vector2(16, 29), 2, ink)
		"settings":
			draw_arc(Vector2(16, 16), 8, 0, TAU, 32, ink, 5, true)
			for i: int in range(8):
				var direction := Vector2.from_angle(i*TAU/8)
				draw_line(Vector2(16, 16)+direction*10, Vector2(16, 16)+direction*14, ink, 4, true)
		"camera":
			box(Rect2(3, 8, 26, 21), 3, ink)
			box(Rect2(10, 4, 12, 5), 1, ink)
			draw_circle(Vector2(16, 18), 6, Color("31474d"))
			draw_circle(Vector2(16, 18), 3, ink)
		"games":
			box(Rect2(2, 8, 28, 18), 6, ink)
			draw_line(Vector2(8, 17), Vector2(16, 17), Color(0, 0, 0, 0.35), 2, true)
			draw_line(Vector2(12, 13), Vector2(12, 21), Color(0, 0, 0, 0.35), 2, true)
			draw_circle(Vector2(23, 14), 2, Color(0, 0, 0, 0.35))
			draw_circle(Vector2(26, 19), 2, Color(0, 0, 0, 0.35))
		"back": draw_polyline(PackedVector2Array([Vector2(21, 5), Vector2(10, 16), Vector2(21, 27)]), ink, 3, true)
		"close":
			draw_line(Vector2(7, 7), Vector2(25, 25), ink, 3, true)
			draw_line(Vector2(25, 7), Vector2(7, 25), ink, 3, true)
		"send": draw_colored_polygon(PackedVector2Array([Vector2(3, 3), Vector2(29, 16), Vector2(3, 29), Vector2(8, 18), Vector2(21, 16), Vector2(8, 14)]), ink)
		"case":
			box(Rect2(8, 2, 16, 28), 4, ink)
			draw_circle(Vector2(12, 7), 2, Color(0, 0, 0, 0.4))
		"power":
			draw_arc(Vector2(16, 18), 10, -PI/3, PI+PI/3, 30, ink, 3, true)
			draw_line(Vector2(16, 2), Vector2(16, 16), ink, 3, true)
		"plane": draw_colored_polygon(PackedVector2Array([Vector2(16, 2), Vector2(20, 13), Vector2(29, 20), Vector2(19, 18), Vector2(19, 25), Vector2(23, 29), Vector2(16, 27), Vector2(9, 29), Vector2(13, 25), Vector2(13, 18), Vector2(3, 20), Vector2(12, 13)]), ink)
		_: draw_circle(Vector2(16, 16), 10, ink)
