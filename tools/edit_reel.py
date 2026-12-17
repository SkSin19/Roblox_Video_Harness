"""Roblox_Harness editor: voice lines + recorded Roblox clips + real SFX -> finished 1080x1920 Short.

Usage (from the harness root):  python tools/edit_reel.py projects/<slug> [plan.json]
Reads   projects/<slug>/plan.json, lines.json, voice/<id>.wav + voice/timings.json, takes/<clip>.mp4 + takes/durations.json
Sounds  projects/<slug>/sfx/*.wav first, then sfx_lib/*.wav (any file name = an sfx name)
Writes  projects/<slug>/out/final.mp4  (+ out/mix.wav, out/_contact.jpg)

Full plan reference: guidebooks/10_Captions_and_Edit.md. Short version:
{
  "tag": "THE SEVENTH ROOM · PART 1" | null,         "end_title": ["PART 2", "THE GUEST"] | null,
  "grade": "horror" | "neutral" | "warm" | "cold" | "vibrant" | "noir" | "dream" | "<raw ffmpeg filter>",
  "vignette": 0.5, "grain": 4.5,
  "voice_fx": "narrator" | "dry" | "radio" | "whisper" | "demon" | "cave",
  "caption": {"font": "C:/Windows/Fonts/ariblk.ttf", "size": 82, "color": [255,255,255], "stroke": 9,
              "stroke_color": [0,0,0], "y": 1290, "max_words": 3, "uppercase": true,
              "emph_scale": 1.22, "emph_color": null, "pop": 0.1},
  "beds": {"eerie": 0.22, "drone": 0.05, "wind": 0.08},     sound beds under everything (lib names or drone/wind)
  "layers": {"walla": 0.16, "music": 0.15},                 switchable loops ("music" = file music.wav or synth waltz)
  "exterior": [clip ids that get wind],
  "lines": [{"id": "R01", "shots": [["S01", null], ["S02", "word"], ["S03@1.2", "word#2"]],
             "pause": 0.3, "pause_shot": "S04",
             "emph": ["death"],                                   bigger caption words (natural stress)
             "fx": "whisper",                                     per-line voice effect override
             "sfx": [["slam", "word" | 0 | "end", offset_s, gain]],
             "layer": [["walla", "on" | "off", "word" | 0, offset_s]],      layer "beds" = all beds
             "flash": "word", "shake": "word", "tick": true, "end_card": true,
             "title": {"text": "LORD HAVOC", "at": "word" | 0 | "end", "off": 0, "dur": 1.6, "color": [230,30,40],
                       "stroke": [0,0,0], "y": 560, "size": 150, "font": "C:/Windows/Fonts/ariblk.ttf"}}],
                                                            title card that slams in; always fitted inside safe_x
  "duck": {"under_voice_db": 4, "fx_over_voice_db": 6, "max_cut_db": 12, "attack": 0.08, "release": 0.45} | false,
                                                            voice untouched; music/beds/SFX dip under_voice_db while it talks,
                                                            loud SFX hits are cut further
  "safe_x": 140                                             side margin (px) that text never crosses
}
"""
import json
import re
import subprocess
import sys
import wave
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.signal import lfilter

D = Path(sys.argv[1])
PLAN = next((a for a in sys.argv[2:] if not a.startswith("--")), "plan.json")
ROOT = Path(__file__).resolve().parent.parent
LIBS = [D / "sfx", ROOT / "sfx_lib"]
OUT = D / "out"
OUT.mkdir(exist_ok=True)
SR = 44100
FPS = 30
rng = np.random.default_rng(11)

plan = json.loads((D / PLAN).read_text(encoding="utf-8"))
FORMAT = plan.get("format", "short")              # "short" 1080x1920 from takes/  |  "video" 1920x1080 from takes_16x9/
W, H = (1080, 1920) if FORMAT == "short" else (1920, 1080)
TAKES = D / ("takes" if FORMAT == "short" else "takes_16x9")
VD = D / plan.get("voice", "voice")
timings = json.loads((VD / "timings.json").read_text())
LINES_FILE = D / plan.get("lines_file", "lines.json")
script = {l["id"]: l["text"] for l in json.loads(LINES_FILE.read_text(encoding="utf-8"))["lines"]}
EXT = set(plan.get("exterior", []))
DUR = json.loads((TAKES / "durations.json").read_text())

CAP = {"font": "C:/Windows/Fonts/ariblk.ttf", "size": 82, "color": [255, 255, 255], "stroke": 9, "stroke_color": [0, 0, 0],
       "y": 1290, "max_words": 3, "uppercase": True, "emph_scale": 1.22, "emph_color": None, "pop": 0.1}
if FORMAT != "short":
    CAP.update({"size": 64, "y": 850, "max_words": 4, "stroke": 7})
CAP.update(plan.get("caption", {}))

