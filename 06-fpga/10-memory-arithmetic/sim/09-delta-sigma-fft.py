#!/usr/bin/env python3
"""ds_rc_fft.py  ΔΣ のビット列 (1 行 1 ビット、3 MHz) を 0 V・3.3 V にし、R = 10 kΩ・C (既定 10 nF) の 1 次の RC に通して FFT する。
    python3 ds_rc_fft.py ds_bits.txt [C]
後半の 300 000 点 (0.1 秒) に Hann の窓をかけ、基本波・高調波・ほかの最大の線・正弦を引いた残りを出す。"""
import numpy as np, math, sys
fs=3e6; R=10e3; C=float(sys.argv[2]) if len(sys.argv)>2 else 10e-9
b=np.loadtxt(sys.argv[1]); v=b*3.3
a=math.exp(-1/(fs*R*C)); y=np.empty_like(v); s=0.0
for i,x in enumerate(v): s=a*s+(1-a)*x; y[i]=s
y=y[300000:]; N=len(y)
fo=5592*fs/2**24
w=np.hanning(N); Y=np.abs(np.fft.rfft((y-y.mean())*w))/(w.sum()/2); fr=np.fft.rfftfreq(N,1/fs)
def pk(f):
    k=np.argmin(abs(fr-f)); return Y[k-3:k+4].max()
amp=pk(fo); dbm=lambda A:10*np.log10((A/math.sqrt(2))**2/50/1e-3)
print('fo %.2f Hz amp %.4f Vp = %.2f dBm, mean %.4f V'%(fo,amp,dbm(amp),y.mean()))
for h in [2,3,4,5]: print(' h%d %.4f mV %.1f dBc %.1f dBm'%(h,pk(h*fo)*1e3,20*np.log10(pk(h*fo)/amp),dbm(pk(h*fo))))
mask=np.ones_like(Y,bool)
for h in range(1,200): k=np.argmin(abs(fr-h*fo)); mask[max(k-10,0):k+11]=False
mask[:20]=False
for lo,hi in [(0,20e3),(20e3,100e3),(100e3,1.5e6)]:
    m=mask&(fr>=lo)&(fr<hi); j=np.argmax(Y*m); print(' other max %g-%g: %.0f Hz %.1f dBc %.1f dBm'%(lo,hi,fr[j],20*np.log10(Y[j]/amp),dbm(Y[j])))
# residual (output minus fitted sine) rms
t=np.arange(N)/fs
A=np.vstack([np.sin(2*np.pi*fo*t),np.cos(2*np.pi*fo*t),np.ones(N)]).T
c=np.linalg.lstsq(A,y,rcond=None)[0]; r=y-A@c
print(' fit amp %.4f V, resid rms %.2f mV, resid pp %.1f mV, SNR %.1f dB'%(math.hypot(c[0],c[1]),r.std()*1e3,(r.max()-r.min())*1e3,20*np.log10(math.hypot(c[0],c[1])/math.sqrt(2)/r.std())))
