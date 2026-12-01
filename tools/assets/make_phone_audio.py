import math,struct,wave
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
DEST=ROOT/'godot/assets/audio/phone'
RATE=22050
def write(name,duration,signal):
    with wave.open(str(DEST/f'{name}.wav'),'wb') as f:
        f.setnchannels(1);f.setsampwidth(2);f.setframerate(RATE)
        f.writeframes(b''.join(struct.pack('<h',round(signal(i/RATE)*32767)) for i in range(round(duration*RATE))))
def ring(t):
    phase=t%1.2
    envelope=math.sin(math.pi*phase/0.45)**2 if phase<0.45 else 0
    return envelope*(0.035*math.sin(math.tau*440*t)+0.025*math.sin(math.tau*660*t))
def notice(t):
    return 0.08*math.sin(math.pi*t/0.18)**2*math.sin(math.tau*(620*t+320*t*t))
DEST.mkdir(parents=True,exist_ok=True)
write('ring',2.4,ring)
write('notice',0.18,notice)
print('PHONE_AUDIO_PASS: two original synthesized PCM WAVs')
