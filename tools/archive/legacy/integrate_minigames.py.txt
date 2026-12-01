from pathlib import Path
import json
root=Path(__file__).resolve().parents[1]
p=root/'godot/scripts/save/save_store.gd'
s=p.read_text(encoding='utf-8').replace('"resolution":"1280x720"},','"resolution":"1280x720","typing_sound":true,"reduced_motion":false},')
p.write_text(s,encoding='utf-8')
p=root/'godot/resources/phone/profiles.json'
data=json.loads(p.read_text(encoding='utf-8'))
for profile in data['profiles']:
    if profile['id'] in ['artem','alyona']: profile['minigame']['implemented']=True
p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
p=root/'godot/scripts/ui/app.gd'
s=p.read_text(encoding='utf-8')
if 'var breath_clock' not in s:s=s.replace('var portraits: Dictionary = {}','var portraits: Dictionary = {}\nvar breath_clock := 0.0')
s=s.replace('sprite.size=Vector2(620,930)','sprite.size=Vector2(620,930)\n\t\tsprite.pivot_offset=Vector2(310,930)') if 'sprite.pivot_offset=Vector2(310,930)' not in s else s
s=s.replace('func apply_settings() -> void:\n','func apply_settings() -> void:\n\tget_tree().root.set_meta("reduced_motion",profile.settings.get("reduced_motion",false))\n') if 'set_meta("reduced_motion"' not in s else s
old='\tif is_instance_valid(words):\n\t\treveal+=delta*float(profile.settings.text_speed)\n\t\twords.visible_characters=int(reveal)'
new='''	breath_clock+=delta
	for id: String in portraits:
		var sprite = portraits[id]
		if not is_instance_valid(sprite): continue
		var wave: float = sin(breath_clock*1.65+(0.9 if id=="alyona" else 0.0))
		sprite.scale=Vector2.ONE if profile.settings.get("reduced_motion",false) else Vector2(1.0+wave*.001,1.0+wave*.0025)
	if is_instance_valid(words):
		var before: int = words.visible_characters
		reveal+=delta*float(profile.settings.text_speed)
		words.visible_characters=int(reveal)
		var after: int = words.visible_characters
		if before>=0 and after>before and after<=words.get_total_character_count() and after-before<5:
			if not words.text.substr(maxi(0,after-1),1).strip_edges().is_empty(): get_node("/root/Audio").type_tick()'''
s=s.replace(old,new)
p.write_text(s,encoding='utf-8')
print('MINIGAMES_INTEGRATED: two games, breath, feedback and settings')
