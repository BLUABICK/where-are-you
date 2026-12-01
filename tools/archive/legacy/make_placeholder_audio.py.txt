"""Original deterministic synthesis for technical audio checks, not final soundtrack."""
import math,random,struct,wave,json
from audit_branch_design import ROOT
OUT=ROOT/'godot/assets/audio/prototype'
RATE=22050
def write(name, samples,loop=True):
    OUT.mkdir(parents=True,exist_ok=True)
    with wave.open(str(OUT/f'{name}.wav'),'wb') as f:
        f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h',round(max(-1,min(1,s))*32767)) for s in samples))
    return dict(path=f'res://assets/audio/prototype/{name}.wav',source='Original procedural synthesis: tools/make_placeholder_audio.py',purpose='Temporary technical bed',loop=loop)
def pad(notes):
    duration=16
    return [sum(math.sin(2*math.pi*(round(f*duration)/duration)*i/RATE)*(0.018 if n else 0.026) for n,f in enumerate(notes))*(0.85+0.15*math.cos(2*math.pi*i/(RATE*duration))) for i in range(RATE*duration)]
def air(seed,shore=False):
    rng=random.Random(seed);last=0;data=[];duration=16
    for i in range(RATE*duration):
        last=0.96*last+0.04*rng.uniform(-1,1)
        wave_amp=0.3+0.7*(0.5+0.5*math.sin(2*math.pi*i/(RATE*8))) if shore else 0.7
        edge=min(1,i/600,(RATE*duration-1-i)/600)
        data.append(last*0.30*wave_amp*edge)
    return data
def run():
    records=[write('menu',pad([130.8128,195.9977,246.9417,293.6648])),write('quiet',pad([146.8324,220,261.6256,329.6276])),write('city',air(43)),write('shore',air(71,True)),write('tap',[0.07*math.sin(2*math.pi*690*i/RATE)*math.sin(math.pi*i/(RATE*0.06))**2 for i in range(round(RATE*0.06))],False)]
    (OUT/'manifest.json').write_text(json.dumps(records,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    print('AUDIO_ASSETS_PASS: 5 original synthesized test WAVs; no external soundtrack')
if __name__=='__main__':run()
