from pathlib import Path
from urllib.request import urlopen
from urllib.parse import quote
r=Path(__file__).resolve().parents[1]/'godot/assets/ui/fonts'
for source,target in [('PixelifySans[wght].ttf','PixelifySans.ttf'),('OFL.txt','PIXELIFY_OFL.txt')]:
 (r/target).write_bytes(urlopen('https://raw.githubusercontent.com/google/fonts/main/ofl/pixelifysans/'+quote(source),timeout=30).read())
print('PIXELIFY_FONT_PASS')
