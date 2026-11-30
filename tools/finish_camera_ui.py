from pathlib import Path
root=Path(__file__).resolve().parents[1]
p=root/'godot/scripts/ui/app.gd';s=p.read_text(encoding='utf-8')
guard='\tif walk.current(model.state).get("camera",false) and not model.state.get("phone",{}).get("flags",{}).get("shot_"+walk.scene_id(model.state),false):\n\t\topen_story_camera()\n\t\treturn\n'
s=s.replace(guard,'')
s=s.replace('\tif beat.has("choices"): return\n','\tif beat.has("choices"): return\n'+guard)
s=s.replace('var next_button := UI.button("Дальше",advance_demo)','var next_button := UI.button("Сделать снимок" if beat.get("camera",false) and not model.state.get("phone",{}).get("flags",{}).get("shot_"+walk.scene_id(model.state),false) else "Дальше",advance_demo)')
s=s.replace('camera.configure(phone_view.model)','camera.configure(phone_view.model,"story")')
s=s.replace('\tif tab == "company":','\tif background.texture!=null: phone_view.model.state.flags["camera_scene"]=background.texture.resource_path\n\tif tab == "company":')
p.write_text(s,encoding='utf-8')
p=root/'godot/scripts/phone/ui/camera.gd';s=p.read_text(encoding='utf-8')
s=s.replace('var captured := false','var captured := false\nvar story := false')
s=s.replace('func configure(value, _target: String = "") -> void: model=value','func configure(value, target: String = "") -> void:\n model=value\n story=target=="story"')
s=s.replace('view.texture=load("res://assets/ui/photos/walk_together.png")','view.texture=load("res://assets/ui/photos/walk_together.png" if story else model.state.flags.get("camera_scene",model.profile().wallpaper))')
s=s.replace(' model.changed.emit()',' if story:\n  model.state.flags["walk_camera_x"]=framing.x\n  model.state.flags["walk_camera_y"]=framing.y\n  model.state.flags["walk_camera_zoom"]=zoom\n model.changed.emit()')
p.write_text(s,encoding='utf-8')
p=root/'godot/scripts/phone/ui/chat.gd';s=p.read_text(encoding='utf-8').replace('get("camera_x",','get("walk_camera_x",').replace('get("camera_y",','get("walk_camera_y",').replace('get("camera_zoom",','get("walk_camera_zoom",');p.write_text(s,encoding='utf-8')
p=root/'tools/build_windows.py';s=p.read_text(encoding='utf-8');s=s.replace('    files={p.name:', '    shutil.copy2(ROOT/\'godot/assets/ui/fonts/UNIFONT_LICENSE.txt\',BUILD/\'UNIFONT_LICENSE.txt\')\n    files={p.name:');p.write_text(s,encoding='utf-8')
print('CAMERA_UI_FINISHED')
