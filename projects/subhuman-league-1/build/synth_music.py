"""Original synthesized music for The Sub-Human League (no library tracks -> no Content ID claims).
Writes sfx/music.wav (bouncy comedy loop), sting.wav (dramatic brass hit), choir.wav ("ahh" pad), tbc.wav (jazzy end sting).
usage: python projects/subhuman-league-1/build/synth_music.py [out_dir]
Also: drums.wav (military snare roll + bass hit), shimmer.wav (icy rising sparkle).
"""
import wave
from pathlib import Path

import numpy as np

SR = 44100
import sys
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "sfx"
OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(7)


def hz(n):                      # midi -> Hz
    return 440 * 2 ** ((n - 69) / 12)


def env(n, a=0.005, d=0.25):
    t = np.arange(n) / SR
    return np.minimum(1, t / a) * np.exp(-t / d)


def pluck(f, dur, d=0.18):
    n = int(dur * SR); t = np.arange(n) / SR
    x = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(4 * np.pi * f * t) + 0.12 * np.sin(6 * np.pi * f * t)
    return x * env(n, 0.003, d)


def saw(f, t, k=12):
    return sum(np.sin(2 * np.pi * f * h * t) / h for h in range(1, k))


def lowpass(x, fc):
    a = np.exp(-2 * np.pi * fc / SR); y = np.zeros_like(x); s = 0.0
    for i in range(len(x)):
        s = (1 - a) * x[i] + a * s; y[i] = s
    return y


def put(buf, x, t0, g=1.0):
    i = int(t0 * SR); j = min(len(buf), i + len(x)); buf[i:j] += x[:j - i] * g


def save(name, x):
    x = x / (np.abs(x).max() + 1e-9) * 0.89
    st = np.stack([x, x], 1)
    with wave.open(str(OUT / name), "wb") as w:
        w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((st * 32767).astype(np.int16).tobytes())
    print("wrote", OUT / name, f"{len(x) / SR:.1f}s")


# ---- music.wav: bouncy "sneaky-silly" loop, 132 bpm, C major / A minor, 8 bars x2 ----
bpm = 132; b = 60 / bpm
prog = [(48, [60, 64, 67]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 62])] * 2
mel = [72, None, 74, 76, 79, None, 76, 74, 72, None, 69, 72, 74, None, 71, None,
       72, 74, 76, None, 77, 76, 74, 72, 69, 71, 72, None, 67, None, None, None]
L = len(prog) * 4 * b
m = np.zeros(int(L * 2 * SR) + SR)
for rep in range(2):
    base = rep * L
    for bi, (root, ch) in enumerate(prog):
        t0 = base + bi * 4 * b
        for beat in range(4):                                   # oom-pah bass + offbeat chord
            put(m, pluck(hz(root if beat % 2 == 0 else root + 7), b * 0.9, 0.14), t0 + beat * b, 0.55)
            for n in ch:
                put(m, pluck(hz(n), b * 0.5, 0.07), t0 + beat * b + b / 2, 0.16)
        for k in range(4):                                      # tick hat
            put(m, rng.normal(0, 1, int(0.03 * SR)) * env(int(0.03 * SR), 0.001, 0.01), t0 + k * b + b / 2, 0.05)
    for i, n in enumerate(mel):                                 # bassoon-ish lead in eighths
        if n is None:
            continue
        t0 = base + i * b; d = b * 0.95
        tt = np.arange(int(d * SR)) / SR
        x = (np.sin(2 * np.pi * hz(n - 12) * tt) + 0.5 * np.sin(4 * np.pi * hz(n - 12) * tt) + 0.3 * np.sin(6 * np.pi * hz(n - 12) * tt))
        put(m, x * env(len(tt), 0.01, 0.22), t0, 0.32)
save("music.wav", m[:int(L * 2 * SR)])

# ---- sting.wav: dramatic brass hit + timpani (power-up titles) ----
d = 2.2; t = np.arange(int(d * SR)) / SR
x = sum(saw(hz(n), t) for n in [38, 50, 53, 57, 62])
x = lowpass(x, 1800) * np.minimum(1, t / 0.02) * np.exp(-t / 0.9)
timp = np.sin(2 * np.pi * (hz(38) * (1 + 0.3 * np.exp(-t * 20))) * t) * np.exp(-t / 0.6)
save("sting.wav", x * 0.6 + timp * 1.2)

# ---- choir.wav: heavenly "ahh" pad (the dollar held high) ----
d = 2.8; t = np.arange(int(d * SR)) / SR
x = np.zeros_like(t)
for n in [60, 64, 67, 72, 76]:
    for det in (-0.12, 0, 0.12):
        f = hz(n + det) * (1 + 0.006 * np.sin(2 * np.pi * 5.2 * t + n))
        x += np.sin(2 * np.pi * f * t) + 0.3 * np.sin(4 * np.pi * f * t) + 0.15 * np.sin(6 * np.pi * f * t)
