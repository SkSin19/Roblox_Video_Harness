"""Cut sound effects out of a Roblox capture made with roblox/core/SfxRecorder.lua.

usage (harness root):  python tools/sfx_cut.py <dest_dir> name1 name2 ...
  takes the newest capture, finds each sound by the silences between them (the recorder leaves 1 s gaps),
  writes <dest_dir>/<name>.wav (44.1 kHz stereo, short fades). Names in the order they were played.
"""
import re
import subprocess
import sys
import os
from pathlib import Path

dest = Path(sys.argv[1]); names = sys.argv[2:]
dest.mkdir(parents=True, exist_ok=True)
cap = Path(os.environ.get("LOCALAPPDATA", "")) / "Roblox" / "tmp-capture-storage" / "mcp"
d = max(cap.iterdir(), key=lambda p: p.stat().st_mtime)
mp4 = next(d.glob("*.mp4"))
raw = dest / "_rec.wav"
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(mp4), "-map", "0:a:0", "-ac", "2", "-ar", "44100", str(raw)], check=True)
log = subprocess.run(["ffmpeg", "-i", str(raw), "-af", "silencedetect=n=-50dB:d=0.6", "-f", "null", "-"], capture_output=True, text=True).stderr
starts = [float(x) for x in re.findall(r"silence_start: ([0-9.]+)", log)]
ends = [float(x) for x in re.findall(r"silence_end: ([0-9.]+)", log)]
# sounds lie between a silence_end and the next silence_start
spans = []
if starts and starts[0] > 0.3:
    spans.append((0.0, starts[0]))
for e in ends:
    nxt = [s for s in starts if s > e]
    if nxt:
        spans.append((e, nxt[0]))
print(f"found {len(spans)} sounds for {len(names)} names")
for name, (a, b) in zip(names, spans):
    dur = max(0.1, b - a + 0.1)
    out = dest / f"{name}.wav"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-ss", f"{max(0, a - 0.05):.3f}", "-t", f"{dur:.3f}", "-i", str(raw),
                    "-af", f"afade=t=in:d=0.02,afade=t=out:st={max(0, dur - 0.2):.3f}:d=0.2", str(out)], check=True)
    print(f"{name}: {a:.2f}-{b:.2f}s -> {out}")
