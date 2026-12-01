"""Original quiet UI tones; no recordings or third-party samples."""
import math,struct,wave
from pathlib import Path
root=Path(__file__).resolve().parents[2]/'godot/assets/audio/feedback'
root.mkdir(parents=True,exist_ok=True)
for name,duration,tones in [('type',.028,[510,890]),('hover',.04,[690]),('success',.22,[523.25,659.25,783.99])]:
    samples=[]
    for i in range(int(22050*duration)):
        t=i/22050
        envelope=min(1,t/.004)*(1-t/duration)**3
        value=sum(math.sin(2*math.pi*f*t) for f in tones)/len(tones)*envelope*.16
        samples.append(struct.pack('<h',round(value*32767)))
    with wave.open(str(root/(name+'.wav')),'wb') as f:
        f.setparams((1,2,22050,len(samples),'NONE','not compressed'));f.writeframes(b''.join(samples))
print('FEEDBACK_AUDIO_CREATED: three original soft tones')
