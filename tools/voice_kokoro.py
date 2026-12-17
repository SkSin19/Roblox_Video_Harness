"""Narration with Kokoro (open source, Apache 2.0) + word timings.

Usage (tts-venv): python tools/voice_kokoro.py <lines.json> <out_dir> [ID ...]
lines.json: {"voice": "am_michael", "lang": "a", "speed": 1.05,
             "lines": [{"id": "R01", "text": "...", "speed": optional, "voice": optional, "pitch": optional}]}
  pitch = semitones up (+) or down (-), applied after generation; "tempo" = final speed factor (default 1).
  "preset": "high" = the timbre of the high-pitch narrator (am_adam, speed 1.1, pitch +4, tempo 1.06).
            Used to build voices/adam_high_ref.wav. The real narrator is a Chatterbox clone of that ref
            (guidebooks/04 section 9); this preset is only the Kokoro fallback.
Optional IDs regenerate only those lines.
Writes <out_dir>/<id>.wav (24 kHz mono, silence trimmed) and timings.json (word start/end in seconds).
"""
import json
import os
import sys

os.environ.setdefault("HF_HOME", "D:/1AFullStackProj/hf_cache")
from pathlib import Path

import numpy as np
import soundfile as sf
from kokoro import KPipeline

cfg = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
PRESETS = {"high": {"voice": "am_adam", "speed": 1.1, "pitch": 4, "tempo": 1.06}}
pipe = KPipeline(lang_code=cfg.get("lang", "a"), repo_id="hexgrad/Kokoro-82M")
SR = 24000
only = set(sys.argv[3:])
tf = out / "timings.json"
timings = json.loads(tf.read_text()) if only and tf.exists() else {}


def opt(ln, k, d=None):
    pl = PRESETS.get(ln.get("preset"), {})
    pc = PRESETS.get(cfg.get("preset"), {})
    return ln.get(k, pl.get(k, cfg.get(k, pc.get(k, d))))


def shift(a, semis, tempo):
    """Pitch up/down by semitones and set the final speed; returns audio and the time scale."""
    if not semis and tempo == 1:
        return a, 1.0
    import subprocess, tempfile
    k = 2 ** (semis / 12)
    at = tempo / k
    chain = [f"asetrate={round(SR * k)}", f"aresample={SR}"]
    while at < 0.5:
        chain.append("atempo=0.5"); at /= 0.5
    while at > 2.0:
        chain.append("atempo=2.0"); at /= 2.0
    chain.append(f"atempo={at:.5f}")
    with tempfile.TemporaryDirectory() as td:
        i, o = Path(td) / "i.wav", Path(td) / "o.wav"
        sf.write(i, a, SR)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", str(i), "-af", ",".join(chain), str(o)], check=True)
        b, _ = sf.read(o, dtype="float32")
    return b, 1.0 / tempo


for ln in cfg["lines"]:
    if only and ln["id"] not in only:
        continue
    audio, words, off = [], [], 0.0
    for r in pipe(ln["text"], voice=opt(ln, "voice"), speed=opt(ln, "speed", 1.0)):
        a = r.audio.numpy()
        for t in r.tokens or []:
            if t.start_ts is not None and t.text.strip() and any(c.isalnum() for c in t.text):
                words.append({"word": t.text, "start": off + t.start_ts, "end": off + (t.end_ts or t.start_ts + 0.2)})
        audio.append(a)
        off += len(a) / SR
    a = np.concatenate(audio)
    idx = np.where(np.abs(a) > 0.008)[0]
    s0 = max(0, idx[0] - 240)
    s1 = min(len(a), idx[-1] + 1440)
    a = a[s0:s1]
    sh = s0 / SR
    for w in words:
        w["start"] = round(max(0.0, w["start"] - sh), 3)
        w["end"] = round(max(0.0, w["end"] - sh), 3)
    a, sc = shift(a, opt(ln, "pitch", 0), opt(ln, "tempo", 1.0))
    for w in words:
        w["start"] = round(w["start"] * sc, 3)
        w["end"] = round(w["end"] * sc, 3)
    sf.write(out / f"{ln['id']}.wav", a, SR)
    timings[ln["id"]] = words
    print(ln["id"], f"{len(a) / SR:.2f}s", len(words), "words")
(out / "timings.json").write_text(json.dumps(timings, indent=1))