GRADES = {
    "neutral": "eq=brightness=0.02:contrast=1.04:saturation=1.05:gamma=1.04",
    "horror": "eq=brightness=0.035:contrast=1.06:saturation=1.08:gamma=1.08",
    "warm": "eq=brightness=0.03:contrast=1.05:saturation=1.12:gamma=1.05,colorbalance=rs=0.04:gs=0.01:bs=-0.04:rh=0.03:bh=-0.03",
    "cold": "eq=brightness=0.02:contrast=1.08:saturation=0.95:gamma=1.04,colorbalance=rs=-0.03:bs=0.05:rh=-0.02:bh=0.04",
    "vibrant": "eq=brightness=0.04:contrast=1.08:saturation=1.3:gamma=1.06",
    "noir": "hue=s=0,eq=contrast=1.25:brightness=0.02:gamma=1.05",
    "dream": "eq=brightness=0.05:contrast=0.95:saturation=1.15:gamma=1.1,gblur=sigma=0.6",
}
GRADE = GRADES.get(plan.get("grade", "horror"), plan.get("grade", GRADES["horror"])) + ",unsharp=5:5:0.4"

VOICE_FX = {
    "narrator": "highpass=f=70,lowpass=f=11000,bass=g=3:f=120,equalizer=f=3000:t=q:w=1.2:g=2,apad=pad_dur=0.6,"
                "aecho=0.85:0.5:40|90:0.14|0.07,acompressor=threshold=-20dB:ratio=3:attack=4:release=120:makeup=2",
    "dry": "highpass=f=70,lowpass=f=12000,acompressor=threshold=-20dB:ratio=2.5:attack=5:release=120:makeup=2,apad=pad_dur=0.3",
    "radio": "highpass=f=400,lowpass=f=3200,acompressor=threshold=-22dB:ratio=5:makeup=4,apad=pad_dur=0.3",
    "whisper": "highpass=f=200,lowpass=f=9000,afftfilt=real='hypot(re,im)*cos((random(0)*2-1)*2*3.14)':"
               "imag='hypot(re,im)*sin((random(1)*2-1)*2*3.14)':win_size=128:overlap=0.8,volume=1.6,apad=pad_dur=0.4",
    "demon": "asetrate=44100*0.82,aresample=44100,atempo=1.22,bass=g=6:f=90,aecho=0.8:0.6:60:0.3,"
             "acompressor=threshold=-20dB:ratio=4:makeup=3,apad=pad_dur=0.6",
    "cave": "highpass=f=80,aecho=0.8:0.7:120|260:0.35|0.2,acompressor=threshold=-20dB:ratio=3:makeup=2,apad=pad_dur=1.0",
}
DEFAULT_FX = plan.get("voice_fx", "narrator")


def norm(w):
    return re.sub(r"[^a-z0-9']", "", w.lower())


def words_for(lid):
    """Timed words, with the script's spelling when the count matches (fixes '1 000' -> 'One thousand')."""
    ws = [dict(w) for w in timings[lid]]
    sw = script.get(lid, "").replace("...", " ").replace("—", " ").split()
    if len(sw) == len(ws):
        for w, s in zip(ws, sw):
            w["word"] = s.strip(".,?!;:\"")
    return ws


# ---------------- voice ----------------
def process_line(ln):
    lid = ln["id"]
    wav = OUT / f"{lid}.wav"
    fx = VOICE_FX.get(ln.get("fx", DEFAULT_FX), ln.get("fx", DEFAULT_FX))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(VD / f"{lid}.wav"),
                    "-af", f"aresample=44100,{fx}", "-ac", "1", str(wav)], check=True)
    with wave.open(str(wav)) as w:
        a = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).astype(np.float32) / 32768
    ws = words_for(lid)
    return a, ws, ws[-1]["end"] + 0.06


def find(ws, key):
    if key in (0, None):
        return 0.0
    if key == "end":
        return ws[-1]["end"]
    k, _, n = str(key).partition("#")
    n = int(n or 1)
    hits = [w["start"] for w in ws if norm(w["word"]) == norm(k)]
    if len(hits) < n:
        raise KeyError(f"word {key!r} not in {[w['word'] for w in ws]}")
    return hits[n - 1]


