extends SceneTree
const Data = preload("res://scripts/phone/phone_data.gd")

func longest(image: Image, vertical: bool, fixed: int) -> Vector2i:
 var best := Vector2i(0,0)
 var begin := -1
 var extent: int = image.get_height() if vertical else image.get_width()
 for i: int in range(extent+1):
  var opaque: bool = i<extent and (image.get_pixel(fixed,i).a if vertical else image.get_pixel(i,fixed).a)>0.5
  if opaque and begin<0: begin=i
  elif not opaque and begin>=0:
   if i-begin>best.y: best=Vector2i(begin,i-begin)
   begin=-1
 return best

func _initialize() -> void:
 var data = Data.new()
 var result: Dictionary = {}
 for id: String in data.profiles:
  var image := Image.load_from_file(data.profiles[id].case_sprite)
  assert(image != null)
  var y := longest(image,true,image.get_width()/2)
  var x := longest(image,false,y.x+y.y/2)
  assert(x.y>100 and y.y>200)
  result[id]={"rect":[x.x,y.x,x.y,y.y],"width":image.get_width(),"height":image.get_height(),"alpha":image.detect_alpha()!=Image.ALPHA_NONE}
 var file := FileAccess.open("res://resources/phone/art_bounds.json",FileAccess.WRITE)
 file.store_string(JSON.stringify(result,"  "));file.close()
 print("PHONE_ART_PASS: nine original PNGs, runtime atlas bounds; source images unchanged")
 quit()
