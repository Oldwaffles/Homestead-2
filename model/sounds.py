"""A small petrol generator, made from scratch: a loop that joins up with itself. python sounds.py <out folder>"""
import os, sys, wave
import numpy as np
R, SEC = 22050, 4.0
t = np.arange(int(R * SEC)) / R
rng = np.random.default_rng(3)
n = len(t)
f = 25.0                                                  # firing strokes a second: whole cycles fit the loop
s = sum(a * np.sin(2 * np.pi * f * k * t + p) for k, a, p in ((1, .5, 0), (2, .9, .4), (3, .55, 1.1), (4, .5, 2), (6, .3, .7), (8, .22, 2.6), (12, .12, 1)))
spec = np.fft.rfft(rng.standard_normal(n))
hz = np.fft.rfftfreq(n, 1 / R)
hiss = np.fft.irfft(spec * np.exp(-((hz - 700) / 600) ** 2), n)
s = s * (0.8 + 0.2 * np.sin(2 * np.pi * 0.5 * t)) + hiss / hiss.std() * 0.35 * (0.5 + 0.5 * np.maximum(0, np.sin(2 * np.pi * f * t)))
s = np.tanh(s * 0.6)
s = s / np.abs(s).max() * 0.6
with wave.open(os.path.join(sys.argv[1], "hs_hum.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(R)
    w.writeframes((s * 32767).astype("<i2").tobytes())

# the axe going through the air: rushing noise that swells and dies in a third of a second
import wave as _w, random as _r, math as _m, struct as _s, sys as _y, os as _o
_r.seed(3); lo = band = 0.0; out = []
for i in range(int(0.34 * 44100)):
    u = i / (0.34 * 44100); f = 0.05 + 0.16 * _m.sin(_m.pi * min(1, u * 1.15)) ** 2
    lo += f * band; band += f * (_r.uniform(-1, 1) - lo - 0.55 * band); out.append(band * _m.sin(_m.pi * u) ** 3)
top = max(abs(v) for v in out)
with _w.open(_o.path.join(_y.argv[1], "hs_swish.wav"), "wb") as f:
    f.setnchannels(1); f.setsampwidth(2); f.setframerate(44100); f.writeframes(b"".join(_s.pack("<h", int(v / top * 20000)) for v in out))