# ---------------- timeline ----------------
segments, captions, events, flashes, shakes, voice, ticks = [], [], [], [], [], [], []
titles = []
layer_ev = {}
end_card_t = None
t = 0.1
for ln in plan["lines"]:
    a, ws, dur = process_line(ln)
    voice.append((t, a))
    shots = ln.get("shots", [])
    starts = [t + find(ws, k) for _, k in shots]
    line_end = t + dur
    nxt = line_end + ln.get("pause", 0.3)
    for i, (sh, _) in enumerate(shots):
        segments.append([starts[i], starts[i + 1] if i + 1 < len(shots) else line_end, sh])
    if ln.get("pause_shot"):
        segments.append([line_end, nxt, ln["pause_shot"]])
    for e in ln.get("sfx", []):
        g = e[3] if len(e) > 3 else 1.0
        events.append((t + find(ws, e[1]) + e[2], e[0], g))
    evs = [[x[0], x[1], x[2], x[3] if len(x) > 3 else 0] for x in ln.get("layer", [])]
    evs += [["music", x[0], x[1], x[2]] for x in ln.get("music", [])]       # legacy keys
    evs += [["walla", x[0], x[1], x[2]] for x in ln.get("walla", [])]
    for name, st, k, off in evs:
        layer_ev.setdefault(name, []).append((t + find(ws, k) + off, st))
    if "flash" in ln:
        flashes.append(t + find(ws, ln["flash"]))
    if "shake" in ln:
        shakes.append(t + find(ws, ln["shake"]))
    for ti in ([ln["title"]] if isinstance(ln.get("title"), dict) else ln.get("title", [])):
        at = ti.get("at", 0)
        t0 = t + (dur if at == "end" else find(ws, at)) + ti.get("off", 0)
        titles.append((t0, t0 + ti.get("dur", 1.6), ti))
    if ln.get("tick"):
        ticks.append((t - 0.2, nxt))
    if ln.get("end_card"):
        end_card_t = t - 0.05
    emph = set(norm(x) for x in ln.get("emph", []) + ln.get("red", []))
    chunk = []
    for i, w in enumerate(ws):
        chunk.append(w)
        gap = i + 1 < len(ws) and ws[i + 1]["start"] - w["end"] > 0.18
        if len(chunk) == CAP["max_words"] or gap or i == len(ws) - 1:
            c1 = t + (ws[i + 1]["start"] if i + 1 < len(ws) else ws[-1]["end"] + 0.25)
            captions.append((t + chunk[0]["start"], c1, [(x["word"], t + x["start"], norm(x["word"]) in emph) for x in chunk]))
            chunk = []
    t = nxt
TOTAL = t + 0.2
segments.sort(key=lambda s: s[0])
segments[0][0] = 0.0
for i in range(len(segments) - 1):
    segments[i][1] = segments[i + 1][0]
if end_card_t is not None:
    segments = [s for s in segments if s[0] < end_card_t]
    segments[-1][1] = end_card_t
else:
    segments[-1][1] = TOTAL
print(f"total {TOTAL:.2f}s, {len(segments)} shots")
for s0, s1, sh in segments:
    print(f"  {s0:6.2f}-{s1:6.2f} ({s1 - s0:4.2f}) {sh}")


# ---------------- sound ----------------
N = int(SR * (TOTAL + 0.5))
tt = np.arange(N) / SR


def onepole(x, fc):
    a = np.exp(-2 * np.pi * fc / SR)
    return lfilter([1 - a], [1, -a], x)


def env(n, a, r):
    e = np.ones(n)
    ia = max(1, int(a * SR))
    e[:ia] = np.linspace(0, 1, ia)
    e *= np.exp(-np.arange(n) / (r * SR))
    return e


_cache = {}


def lib_path(name):
    for d in LIBS:
        p = d / f"{name}.wav"
        if p.exists():
            return p
    return None


def lib(name):
    if name not in _cache:
        p = lib_path(name)
        if p is None:
            raise FileNotFoundError(f"sound '{name}' not in {[str(x) for x in LIBS]}")
        raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(p), "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
                             capture_output=True, check=True).stdout
        a = np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768
        _cache[name] = a / max(1e-4, np.abs(a).max())
    return _cache[name]


def looped(name, n):
    a = lib(name)
    return np.tile(a, int(np.ceil(n / len(a))) + 1)[:n]


def drone():
    lfo = 0.6 + 0.4 * np.sin(2 * np.pi * 0.07 * tt)
    s = (np.sin(2 * np.pi * 55 * tt) + 0.6 * np.sin(2 * np.pi * 55.4 * tt)
         + 0.3 * np.sin(2 * np.pi * 82.4 * tt + np.sin(2 * np.pi * 0.11 * tt)))
    return s * lfo / 2.0


def wind():
    n = onepole(onepole(rng.standard_normal(N), 500), 900)
    gust = 0.5 + 0.5 * np.sin(2 * np.pi * 0.09 * tt + 1.3) * np.sin(2 * np.pi * 0.023 * tt)
    return n / np.abs(n).max() * gust


def pluck(f, dur=0.9, bright=1.0):
    n = int(SR * dur)
    x = np.arange(n) / SR
    s = sum(np.sin(2 * np.pi * f * k * x) * (0.6 ** (k - 1)) * bright ** (k - 1) for k in range(1, 6))
    return s * env(n, 0.004, 0.35)


