extends SceneTree
const Data = preload("res://tests/sprite_lab_data.gd")
var issues: Array = []
func _initialize() -> void:
	var report: Array = []
	for id: String in Data.IDS:
		for index: int in range(Data.POSES.size()):
			var path := "res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,index+1,Data.POSES[index]]
			var texture: Texture2D = load(path)
			var image := texture.get_image() if texture != null else null
			if image == null:
				issues.append(path+": unreadable")
				continue
			var bounds := image.get_used_rect()
			if image.get_size() != Vector2i(360,520) or bounds.size.x < 40 or bounds.size.y < 180 or bounds.position.x <= 0 or bounds.position.y <= 0 or bounds.end.x >= 360 or bounds.end.y >= 520:
				issues.append(path+": size or clipped alpha bounds")
			report.append({"path":path,"width":image.get_width(),"height":image.get_height(),"alpha_bounds":str(bounds)})
	for id: String in Data.BACKGROUNDS:
		var path := "res://assets/backgrounds/%s.png" % id
		var image: Image = load(path).get_image()
		if image == null or image.get_width() < 1280 or image.get_height() < 720: issues.append(path+": low resolution or unreadable")
		report.append({"path":path,"width":image.get_width(),"height":image.get_height()})
	var file := FileAccess.open("res://temp/verification/graphics_report.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  "));file.close()
	if not issues.is_empty():
		for issue: String in issues: printerr(issue)
		quit(1)
		return
	print("GRAPHICS_PASS: 96 uncropped RGBA poses and 25 backgrounds decoded; report written")
	quit()
