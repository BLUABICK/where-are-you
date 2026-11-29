extends Control
var back: Texture2D
var artem: Texture2D
var alyona: Texture2D
func _ready() -> void:
 custom_minimum_size=Vector2(260,170)
 mouse_filter=Control.MOUSE_FILTER_IGNORE
 back=load("res://assets/backgrounds/embankment_evening.png")
 artem=load("res://assets/sprites/characters/artem/poses/artem_06_relaxed.png")
 alyona=load("res://assets/sprites/characters/alyona/poses/alyona_06_relaxed.png")
func _draw() -> void:
 if back==null: return
 draw_texture_rect(back,Rect2(Vector2.ZERO,size),false)
 var h: float = size.y*.94
 draw_texture_rect(artem,Rect2(size.x*.1,size.y*.05,h*artem.get_width()/artem.get_height(),h),false)
 draw_texture_rect(alyona,Rect2(size.x*.52,size.y*.05,h*alyona.get_width()/alyona.get_height(),h),false)
 draw_rect(Rect2(Vector2.ZERO,size),Color("ebddbd"),false,4)