def waltz():
    """Minor music-box waltz, muffled as if through a wall (used when no music.wav exists)."""
    beat = 60 / 168
    prog = [(57, [60, 64]), (50, [57, 60, 65]), (52, [56, 59, 64]), (57, [60, 64]),
            (53, [57, 60]), (50, [57, 62]), (52, [56, 62]), (57, [60, 64])]
    mel = [76, 74, 72, 74, 71, 72, 68, 69, 72, 71, 69, 71, 72, 74, 76, 74, 72, 71, 69, 68, 71, 69, 69, 69]
    out = np.zeros(N)
    hz = lambda m: 440 * 2 ** ((m - 69) / 12)
    bar = i_mel = 0
    tb = 0.0
    while tb < TOTAL:
        root, ch = prog[bar % len(prog)]
        for b in range(3):
            i = int((tb + b * beat) * SR)
            s = pluck(hz(root - 12), 1.2, 0.6) * 0.9 if b == 0 else sum(pluck(hz(m), 0.5, 0.7) for m in ch) * 0.35
            s2 = pluck(hz(mel[i_mel % len(mel)]), 0.6, 0.9) * 0.55
            i_mel += 1
            for snd in (s, s2):
                k = min(len(snd), N - i)
                if k > 0:
                    out[i:i + k] += snd[:k]
        tb += 3 * beat
        bar += 1
    out = onepole(onepole(out, 2200), 3200)
    return out / np.abs(out).max()


def tickbed():
    out = np.zeros(N)
    for s0, s1 in ticks:
        k, x = 0, s0
        while x < s1:
            n = int(SR * 0.07)
            f = 2100 if k % 2 == 0 else 1600
            cl = np.sin(2 * np.pi * f * np.arange(n) / SR) * env(n, 0.0005, 0.01)
            cl += onepole(rng.standard_normal(n), 4000) * env(n, 0.0005, 0.006) * 0.8
            cl += np.sin(2 * np.pi * 180 * np.arange(n) / SR) * env(n, 0.001, 0.02) * 0.5
            i = int(x * SR)
            m = min(n, N - i)
            if m > 0:
                out[i:i + m] += cl[:m]
            x += 0.5
            k += 1
    return out


def whoosh():
    n = int(SR * 0.7)
    x = np.arange(n) / SR
    no = rng.standard_normal(n)
    out = np.zeros(n)
    for k in range(0, n, 1024):
        out[k:k + 1024] = onepole(no[k:k + 1024], 300 + 5000 * (k / n))
    return out / np.abs(out).max() * np.sin(np.pi * x / x[-1]) ** 2


def riser():
    n = int(SR * 2.6)
    x = np.arange(n) / SR
    f = 160 + 900 * (x / x[-1]) ** 2
    tone = np.sin(2 * np.pi * np.cumsum(f) / SR) * 0.3 + np.sin(2 * np.pi * np.cumsum(f * 1.06) / SR) * 0.25
    return (tone + onepole(rng.standard_normal(n), 5000) * 0.35) * (x / x[-1]) ** 2.2


def heart(beats=3):
    one = int(SR * 0.75)
    n = one * beats
    out = np.zeros(n)
    for b in range(beats):
        for off, g in ((0.0, 1.0), (0.22, 0.7)):
            m = int(SR * 0.3)
            x = np.arange(m) / SR
            th = np.sin(2 * np.pi * (60 - 28 * x) * x) * np.exp(-x * 16) * g
            i = b * one + int(off * SR)
            out[i:i + m] += th[: n - i]
    return out / np.abs(out).max()


def stinger():
    n = int(SR * 3.0)
    x = np.arange(n) / SR
    sub = np.sin(2 * np.pi * np.cumsum(70 * np.exp(-x * 1.5) + 28) / SR) * env(n, 0.002, 1.2)
    scr = sum(np.sin(2 * np.pi * f * x + 3 * np.sin(2 * np.pi * 7 * x)) for f in (1870, 2490, 3310)) / 3 * env(n, 0.003, 0.5) * 0.5
    s = sub + scr + onepole(rng.standard_normal(n), 3000) * env(n, 0.001, 0.15) * 0.6
    return s / np.abs(s).max()


def pop():
    n = int(SR * 0.12)
    x = np.arange(n) / SR
    return np.sin(2 * np.pi * (900 - 4000 * x) * x) * env(n, 0.001, 0.03)


def ding():
    n = int(SR * 1.2)
    x = np.arange(n) / SR
    return (np.sin(2 * np.pi * 1320 * x) + 0.4 * np.sin(2 * np.pi * 2640 * x)) * env(n, 0.002, 0.35)


SYN = {"whoosh": whoosh, "riser": riser, "heart": heart, "stinger": stinger, "pop": pop, "ding": ding}

vmix = np.zeros(N)
for st, a in voice:
    i = int(st * SR)
    vmix[i:i + len(a)] += a[: N - i]


