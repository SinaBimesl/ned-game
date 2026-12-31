"""Create an original quiet generative game loop, without external recordings."""
import math, random, struct, wave, subprocess
from pathlib import Path
random.seed(3781)
rate=22050;duration=16;samples=[0.0]*int(rate*duration)
def add(midi,start,length,volume):
    freq=440*2**((midi-69)/12)
    for i in range(int(length*rate)):
        t=i/rate;pos=int(start*rate)+i
        if pos>=len(samples):break
        env=(1-math.exp(-t*45))*math.exp(-t*3.1)*(min(1,(length-t)*15))
        samples[pos]+=volume*env*(math.sin(2*math.pi*freq*t)+.18*math.sin(4*math.pi*freq*t))
for beat in range(32):
    pitch=random.choice([60,62,65,67,69,74,77])
    if beat%4!=3:add(pitch,beat*.5,1.1,.10)
for i in range(8):
    for note in [48,55,62,69]:add(note+([0,2,5,2][i%4]),i*2,2,.027)
for i,x in enumerate(samples):
    fade=min(1,i/(rate*.2),(len(samples)-i)/(rate*.35))
    samples[i]=max(-.9,min(.9,x))*fade
out=Path('/workspace/ned-theme.wav')
with wave.open(str(out),'wb') as f:
    f.setparams((1,2,rate,0,'NONE','not compressed'));f.writeframes(b''.join(struct.pack('<h',int(x*32767)) for x in samples))
subprocess.run(['ffmpeg','-y','-loglevel','error','-i',str(out),'-codec:a','libmp3lame','-b:a','64k','assets/audio/theme.mp3'],check=True)
