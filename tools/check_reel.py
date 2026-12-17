"""QA a finished video: duration, resolution, loudness (target -14 LUFS), black/frozen stretches, contact sheet.

usage (harness root):  python tools/check_reel.py projects/<slug>/out/final.mp4
"""
import json
import re
import subprocess
import sys
from pathlib import Path

f = Path(sys.argv[1])
pr = json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_entries", "format=duration:stream=width,height,codec_type",
                                         "-of", "json", str(f)]))
dur = float(pr["format"]["duration"])
v = next(s for s in pr["streams"] if s["codec_type"] == "video")
print(f"duration {dur:.1f}s  size {v['width']}x{v['height']}")
lu = subprocess.run(["ffmpeg", "-i", str(f), "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True).stderr
m = re.findall(r"I:\s+(-?[0-9.]+) LUFS", lu)
if m:
    i = float(m[-1])
    print(f"loudness {i:.1f} LUFS ({'OK' if -15.5 <= i <= -12.5 else 'FIX: aim for -14'})")
bd = subprocess.run(["ffmpeg", "-i", str(f), "-vf", "blackdetect=d=0.5:pix_th=0.06,freezedetect=n=0.003:d=1.5", "-an", "-f", "null", "-"],
                    capture_output=True, text=True).stderr
for line in bd.splitlines():
    if "black_start" in line or "freeze_start" in line:
        print("check:", line.split("]")[-1].strip())
if v["height"] > v["width"]:
    if dur > 180:
        print("NOTE: Shorts must be 3 minutes or less")
sheet = f.with_name(f.stem + "_qa.jpg")
cols = "11x4" if v["height"] > v["width"] else "6x6"
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(f), "-vf", f"fps={min(1, 44 / dur):.3f},scale=216:-1,tile={cols}",
                "-frames:v", "1", str(sheet)])
print("contact sheet:", sheet)