def gate(evs, fade=0.06):
    ctrl = np.zeros(N)
    state, last = 0.0, 0
    for st, s in sorted(evs) + [(TOTAL + 1, "off")]:
        i = min(N, max(0, int(st * SR)))
        ctrl[last:i] = state
        state = 1.0 if s == "on" else 0.0
        last = i
    a = np.exp(-1 / (fade * SR))
    return lfilter([1 - a], [1, -a], ctrl)


ext = np.zeros(N)
for s0, s1, sh in segments:
    if sh.split("@")[0] in EXT:
        ext[int(s0 * SR):int(s1 * SR)] = 1
ext = onepole(ext, 1.5)

bed = np.zeros(N)
for name, g in plan.get("beds", {"eerie": 0.22, "drone": 0.05, "wind": 0.08}).items():
    if name == "drone":
        bed += drone() * g
    elif name == "wind":
        bed += wind() * (0.15 * g + g * ext)
    else:
        bed += looped(name, N) * g
if "beds" in layer_ev:                       # ["beds", "off", "word", 0] silences every bed (and "on" brings them back)
    bed *= gate([(0.0, "on")] + layer_ev["beds"], 0.12)
layers = plan.get("layers", {"music": 0.15, "walla": 0.16})
for name, evs in layer_ev.items():
    if name == "beds":
        continue
    g = layers.get(name, 0.15)
    src = (looped("music", N) if lib_path("music") else waltz()) if name == "music" else looped(name, N)
    bed += src * g * gate(evs, 0.05 if name == "music" else 0.25)
bed += tickbed() * 0.2
fx = np.zeros(N)
GAIN = {"slam": 0.75, "fall": 0.7, "fall2": 0.6, "boom": 0.6, "gclock": 0.55, "bell": 0.6, "toll": 0.6, "weld": 0.5,
        "wagon": 0.45, "steps": 0.35, "whoosh": 0.3, "riser": 0.35, "heart": 0.7, "stinger": 0.7, "pop": 0.4, "ding": 0.35}
GAIN.update(plan.get("sfx_gain", {}))
for st, name, g in events:
    s = SYN[name]() if (name in SYN and lib_path(name) is None) else lib(name)
    i = max(0, int(st * SR))
    m = min(len(s), N - i)
    fx[i:i + m] += s[:m] * GAIN.get(name, 0.5) * g
# ---- ducking: the voice is never touched; everything else steps aside for it ----
# 1) gentle dip: music, beds and SFX all drop `under_voice_db` while the narrator talks (smooth in/out)
# 2) loud-hit dip: an SFX that is still louder than the voice by more than fx_over_voice_db is cut further
DUCK = {"under_voice_db": 4.0, "under_attack": 0.15, "under_release": 0.5,
        "fx_over_voice_db": 6.0, "max_cut_db": 12.0, "attack": 0.08, "release": 0.45, "lookahead": 0.06}
if isinstance(plan.get("duck"), dict):
    DUCK.update(plan["duck"])
