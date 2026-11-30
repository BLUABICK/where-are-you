from pathlib import Path
import json,hashlib
root=Path(__file__).resolve().parents[1]
p=root/'godot/resources/audio/soundtrack.json';data=json.loads(p.read_text(encoding='utf-8'))
data['tracks']=[x for x in data['tracks'] if x['id']!='ocean']
data['tracks'].append(dict(id='ocean',title='Calm ocean waves',artist='SamsterBirdies',layer='Ambience',path='res://assets/audio/ambience/ocean.mp3',gain_db=-12.0,license='CC0 1.0',license_url='https://creativecommons.org/publicdomain/zero/1.0/',source='https://freesound.org/people/SamsterBirdies/sounds/578524/',download='https://cdn.freesound.org/previews/578/578524_5487341-hq.mp3',modifications='Unmodified public HQ MP3 preview, quiet gain and loop crossfade at playback',sha256=hashlib.sha256((root/'godot/assets/audio/ambience/ocean.mp3').read_bytes()).hexdigest()))
p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
p=root/'godot/resources/audio/CREDITS.txt';s=p.read_text(encoding='utf-8')
if 'SamsterBirdies' not in s:p.write_text(s+'\nCalm ocean waves — SamsterBirdies. CC0 1.0.\nhttps://freesound.org/people/SamsterBirdies/sounds/578524/\nPublic HQ MP3 preview, unchanged; quiet gain and crossfade applied at playback.\n',encoding='utf-8')
print('OCEAN_REGISTERED')
