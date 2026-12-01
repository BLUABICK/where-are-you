from pathlib import Path
from urllib.request import urlopen
root=Path(__file__).resolve().parents[2]/'godot/assets/ui/fonts'
root.joinpath('Unifont.otf').write_bytes(urlopen('https://unifoundry.com/pub/unifont/unifont-17.0.03/font-builds/unifont-17.0.03.otf',timeout=60).read())
root.joinpath('UNIFONT_LICENSE.txt').write_bytes(urlopen('https://unifoundry.com/LICENSE.txt',timeout=30).read())
print('UNIFONT_DOWNLOADED')