if plan.get("duck", True) is not False:
    hop = SR // 100                                   # 100 Hz control rate
    nb = N // hop
    def rms(x):
        return np.sqrt(np.mean(x[:nb * hop].reshape(nb, hop) ** 2, axis=1) + 1e-12)
    def speech_band(x):                             # 200-4000 Hz: the part of a sound that covers words
        return onepole(x - onepole(x, 200), 4000)
    def smooth_gain(target, attack, release):
        g = np.ones(nb)
        a_c, r_c = np.exp(-1 / (attack * 100)), np.exp(-1 / (release * 100))
        for i in range(1, nb):
            c = a_c if target[i] < g[i - 1] else r_c
            g[i] = c * g[i - 1] + (1 - c) * target[i]
        return np.interp(np.arange(N), np.arange(nb) * hop + hop / 2, g)
    rv = rms(speech_band(vmix))
    rv_s = np.convolve(rv, np.ones(15) / 15, mode="same")        # 150 ms voice level (ignores syllable gaps)
    talking = rv_s > rv_s.max() * 0.04
    hold = int(0.18 * 100)                                       # bridge the gaps between words
    talk = np.convolve(talking.astype(float), np.ones(2 * hold + 1), mode="same") > 0
    under = smooth_gain(np.where(talk, 10 ** (-DUCK["under_voice_db"] / 20), 1.0), DUCK["under_attack"], DUCK["under_release"])
    bed, fx = bed * under, fx * under
    print(f"under-voice duck: -{DUCK['under_voice_db']:.1f} dB on music/beds/SFX for {talk.mean() * 100:.0f}% of the reel")
    rn = rms(speech_band(fx))
    rn = np.convolve(rn, np.ones(5) / 5, mode="same")          # 50 ms SFX level
    lvl_v = np.where(talk, np.maximum(rv_s, 0.5 * np.convolve(rv_s, np.ones(41) / 41, mode="same")), 1e9)
    allowed = lvl_v * 10 ** (DUCK["fx_over_voice_db"] / 20)
    if "--duck-stats" in sys.argv:
        m = talk & (rn > 1e-4)
        r = 20 * np.log10(rn[m] / lvl_v[m])
        print('fx-vs-voice dB while talking: p50 %.1f p75 %.1f p90 %.1f p97 %.1f max %.1f' % tuple(np.percentile(r, [50, 75, 90, 97, 100])))
    target = np.clip(allowed / rn, 10 ** (-DUCK["max_cut_db"] / 20), 1.0)
    la = int(DUCK["lookahead"] * 100)                           # start the dip just before the loud hit
    target = np.array([target[i:i + la + 1].min() for i in range(nb)])
    gs = smooth_gain(target, DUCK["attack"], DUCK["release"])
    fx = fx * gs
    g = gs[(np.arange(nb) * hop + hop // 2).clip(0, N - 1)]
    dips = [(i / 100, 20 * np.log10(g[i])) for i in range(1, nb - 1) if g[i] < 0.7 and g[i] <= g[i - 1] and g[i] <= g[i + 1]]
    for tq, db in dips:
        print(f"  duck {tq:6.2f}s {db:5.1f} dB")
    rest = rms(speech_band(bed + fx))
    print(f"voice above music/beds/SFX while talking: {20 * np.log10(np.median(rv_s[talk]) / np.median(rest[talk])):.1f} dB (median, speech band)")
mix = vmix + bed + fx
fade = int(SR * 0.6)
mix[-fade:] *= np.linspace(1, 0, fade)
mix = mix / np.abs(mix).max() * 0.95
with wave.open(str(OUT / "mix_raw.wav"), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((mix * 32767).astype(np.int16).tobytes())
meas = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(OUT / "mix_raw.wav"), "-af",
                       "loudnorm=I=-14:TP=-1.5:LRA=11:print_format=json", "-f", "null", "-"], capture_output=True, text=True).stderr
m = json.loads(meas[meas.rindex("{"):meas.rindex("}") + 1])
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(OUT / "mix_raw.wav"), "-af",
                f"loudnorm=I=-14:TP=-1.5:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:"
                f"measured_LRA={m['input_lra']}:measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true",
                "-ar", str(SR), str(OUT / "mix.wav")], check=True)
print("audio done")
if "--audio-only" in sys.argv:
    sys.exit(0)


