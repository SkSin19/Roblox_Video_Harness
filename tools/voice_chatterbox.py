"""Expressive narration with Chatterbox (Resemble AI, MIT) cloned from a reference voice,
plus word timings from faster-whisper.

usage (cb-venv): python tools/voice_chatterbox.py <lines.json> <out_dir> [ID ...]
lines.json: {"ref": "voices/michael_ref.wav", "ex": 0.5, "cfg": 0.5, "temp": 0.8,
             "lines": [{"id": "R01", "text": "...", "ex": 0.7, "cfg": 0.3, "tempo": 0.9, "takes": 2}, ...]}
  ex    = emotion exaggeration (0.25 flat .. 1.0 intense)
  cfg   = pacing/adherence (lower = slower, more dramatic)
  tempo = time-stretch after generation (pitch kept), <1 slower
  ref   = per-line reference voice (another character), path relative to the harness root
Writes <out_dir>/<id>.wav (24 kHz mono, trimmed) and merges word timings into <out_dir>/timings.json.
Optional IDs regenerate only those lines.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
from difflib import SequenceMatcher
from pathlib import Path

os.environ.setdefault("HF_HOME", "D:/1AFullStackProj/hf_cache")
import numpy as np
import soundfile as sf
import torch
import perth

if perth.PerthImplicitWatermarker is None:
    perth.PerthImplicitWatermarker = perth.DummyWatermarker
from chatterbox.tts import ChatterboxTTS
from faster_whisper import WhisperModel

cfg = json.loads(Path(sys.argv[1]).read_text(encoding="utf-8"))
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
only = set(sys.argv[3:])
SR = 24000
tts = ChatterboxTTS.from_pretrained(device="cuda" if torch.cuda.is_available() else "cpu")
asr = WhisperModel("small.en", device="cpu", compute_type="int8")
tf = out / "timings.json"
timings = json.loads(tf.read_text()) if tf.exists() else {}


def norm(s):
    return re.sub(r"[^a-z0-9 ]", "", s.lower().replace("-", " ")).split()


def transcribe(path):
    segs, _ = asr.transcribe(str(path), word_timestamps=True, beam_size=5, language="en")
    return [{"word": re.sub(r"[^\w']", "", w.word), "start": round(w.start, 3), "end": round(w.end, 3)} for s in segs for w in s.words if re.sub(r"[^\w']", "", w.word)]


for ln in cfg["lines"]:
    if only and ln["id"] not in only:
        continue
    ex, cg, temp = ln.get("ex", cfg.get("ex", 0.5)), ln.get("cfg", cfg.get("cfg", 0.5)), ln.get("temp", cfg.get("temp", 0.8))
    best = None
    for take in range(ln.get("takes", cfg.get("takes", 2))):
        torch.manual_seed(1000 + take * 7 + hash(ln["id"]) % 100)
        ref = ln.get("ref", cfg["ref"])            # per-line ref = a different character voice
        if not Path(ref).is_absolute() and not Path(ref).exists():
            ref = str(Path(__file__).resolve().parent.parent / ref)
        wav = tts.generate(ln["text"], audio_prompt_path=ref, exaggeration=ex, cfg_weight=cg, temperature=temp)
        a = wav.squeeze(0).cpu().numpy()
        idx = np.where(np.abs(a) > 0.01)[0]
        if len(idx) == 0:
            continue
        a = a[max(0, idx[0] - 240): min(len(a), idx[-1] + 1200)]
        with tempfile.TemporaryDirectory() as td:
            raw = Path(td) / "raw.wav"
            sf.write(raw, a, SR)
            tempo = ln.get("tempo", 1.0)
            if abs(tempo - 1.0) > 1e-3:
                st = Path(td) / "st.wav"
                subprocess.check_call(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-af", f"atempo={tempo}", "-ar", str(SR), str(st)])
                a, _ = sf.read(st)
                sf.write(raw, a, SR)
            words = transcribe(raw)
        got = " ".join(w["word"].lower() for w in words)
        score = SequenceMatcher(None, norm(ln["text"]), norm(got)).ratio()
        dur = len(a) / SR
        # prefer intelligible takes; among equals prefer the longer (slower, more dramatic) one
        key = (round(score, 1), dur)
        print(ln["id"], f"take{take}", f"{dur:.2f}s", f"match={score:.2f}", got, flush=True)
        if best is None or key > best[0]:
            best = (key, a, words)
        if score >= 0.98 and take >= 0 and ln.get("takes", cfg.get("takes", 2)) == 1:
            break
    if best is None:
        print(ln["id"], "FAILED", flush=True)
        continue
    _, a, words = best
    sf.write(out / f"{ln['id']}.wav", a, SR)
    timings[ln["id"]] = words
    tf.write_text(json.dumps(timings, indent=1))
print("done", flush=True)