x *= np.minimum(1, t / 0.35) * np.minimum(1, (d - t) / 0.6)
save("choir.wav", lowpass(x, 2600))

# ---- tbc.wav: jazzy walk-down + final chord (TO BE CONTINUED) ----
d = 3.0; o = np.zeros(int(d * SR))
for i, n in enumerate([45, 44, 43, 42]):
    put(o, pluck(hz(n), 0.4, 0.2), i * 0.3, 0.9)
for n in [53, 57, 60, 64, 67]:
    put(o, pluck(hz(n), 1.8, 0.7), 1.25, 0.35)
put(o, pluck(hz(41), 1.8, 0.7), 1.25, 0.9)
save("tbc.wav", o)

# ---- drums.wav: military snare roll into a big bass-drum + cymbal hit (General Gravity) ----
d = 2.4; o = np.zeros(int(d * SR))
for i in range(36):                                            # accelerating snare roll
    tt = 1.2 * (i / 36) ** 0.8
    n = int(0.05 * SR)
    hit = rng.normal(0, 1, n) * env(n, 0.001, 0.03) + 0.4 * np.sin(2 * np.pi * 190 * np.arange(n) / SR) * env(n, 0.001, 0.04)
    put(o, hit, tt, 0.25 + 0.5 * i / 36)
t = np.arange(int(1.2 * SR)) / SR
put(o, np.sin(2 * np.pi * (55 * (1 + 0.6 * np.exp(-t * 25))) * t) * np.exp(-t / 0.45), 1.25, 1.6)
put(o, lowpass(rng.normal(0, 1, len(t)), 7000) * np.exp(-t / 0.7) * 0.5, 1.25, 1.0)
save("drums.wav", o)

# ---- shimmer.wav: icy rising sparkle (Glacier Strike) ----
d = 2.0; o = np.zeros(int(d * SR))
for i in range(28):
    f = hz(84 + (i * 5) % 14 + i // 4)
    put(o, pluck(f, 0.5, 0.25) * 0.5, i * 0.06, 0.4)
t = np.arange(int(d * SR)) / SR
o += 0.15 * np.sin(2 * np.pi * (600 + 900 * t / d) * t) * np.minimum(1, t / 1.5)
save("shimmer.wav", o)

# ---- Part 3 effects: boing, sad trombone, car honk, siren chirp, tap, rustle ----
t = np.arange(int(0.9 * SR)) / SR                                   # boing: pitch-wobbling spring
f = 180 + 260 * np.exp(-t * 3) * (1 + 0.5 * np.sin(2 * np.pi * 14 * t))
save("boing.wav", np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.35) * 0.8)

o = np.zeros(int(2.6 * SR))                                          # sad trombone: wah wah wah waaah
for i, (n, d) in enumerate([(58, 0.45), (57, 0.45), (56, 0.45), (55, 1.1)]):
    tt = np.arange(int(d * SR)) / SR
    vib = 1 + (0.012 * np.sin(2 * np.pi * 6 * tt) if i == 3 else 0)
    x = saw(hz(n) * vib, tt, 10) * np.minimum(1, tt / 0.04) * np.minimum(1, (d - tt) / 0.12)
    x *= 0.6 + 0.4 * np.sin(np.pi * np.minimum(1, tt / d))             # wah
    put(o, lowpass(x, 1400) * 0.5, sum(v[1] for v in [(58, 0.45), (57, 0.45), (56, 0.45)][:i]))
save("trombone.wav", o)

t = np.arange(int(0.7 * SR)) / SR                                    # car honk: two detuned squares
x = np.sign(np.sin(2 * np.pi * 415 * t)) + np.sign(np.sin(2 * np.pi * 500 * t))
x = lowpass(x, 2500) * np.minimum(1, t / 0.01) * np.minimum(1, (0.7 - t) / 0.05)
save("honk.wav", x * 0.35)

t = np.arange(int(1.2 * SR)) / SR                                    # siren chirp: whoop up and down
f = 650 + 550 * np.sin(np.pi * np.minimum(1, t / 0.6)) ** 2
save("siren.wav", np.sin(2 * np.pi * np.cumsum(f) / SR) * np.minimum(1, (1.2 - t) / 0.2) * 0.45)

t = np.arange(int(0.12 * SR)) / SR                                   # finger tap
save("tap.wav", (np.sin(2 * np.pi * 900 * t) * 0.5 + rng.normal(0, 0.3, len(t))) * np.exp(-t / 0.02))

t = np.arange(int(1.0 * SR)) / SR                                    # bush rustle
save("rustle.wav", lowpass(rng.normal(0, 1, len(t)), 3500) * (0.4 + 0.6 * np.abs(np.sin(t * 19))) * np.minimum(1, (1 - t) / 0.3) * 0.4)