# ---------------- video ----------------
def clip_frames(spec, nframes):
    name, _, off = spec.partition("@")
    off = float(off or 0.03)
    avail = max(0.2, DUR.get(name, 3.0) - off - 0.05)
    speed = max(0.55, avail / (nframes / FPS)) if avail < nframes / FPS else 1.0
    vf = f"setpts=PTS/{speed:.4f},fps={FPS},{GRADE},tpad=stop_mode=clone:stop_duration=10"
    p = subprocess.Popen(["ffmpeg", "-v", "error", "-ss", f"{off:.3f}", "-i", str(TAKES / f"{name}.mp4"),
                          "-map", "0:v:0", "-vf", vf, "-frames:v", str(nframes), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
                         stdout=subprocess.PIPE)
    fs = W * H * 3
    for _ in range(nframes):
        b = p.stdout.read(fs)
        if len(b) < fs:
            break
        yield np.frombuffer(b, dtype=np.uint8).reshape(H, W, 3)
    p.stdout.close()
    p.wait()


yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
r = np.sqrt(((xx - W / 2) / (W * 0.7)) ** 2 + ((yy - H * 0.47) / (H * 0.66)) ** 2)
VIG = np.clip(1 - plan.get("vignette", 0.5) * np.clip(r - 0.45, 0, 1) ** 1.6, 0.3, 1)[..., None].astype(np.float32)
REDV = (np.clip(r - 0.35, 0, 1) ** 1.3)[..., None].astype(np.float32)
HIT_COL = np.array(plan.get("hit_color", [120, 0, 0]), np.float32)
GRAIN = [rng.normal(0, plan.get("grain", 4.5), (H, W, 1)).astype(np.float32) for _ in range(6)]

f_cap = ImageFont.truetype(CAP["font"], CAP["size"])
_fonts = {}


def font(sz):
    sz = int(sz)
    if sz not in _fonts:
        _fonts[sz] = ImageFont.truetype(CAP["font"], sz)
    return _fonts[sz]


f_tag = ImageFont.truetype("C:/Windows/Fonts/georgia.ttf", 34)
f_end1 = ImageFont.truetype("C:/Windows/Fonts/georgia.ttf", 64)
f_end2 = ImageFont.truetype("C:/Windows/Fonts/georgiab.ttf", 100)
TAG_Y = 170 if FORMAT == "short" else 40
END_Y = (820, 915) if FORMAT == "short" else (400, 490)
CCOL = tuple(CAP["color"])
SCOL = tuple(CAP["stroke_color"])
ECOL = tuple(CAP["emph_color"]) if CAP.get("emph_color") else CCOL


SAFE_X = plan.get("safe_x", 140 if FORMAT == "short" else 160)   # side margin: phones crop + Shorts buttons
SAFE_W = W - 2 * SAFE_X


def fit_font(path, size, text, maxw):
    """Largest font <= size whose text fits in maxw (titles, tag)."""
    size = int(size)
    while size > 12:
        f = ImageFont.truetype(path, size)
        if ImageDraw.Draw(Image.new("RGB", (1, 1))).textlength(text, font=f) <= maxw:
            return f
        size -= 2
    return ImageFont.truetype(path, size)


def draw_caption(d, words, tnow):
    up = (lambda s: s.upper()) if CAP["uppercase"] else (lambda s: s)
    full = [up(w) for w, _, _ in words]
    sizes = [CAP["size"] * (CAP["emph_scale"] if e else 1) for _, _, e in words]
    grow = 1 + CAP["pop"]                                        # widest moment of the pop animation
    space = d.textlength(" ", font=f_cap)
    widths = [d.textlength(w, font=font(s)) for w, s in zip(full, sizes)]
    widest = max(widths) * grow
    if widest > SAFE_W:                                          # one huge word: shrink the whole caption
        k = SAFE_W / widest
        sizes = [s * k for s in sizes]
        widths = [w * k for w in widths]
        space *= k
    lines, cur, cw = [], [], 0.0
    for i, w in enumerate(widths):                               # greedy wrap inside the safe width
        need = w * grow + (space if cur else 0)
        if cur and cw + need > SAFE_W:
            lines.append(cur)
            cur, cw = [], 0.0
            need = w * grow
        cur.append(i)
        cw += need
    lines.append(cur)
    y = CAP["y"]
    for line in lines:
        lw = sum(widths[i] for i in line) + space * (len(line) - 1)
        x = (W - lw) / 2
        lh = max(sizes[i] for i in line)
        for i in line:
            w, ts, e = words[i]
            if ts <= tnow + 0.02:
                age = min(1.0, (tnow - ts) / 0.1)
                pop = 1 + CAP["pop"] * (1 - age)
                f = font(sizes[i] * pop)
                ww = d.textlength(full[i], font=f)
                d.text((x + (widths[i] - ww) / 2, y + (lh - sizes[i] * pop) * 0.75), full[i], font=f,
                       fill=ECOL if e else CCOL, stroke_width=max(2, int(CAP["stroke"] * sizes[i] / CAP["size"])), stroke_fill=SCOL)
            x += widths[i] + space
        y += lh * 1.25


FINAL = "final.mp4" if FORMAT == "short" else "final_16x9.mp4"
ff = subprocess.Popen([
    "ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS),
    "-i", "-", "-i", str(OUT / "mix.wav"),
    "-c:v", "libx264", "-preset", "slow", "-crf", "19", "-maxrate", "16M", "-bufsize", "32M", "-pix_fmt", "yuv420p",
    "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(OUT / FINAL)], stdin=subprocess.PIPE)

nframes = int(TOTAL * FPS)
tag = plan.get("tag")
F_TAG = fit_font("C:/Windows/Fonts/georgia.ttf", 34, tag, SAFE_W) if tag else None
if plan.get("end_title"):
    F_END = (fit_font("C:/Windows/Fonts/georgia.ttf", 64, plan["end_title"][0], SAFE_W),
             fit_font("C:/Windows/Fonts/georgiab.ttf", 100, plan["end_title"][1], SAFE_W))
black = np.zeros((H, W, 3), np.uint8)
TITLE_SLAM = 1.15        # titles slam in from 1.15x: the font is fitted so even that frame stays inside the safe zone
for i, (t0, t1, ti) in enumerate(titles):
    fpath = ti.get("font", "C:/Windows/Fonts/ariblk.ttf")
    rows = ti["text"].split("\n")
    stroke = ti.get("stroke_w", 10)
    fonts_ = [fit_font(fpath, ti.get("size", 150), r, SAFE_W / TITLE_SLAM - 2 * stroke) for r in rows]
    titles[i] = (t0, t1, ti, rows, fonts_, fpath)


def draw_titles(img, tn):
    for t0, t1, ti, rows, fonts_, fpath in titles:
        if not (t0 <= tn < t1):
            continue
        k = min(1.0, (tn - t0) / 0.15)
        sc = 1 + (TITLE_SLAM - 1) * (1 - k) ** 2
        fade = min(1.0, (t1 - tn) / 0.15)
        layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
        d = ImageDraw.Draw(layer)
        y = ti.get("y", 560)
        sw = ti.get("stroke_w", 10)
        for r, f0 in zip(rows, fonts_):
            f = ImageFont.truetype(fpath, max(12, int(f0.size * sc)))
            w = d.textlength(r, font=f)
            x = max(SAFE_X, (W - w) / 2) if w <= SAFE_W else (W - w) / 2
            d.text((x, y - f.size / 2), r, font=f, fill=tuple(ti.get("color", [255, 255, 255])) + (int(255 * fade),),
                   stroke_width=int(sw * sc), stroke_fill=tuple(ti.get("stroke", [0, 0, 0])) + (int(255 * fade),))
            y += f0.size * 1.1
        img.alpha_composite(layer) if img.mode == "RGBA" else img.paste(layer, (0, 0), layer)


def frames():
    fr = black
    for s0, s1, name in segments:
        f0, f1 = int(round(s0 * FPS)), int(round(s1 * FPS))
        k = 0
        for fr in clip_frames(name, f1 - f0):
            yield fr, s0
            k += 1
        while k < f1 - f0:
            yield fr, s0
            k += 1
    while True:
        yield black, TOTAL


gen = frames()
for fi in range(nframes):
    tn = fi / FPS
    fr, s0 = next(gen)
    card = end_card_t is not None and tn >= end_card_t
    if card:
        frame = np.zeros((H, W, 3), np.float32)
    else:
        img = Image.fromarray(fr)
        zoom, dx, dy = 1.0, 0, 0
        if tn - s0 < 0.12 and s0 > 0:
            zoom = 1 + 0.04 * (1 - (tn - s0) / 0.12)                  # punch-in on every cut
        for fl in flashes:
            if 0 <= tn - fl < 0.3:
                zoom = max(zoom, 1 + 0.08 * (1 - (tn - fl) / 0.3))
        for sk in shakes:
            if 0 <= tn - sk < 0.55:
                kk = 1 - (tn - sk) / 0.55
                dx, dy = int(rng.uniform(-22, 22) * kk), int(rng.uniform(-16, 16) * kk)
        if dx or dy:
            zoom = max(zoom, 1.05)
        if zoom > 1.001:
            cw, ch = W / zoom, H / zoom
            x0 = min(max((W - cw) / 2 + dx, 0), W - cw)
            y0 = min(max((H - ch) / 2 + dy, 0), H - ch)
            img = img.resize((W, H), Image.BICUBIC, box=(x0, y0, x0 + cw, y0 + ch))
        frame = np.asarray(img).astype(np.float32)
        if s0 > 0 and tn - s0 < 0.05:
            frame *= 0.55 + 0.45 * (tn - s0) / 0.05
        frame = frame * VIG + GRAIN[fi % 6]
        for fl in flashes:
            if 0 <= tn - fl < 0.22:
                kk = 1 - (tn - fl) / 0.22
                frame = frame * (1 - 0.6 * kk) + np.array([255, 228, 220]) * 0.6 * kk
            if 0 <= tn - fl < 1.6:
                kk = 1 - (tn - fl) / 1.6
                frame = frame * (1 - REDV * 0.75 * kk) + REDV * HIT_COL * 0.75 * kk
    img = Image.fromarray(np.clip(frame, 0, 255).astype(np.uint8))
    d = ImageDraw.Draw(img)
    if tag:
        f_tag = F_TAG
        d.text(((W - d.textlength(tag, font=f_tag)) / 2, TAG_Y), tag, font=f_tag, fill=(185, 175, 160), stroke_width=2, stroke_fill=(0, 0, 0))
    if not card and titles:
        draw_titles(img, tn)
        d = ImageDraw.Draw(img)
    if not card:
        cap = next((c for c in captions if c[0] <= tn < c[1]), None)
        if cap:
            draw_caption(d, cap[2], tn)
    elif plan.get("end_title"):
        k = min(1.0, max(0.0, (tn - end_card_t - 0.15) / 0.4))
        l1, l2 = plan["end_title"]
        f_end1, f_end2 = F_END
        d.text(((W - d.textlength(l1, font=f_end1)) / 2, END_Y[0]), l1, font=f_end1, fill=tuple(int(v * k) for v in (210, 200, 185)))
        d.text(((W - d.textlength(l2, font=f_end2)) / 2, END_Y[1]), l2, font=f_end2,
               fill=tuple(int(v * k) for v in plan.get("end_color", [226, 36, 30])))
    ff.stdin.write(img.tobytes())
    if fi % 150 == 0:
        print(f"frame {fi}/{nframes}", flush=True)
ff.stdin.close()
ff.wait()
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(OUT / FINAL), "-vf",
                "fps=0.5,scale=216:-1,tile=11x4" if FORMAT == "short" else "fps=0.5,scale=320:-1,tile=6x6",
                "-frames:v", "1", str(OUT / f"_contact_{FORMAT}.jpg")])
print("wrote", OUT / FINAL, nframes, "frames; contact sheet", OUT / f"_contact_{FORMAT}.jpg")
