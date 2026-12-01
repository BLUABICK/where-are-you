"""Acquire explicitly licensed audio from the composer's official site."""
from pathlib import Path
from urllib.request import urlopen,Request
from urllib.parse import urljoin,quote
import re,json,sys,hashlib
from concurrent.futures import ThreadPoolExecutor
ROOT=Path(__file__).resolve().parents[2]
SOURCE=ROOT/'godot/source_assets/audio/incompetech'
SOURCE.mkdir(parents=True,exist_ok=True)
def get(url):
    return urlopen(Request(url,headers={'User-Agent':'Mozilla/5.0'}),timeout=45).read()
if __name__=='__main__':
    base='https://incompetech.com/music/royalty-free/'
    if '--nature-download' in sys.argv:
        dest=ROOT/'godot/assets/audio/ambience'
        dest.mkdir(parents=True,exist_ok=True)
        for name,url in [('water.mp3','https://opengameart.org/sites/default/files/VistulaShort_0.mp3'),('forest_birds.7z','https://opengameart.org/sites/default/files/forest_birds.7z')]:
            target=dest/name if name.endswith('.mp3') else SOURCE/name
            if not target.exists(): target.write_bytes(get(url))
            print(name,target.stat().st_size,flush=True)
        raise SystemExit()
    if '--nature' in sys.argv:
        for slug in ['sea-and-river-wave-sounds','forest-bird-sounds']:
            url='https://opengameart.org/content/'+slug
            try:
                html=get(url).decode('utf-8')
                (SOURCE/(slug+'.html')).write_text(html,encoding='utf-8')
                links=re.findall(r'href=["\']([^"\']+\.(?:mp3|ogg|wav))["\']',html)
                print(slug,'CC0' in html,links[:8])
            except Exception as error: print(slug,type(error).__name__,str(error))
        raise SystemExit()
    if '--download' in sys.argv:
        catalog=json.loads((SOURCE/'pieces.json').read_text(encoding='utf-8'))
        by_name={x['title']:x for x in catalog}
        selection={
          'menu':'Midsummer Sky','selection':'Meditation Impromptu 02',
          'summer':'Easy Lemon','company':'Montauk Point','intimate':'Meditation Impromptu 01',
          'sea':'Dream Culture','road':'Dreamer','night':'Evening Fall (Harp)',
          'uncanny':'Comfortable Mystery','exploration':'Floating Cities','tension':'Measured Paces','aftermath':'Clean Soul'}
        dest=ROOT/'godot/assets/audio/music'
        dest.mkdir(parents=True,exist_ok=True)
        def download(pair):
            key,title=pair
            info=by_name[title]
            url=base+'mp3-royaltyfree/'+quote(info['filename'])
            path=dest/(key+'.mp3')
            if not path.exists(): path.write_bytes(get(url))
            data=path.read_bytes()
            assert len(data)>100000 and not data.startswith(b'<!'),title
            entry=dict(id=key,title=title,artist='Kevin MacLeod',source=base+'index.html?isrc='+info['isrc'],download=url,license='CC BY 4.0',license_url='https://creativecommons.org/licenses/by/4.0/',path='res://assets/audio/music/'+key+'.mp3',gain_db=-10.0,sha256=hashlib.sha256(data).hexdigest(),modifications='Original MP3 retained; gain and fades applied at playback',description=info['description'],length=info['length'],isrc=info['isrc'])
            (SOURCE/(key+'.json')).write_text(json.dumps(info,indent=2),encoding='utf-8')
            print(key,title,len(data),flush=True)
            return entry
        with ThreadPoolExecutor(max_workers=3) as pool: tracks=list(pool.map(download,selection.items()))
        manifest=ROOT/'godot/resources/audio/soundtrack.json'
        manifest.write_text(json.dumps(dict(version=1,checked='2026-11-28',tracks=tracks),ensure_ascii=False,indent=2),encoding='utf-8')
        (SOURCE/'credits_template.html').write_bytes(get(base+'index.html?isrc=USUAN1100158'))
        print('SOUNDTRACK_DOWNLOAD_PASS: 12 official licensed recordings')
        raise SystemExit()
    if '--catalog' in sys.argv:
        raw=get(base+'pieces.json')
        (SOURCE/'pieces.json').write_bytes(raw)
        data=json.loads(raw)
        print(type(data).__name__,str(data)[:1200])
        raise SystemExit()
    html=get(base+'index.html?isrc=USUAN1400013').decode('utf-8')
    (SOURCE/'index.html').write_text(html,encoding='utf-8')
    for path in re.findall(r'<script[^>]+src=["\']([^"\']+)',html):
        if 'music' in path or path.endswith('.js') and not path.startswith('http'):
            data=get(urljoin(base,path))
            (SOURCE/Path(path).name).write_bytes(data)
            print(path,len(data))
