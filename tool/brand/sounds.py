import numpy as np, wave, sys
SR=44100
def tone(freq, dur, start, total, amp=0.5, decay=4.0):
    t=np.arange(int(total*SR))/SR
    out=np.zeros_like(t)
    m=(t>=start)&(t<start+dur)
    tt=t[m]-start
    env=np.exp(-decay*tt)*np.minimum(1, tt/0.006)  # 6 ms attack, no click
    # bell-like: fundamental + soft harmonics
    sig=(np.sin(2*np.pi*freq*tt)+0.35*np.sin(2*np.pi*2*freq*tt)+0.12*np.sin(2*np.pi*3.01*freq*tt))
    out[m]=amp*env*sig
    return out
def save(name, sig):
    sig=sig/np.max(np.abs(sig))*0.85
    fade=int(0.03*SR); sig[-fade:]*=np.linspace(1,0,fade)
    data=(sig*32767).astype('<i2')
    with wave.open(name,'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(data.tobytes())
# Stop alert: friendly rising three-note chime (C6, E6, G6), ~1.3 s
total=1.4
s=tone(1046.5,1.2,0.00,total,0.5,4.5)+tone(1318.5,1.1,0.16,total,0.5,4.5)+tone(1568.0,1.1,0.32,total,0.6,3.8)
save(sys.argv[1]+'/stop_chime.wav', s)
# Warning: two firm descending tones (A5, E5), ~0.9 s
total=0.95
w=tone(880.0,0.4,0.0,total,0.6,6)+tone(659.3,0.55,0.32,total,0.6,5)
save(sys.argv[1]+'/journey_warning.wav', w)
