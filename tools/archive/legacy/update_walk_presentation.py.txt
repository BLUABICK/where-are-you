"""Keep the app's tab indentation intact while wiring cached visual resources."""
from pathlib import Path
p=Path(__file__).resolve().parents[1]/'godot/scripts/ui/app.gd'
s=p.read_text(encoding='utf-8')
if 'var visual_cache:' not in s:
    s=s.replace('var portraits: Dictionary = {}','var portraits: Dictionary = {}\nvar visual_cache: Dictionary = {}')
s=s.replace('background.texture=load(backdrops.get(id,"res://assets/backgrounds/embankment_evening.png"))','background.texture=cached_texture(backdrops.get(id,"res://assets/backgrounds/embankment_evening.png"))')
s=s.replace('background.texture=load("res://assets/backgrounds/%s.png" % beat.get("background","embankment_evening"))','background.texture=cached_texture("res://assets/backgrounds/%s.png" % beat.get("background","embankment_evening"))')
s=s.replace('sprite.texture=load("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,pose,pose_names[pose-1]])','sprite.texture=cached_texture("res://assets/sprites/characters/%s/poses/%s_%02d_%s.png" % [id,id,pose,pose_names[pose-1]])')
if 'func cached_texture(' not in s:
    s=s.replace('func show_menu() -> void:','func cached_texture(path: String) -> Texture2D:\n\tif not visual_cache.has(path): visual_cache[path]=load(path)\n\treturn visual_cache[path]\n\nfunc show_menu() -> void:')
s=s.replace('var next_button := UI.button("Дальше",advance_demo)\n','var next_button := UI.button("Дальше",advance_demo)\n\t\t\tnext_button.custom_minimum_size.x=300\n\t\t\tnext_button.size_flags_horizontal=Control.SIZE_SHRINK_END\n') if 'next_button.custom_minimum_size.x=300' not in s else s
if 'for beat_id: String in model.state.demo.get(' not in s:
    s=s.replace('\tfor entry: Dictionary in model.state.history:', '\tfor beat_id: String in model.state.demo.get("decisions",{}):\n\t\tvar seen := {"hero":model.state.hero,"node":"demo_walk:"+beat_id,"option":model.state.demo.decisions[beat_id]}\n\t\tif not seen in candidate.branches: candidate.branches.append(seen)\n\tfor entry: Dictionary in model.state.history:')
p.write_text(s,encoding='utf-8')
build=p.parents[3]/'tools/build_windows.py'
text=build.read_text(encoding='utf-8').replace('source_assets/art/menu/title_generation.json','source_assets/art/menu/title_v2_generation.json')
text=text.replace('Сейчас доступны Артём и Алёна и короткая прогулка; полные акты ещё в работе.','Сейчас доступны Артём и Алёна: тестовый разговор с тремя ветками и двумя завершениями; полные акты ещё в работе.')
build.write_text(text,encoding='utf-8')
print('WALK_VISUAL_CACHE_READY')
