from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
p=root/'godot/scripts/ui/app.gd';s=p.read_text(encoding='utf-8')
a=s.index('\tvar hud := HBoxContainer.new()');b=s.index('\tvar panel := PanelContainer.new()',a)
s=s[:a]+'\tpreload("res://scripts/ui/game_hud.gd").mount(self)\n'+s[b:]
s=s.replace('get_node("/root/Audio").scene(id)','get_node("/root/Audio").scene(id) if id!="play" else null')
s=s.replace('var speaking: String = walk.speaker(beat,model.state.hero)','get_node("/root/Audio").location(beat.get("background","embankment_evening"))\n\tvar speaking: String = walk.speaker(beat,model.state.hero)')
s=s.replace('func advance_demo() -> void:\n','func advance_demo() -> void:\n\tif walk.current(model.state).get("camera",false) and not model.state.get("phone",{}).get("flags",{}).get("shot_"+walk.scene_id(model.state),false):\n\t\topen_story_camera()\n\t\treturn\n')
s+='''
func open_story_camera() -> void:
	_ensure_phone()
	var camera = preload("res://scenes/phone/camera.tscn").instantiate()
	var layer := CanvasLayer.new()
	layer.layer=105
	add_child(layer)
	var backdrop := ColorRect.new()
	backdrop.color=Color(0.02,0.03,0.05,.97)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(backdrop)
	camera.position=Vector2(700,110)
	camera.size=Vector2(520,850)
	camera.theme=preload("res://scripts/phone/ui/ui.gd").theme()
	camera.configure(phone_view.model)
	layer.add_child(camera)
	set_meta("story_camera",camera)
	camera.navigate.connect(func(_app,_target):
		if camera.captured:
			phone_view.model.state.flags["shot_"+walk.scene_id(model.state)]=true
			phone_view.model.changed.emit()
		layer.queue_free()
		remove_meta("story_camera"))
'''
p.write_text(s,encoding='utf-8')
p=root/'godot/scripts/novel/home_episode.gd';s=p.read_text(encoding='utf-8')
a=s.index(' var row := HBoxContainer.new()');b=s.index(' phone.changed.emit()',a)
s=s[:a]+' preload("res://scripts/ui/game_hud.gd").mount(app)\n'+s[b:]
s=s.replace(' app._ensure_phone()',' app.get_node("/root/Audio").music("night" if app.model.state.demo.get("finished",false) else "intimate")\n app.get_node("/root/Audio").ambience("")\n app._ensure_phone()',1)
s=s.replace(' var title := UI.label(', ' layer.name="TimeSkip"\n var title := UI.label(')
s=s.replace(' title.set_anchors_and_offsets_preset',' title.add_theme_font_override("font",UI.theme().default_font)\n title.visible_characters=0\n title.set_anchors_and_offsets_preset',1)
s=s.replace('  await app.get_tree().create_timer(1.4).timeout','  var type_in := app.create_tween()\n  type_in.tween_property(title,"visible_characters",title.text.length(),1.35)\n  await type_in.finished\n  await app.get_tree().create_timer(.6).timeout')
p.write_text(s,encoding='utf-8')
p=root/'godot/scripts/ui/pixel_style.gd';s=p.read_text(encoding='utf-8').replace('PixelifySans.ttf','Unifont.otf');p.write_text(s,encoding='utf-8')
p=root/'godot/resources/story/demo_walk.json';d=json.loads(p.read_text(encoding='utf-8'))
for id in ['photo_pose','settle']:d['nodes'][id]['camera']=True
p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
p=root/'godot/resources/audio/scene_presets.json';d=json.loads(p.read_text(encoding='utf-8'));d['locations']['convenience_store']='company';d['locations']['embankment_evening']='sea';p.write_text(json.dumps(d,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print('SCENE_UI_INTEGRATED')
