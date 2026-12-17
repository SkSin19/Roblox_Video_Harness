"""Split a Roblox video_capture take into per-shot clips.

The client director flashes a full-screen magenta frame before every shot and a
green frame at the end. This finds those markers, cuts each shot out, rotates
it upright (the camera is rolled 90 deg), crops to 9:16 and scales to 1080x1920.

usage: python tools/split_takes.py [--landscape] <take.mp4> <out_dir> ID1 ID2 ...
       (IDs in the order they were run)
  default      portrait: camera rolled 90 deg (D.ORIENT = "portrait") -> 1080x1920
  --landscape  camera not rolled (D.ORIENT = "landscape")              -> 1920x1080 (centre 16:9 crop)
Writes <out_dir>/<ID>.mp4 and <out_dir>/_sheet_<first>.jpg
"""
import json
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image

FPS = 30


def probe(path):
    out = subprocess.check_output(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
                                   "stream=width,height", "-of", "json", str(path)])
    s = json.loads(out)["streams"][0]
    return s["width"], s["height"]


def frame_means(path):
    w, h = 48, 20
    cmd = ["ffmpeg", "-v", "error", "-i", str(path), "-map", "0:v:0", "-vf", f"fps={FPS},scale={w}:{h}", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    raw = subprocess.check_output(cmd)
    a = np.frombuffer(raw, np.uint8).reshape(-1, h, w, 3).astype(np.float32)
    return a.mean(axis=(1, 2))


def runs(mask):
    out, start = [], None
    for i, m in enumerate(mask):
        if m and start is None:
            start = i
        if not m and start is not None:
            out.append((start, i))
            start = None
    if start is not None:
        out.append((start, len(mask)))
    return out


def main():
    args = sys.argv[1:]
    land = "--landscape" in args
    args = [a for a in args if a != "--landscape"]
    take, out_dir, ids = Path(args[0]), Path(args[1]), args[2:]
    out_dir.mkdir(parents=True, exist_ok=True)
    m = frame_means(take)
    r, g, b = m[:, 0], m[:, 1], m[:, 2]
    mag = runs((r > 180) & (g < 80) & (b > 180))
    grn = runs((g > 180) & (r < 80) & (b < 80))
    ends = [s for s, _ in mag[1:]] + ([grn[0][0]] if grn else [len(m)])
    print(f"markers: {len(mag)} magenta, {len(grn)} green; shots asked: {len(ids)}")
    if len(mag) < len(ids):
        print("WARNING: fewer markers than shots")
    W, H = probe(take)
    # rotated frame is H wide, W tall; crop 9:16 from centre
    cw = H - (H % 2)
    ch = int(round(cw * 16 / 9)) // 2 * 2
    ch = min(ch, W)
    info = {}
    sheet = []
    for i, sid in enumerate(ids):
        if i >= len(mag):
            break
        s = mag[i][1] + 1  # skip one frame after marker (fade)
        e = ends[i] - 1 if i < len(ends) else len(m)
        t0, dur = s / FPS, (e - s) / FPS
        dst = out_dir / f"{sid}.mp4"
        if land:
            lh = H - (H % 2)
            lw = min(W, int(round(lh * 16 / 9)) // 2 * 2)
            vf = f"fps={FPS},crop={lw}:{lh}:(iw-{lw})/2:(ih-{lh})/2,scale=1920:1080:flags=lanczos,unsharp=5:5:0.6"
        else:
            vf = f"fps={FPS},transpose=2,crop={cw}:{ch}:(iw-{cw})/2:(ih-{ch})/2,scale=1080:1920:flags=lanczos,unsharp=5:5:0.6"
        subprocess.check_call(["ffmpeg", "-v", "error", "-y", "-ss", f"{t0:.3f}", "-i", str(take), "-map", "0:v:0", "-t", f"{dur:.3f}", "-vf", vf,
                               "-an", "-c:v", "libx264", "-preset", "fast", "-crf", "14", "-pix_fmt", "yuv420p", str(dst)])
        info[sid] = round(dur, 3)
        for frac in (0.1, 0.5, 0.9):
            fr = subprocess.check_output(["ffmpeg", "-v", "error", "-ss", f"{dur * frac:.3f}", "-i", str(dst), "-frames:v", "1",
                                          "-vf", "scale=216:384" if not land else "scale=384:216", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"])
            tw, th = (216, 384) if not land else (384, 216)
            if len(fr) == tw * th * 3:
                sheet.append((sid, np.frombuffer(fr, np.uint8).reshape(th, tw, 3)))
        print(sid, f"{dur:.2f}s")
    if sheet:
        cols = 9 if not land else 6
        th, tw = sheet[0][1].shape[:2]
        rows = (len(sheet) + cols - 1) // cols
        img = Image.new("RGB", (cols * tw, rows * th), (0, 0, 0))
        for k, (_, a) in enumerate(sheet):
            img.paste(Image.fromarray(a), ((k % cols) * tw, (k // cols) * th))
        img.save(out_dir / f"_sheet_{ids[0]}.jpg", quality=85)
    old = {}
    jf = out_dir / "durations.json"
    if jf.exists():
        old = json.loads(jf.read_text())
    old.update(info)
    jf.write_text(json.dumps(old, indent=1))


if __name__ == "__main__":
    main()
