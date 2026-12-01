from pathlib import Path
from urllib.request import urlopen
from urllib.parse import quote
ROOT=Path(__file__).resolve().parents[1]
dest=ROOT/'godot/assets/ui/fonts'
dest.mkdir(parents=True,exist_ok=True)
for name,target in [('Tiny5[BLED,JITT,ROND,wdth,wght].ttf','Tiny5.ttf'),('OFL.txt','OFL.txt')]:
    data=urlopen('https://raw.githubusercontent.com/google/fonts/main/ofl/tiny5/'+quote(name),timeout=30).read()
    (dest/target).write_bytes(data)
print('FONT_PASS: Tiny5 and OFL copied from official google/fonts repository')
