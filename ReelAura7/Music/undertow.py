"""Original stereo arrangement of the encounter cues. Run from the project root."""
import numpy as np, wave
from scipy import signal
F=44100
duration=590/18
rng=np.random.default_rng(650)
audio=np.zeros((round(F*duration),2))
chords=[[38,45,53,60,64,69],[34,41,50,57,62,65],[41,48,53,60,64,69],[36,43,52,55,62,67]]
def mix(t,a,pan=0):
    i=round(t*F)
    if i>=len(audio):return
    n=min(len(a),len(audio)-i)
    audio[i:i+n]+=a[:n,None]*np.sqrt([.5-pan*.5,.5+pan*.5])
def seq(sec): return np.arange(round(sec*F))/F
def tone(t,n,gain,length=1.4,pan=0,mode=0):
    a=seq(length); x=a*2*np.pi*440*2**((n-69)/12.)
    if mode==0:
        v=(np.sin(x+.24*np.sin(2*x)*np.exp(-6*a))+.31*np.sin(2.01*x)+.14*np.sin(3.01*x)+.08*np.sin(5.96*x))
        e=(1-np.exp(-240*a))*np.exp(-4.3*a/length)
    elif mode==1:
        v=.58*np.sin(x)+.28*np.sin(x*1.006)+.1*np.sin(x*2.003)+.08*np.sin(x*3)
        e=np.sin(np.pi*a/length)**1.2
    else:
        v=np.tanh(1.42*np.sin(x)+.47*np.sin(2*x)+.13*np.sin(3*x))
        e=(1-np.exp(-89*a))*np.exp(-2.13*a/length)
    mix(t,gain*e*v*np.minimum(1,(length-a)*75),pan)
def noise(t,length,gain,hz,pan=0,rise=False):
    a=seq(length); x=signal.sosfilt(signal.butter(2,hz,btype='bandpass',fs=F,output='sos'),rng.normal(size=len(a)))
    env=(1-np.exp(-120*a))*np.exp(-6*a/length)
    if rise:env=env[::-1]
    mix(t,x/np.std(x)*gain*env,pan)
def kick(t,g=.44):
    a=seq(.56);x=np.sin(2*np.pi*(47*a+2.4*(1-np.exp(-52*a))))
    mix(t,g*x*np.exp(-9*a))
def crash(t):
    a=seq(2.25); mix(t,.51*np.sin(2*np.pi*(33*a+13*(1-np.exp(-6*a))))*np.exp(-2.4*a))
    for p in [-.56,.56]: noise(t,1.9,.15,[75,870],p); noise(t,2.25,.06,[2400,11100],p)
def section(t0,end,step,base):
    for i,t in enumerate(np.arange(t0,end,step)):
        ch=chords[(i//8+base)%4]
        k=i%8
        if k==0:
            for j in range(1,6):tone(t,ch[j],.124,step*13,np.sin(j*4)*.82,1)
        if k%4==0:tone(t,ch[0],.29,step*5,0,2)
        if 9.02<t<9.76:continue
        note=ch[[2,3,4,3,5,4,2,3][k]]
        tone(t,note,.142 if k%2==0 else .09,1.5,.38*np.cos(i))
        if k in (0,3,6):
            if t>4:kick(t,.36 if t>15 else .19)
            tone(t,note+12,.061,.8,.62*np.sin(i))
        if t>8 and k in (2,6):
            noise(t,.26,.081,[470,8100])
            tone(t,52,.14,.18,0,2)
        if t>15:noise(t,.158 if k%2 else .071,.035,[7700,15000],.5*np.sin(i*1.8))
section(0,14.97,.24,0)
section(14.97,30.19,.19,0)
for i in range(5):
    t=1.94+.86*(i+.44)
    tone(t,74-i*5,.21,1.37,.34*np.sin(i)); noise(t-.3,.3,.043,[500,2500],.35,True)
for t in [1.94,6.24,9.77,12.54,14.96,30.32]:
    crash(t);noise(t-.74,.74,.16,[640,5000],0,True)
for t in [9.77,13.61,30.32]:
    for j,n in enumerate([38,45,50,53,57,62,64,69,74,77,81]):
        tone(t+.047*j,n,.216,2.01,.54*np.cos(j*5));tone(t,n,.091,2.53,.63*np.sin(j),1)
for i in range(6):
    h=17.5+i*2.48
    noise(h-.56,.42,.11,[390,3480],-.7,True)
    kick(h,.58); noise(h,.5,.121,[92,940],.43); noise(h+.46,.35,.075,[400,3500],-.33)
    tone(h+.48,62+i%2*7,.26,.87)
for i,d in enumerate([.24,.48,.72,.96]):
    l=round(F*d);audio[l:]+=.142/(i+1)*audio[:-l,::-1]
audio*=np.minimum(1,np.arange(len(audio))[::-1]/(F*.54))[:,None]
data=(np.tanh(audio*1.68)*30000).astype('<i2')
with wave.open('Music/Undertow.wav','wb') as w:
    w.setparams((2,2,F,len(data),'NONE','NONE'))
    w.writeframes(data.tobytes())
