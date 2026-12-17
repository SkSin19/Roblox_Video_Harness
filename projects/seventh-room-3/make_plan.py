"""Builds plan.json and shotlist.json for Part 3 from the voice timings.
Lines that share one recorded shot get "SHOT@offset" so the clip keeps running across them.
usage (harness root): python projects/seventh-room-3/make_plan.py
"""
import json
from pathlib import Path

P = Path(__file__).resolve().parent
tim = json.loads((P / "voice" / "timings.json").read_text())

# id, shot, pause, extra keys
L = [
    ("R01", "T01", 0.3, {"emph": ["death"], "sfx": [["steps", 0, 0, 0.5]], "tick": True}),
    ("R02", "T02", 0.4, {"emph": ["clock"], "sfx": [["heart", "clock", 0, 0.6]], "tick": True}),
    ("R03", "T03", 0.3, {"emph": ["dagger"], "sfx": [["shing", "dagger", -0.15, 0.9]], "tick": True}),
    ("R04a", "T04", 0.35, {"tick": True, "sfx": [["riser", "end", -0.2, 0.7]]}),
    ("R04b", "T04", 0.25, {"emph": ["turned"], "layer": [["beds", "off", "around", 0.2], ["beds", "on", "end", 0.5]]}),
    ("R05", "T05", 0.2, {"emph": ["screamed"], "sfx": [["stinger", "screamed", 0, 1.0]], "flash": "screamed"}),
    ("R06a", "T06", 0.15, {"emph": ["fell"], "sfx": [["clatter", "fell", 0.05, 1.0]]}),
    ("R06b", "T06b", 0.35, {"emph": ["he"], "sfx": [["fall", "he", 0, 1.0]], "shake": "he"}),
    ("R07", "T07", 0.45, {"emph": ["dead"]}),
    ("R08a", "T08", 0.1, {"emph": ["rushed"], "sfx": [["steps", 0, 0, 0.9]], "layer": [["walla", "on", 0, -0.2]]}),
    ("R08b", "T08", 0.2, {"emph": ["dozens"]}),
    ("R09a", "T09", 0.1, {"emph": ["grabbed"], "sfx": [["rip", "grabbed", 0.05, 0.9]]}),
    ("R09b", "T09b", 0.25, {"emph": ["mask"], "sfx": [["whoosh", "ripped", 0, 0.8], ["rip", "ripped", 0.05, 0.8]]}),
    ("R10a", "T10", 0.8, {"emph": ["underneath"], "layer": [["walla", "off", "underneath", 0]]}),
    ("R10b", "T10b", 0.45, {"emph": ["nothing"], "sfx": [["boom", "nothing", 0.1, 0.8]], "shake": "nothing"}),
    ("R11a", "T11", 0.1, {"emph": ["face", "body"]}),
    ("R11b", "T11", 0.35, {"emph": ["empty"]}),
    ("R12a", "T12", 0.2, {"emph": ["never"], "sfx": [["heart", 0, 0, 0.6]]}),
    ("R12b", "T12b", 0.5, {"emph": ["red", "death"], "sfx": [["toll", "death", 0, 1.0]], "flash": "death"}),
    ("R13", "T13", 0.3, {"emph": ["bleed"], "sfx": [["cough", "bleed", 0.1, 0.8]]}),
    ("R14a", "T14_6", 0.1, {"emph": ["violet"], "sfx": [["whoosh", 0, -0.1, 0.4], ["fall", "end", 0, 0.7]]}),
    ("R14b", "T14_5", 0.1, {"emph": ["white"], "sfx": [["whoosh", 0, -0.1, 0.4], ["fall2", "end", 0, 0.7]]}),
    ("R14c", "T14_4", 0.15, {"emph": ["orange"], "sfx": [["whoosh", 0, -0.1, 0.4], ["fall", "end", 0, 0.7]]}),
    ("R14d", "T14b", 0.4, {"emph": ["fell"], "sfx": [["boom", "fell", 0, 0.5]]}),
    ("R15a", "T15", 0.2, {"emph": ["music"]}),
    ("R15b", "T15", 0.3, {}),
    ("R15c", "T15", 0.4, {"emph": ["forever"]}),
    ("R16", "T16", 0.3, {"emph": ["out"], "sfx": [["candle", "one", 0.3, 0.6], ["candle", "candles", 0, 0.6], ["candle", "out", 0, 0.6]]}),
    ("R17a", "T17", 0.25, {"tick": True}),
    ("R17b", "T17b", 0.9, {"emph": ["stopped"], "sfx": [["gclock", "stopped", -0.25, 0.7]], "layer": [["beds", "off", "stopped", 0.05]]}),
    ("R18", "T18", 0.2, {"emph": ["dawn"], "layer": [["beds", "on", 0, -0.3]], "sfx": [["fall", "end", -0.6, 0.4]]}),
    ("R19a", "T19", 0.15, {"emph": ["only"], "sfx": [["steps", 0, 0, 0.5]]}),
    ("R19b", "T19", 0.6, {"emph": ["touched"]}),
    ("R20a", "T20", 0.25, {"emph": ["count"]}),
    ("R20b", "T20b", 0.7, {"emph": ["again"], "sfx": [["stinger", "again", 0, 1.0]], "flash": "again"}),
    ("R21", None, 1.6, {"end_card": True, "sfx": [["toll", 0, 0, 0.8]]}),
]


def slot(lid, pause):
    return tim[lid][-1]["end"] + 0.06 + pause


lines, rec = [], {}
off = {}
for lid, shot, pause, extra in L:
    d = slot(lid, pause)
    ln = {"id": lid, "pause": pause}
    if shot:
        o = off.get(shot, 0.0)
        ln["shots"] = [[shot if o == 0 else f"{shot}@{o:.2f}", None]]
        off[shot] = o + d
        rec[shot] = round(off[shot] + 0.2, 2)
    else:
        ln["shots"] = []
    ln.update(extra)
    lines.append(ln)

plan = {
    "format": "short",
    "tag": "THE SEVENTH ROOM · PART 3",
    "end_title": ["THE END", "THE SEVENTH ROOM"],
    "grade": "horror", "vignette": 0.55, "grain": 4.5, "voice_fx": "narrator",
    "caption": {"size": 82, "color": [255, 255, 255], "stroke": 9, "y": 1290, "max_words": 3, "uppercase": True, "emph_scale": 1.22, "emph_color": None},
    "beds": {"eerie": 0.2, "drone": 0.06, "wind": 0.08},
    "layers": {"walla": 0.18},
    "safe_x": 140,
    "duck": {"fx_over_voice_db": 6, "max_cut_db": 12, "attack": 0.08, "release": 0.45},
    "exterior": ["T18", "T19", "T20", "T20b"],
    "lines": lines,
}
(P / "plan.json").write_text(json.dumps(plan, indent=1, ensure_ascii=False), encoding="utf-8")
(P / "shotlist.json").write_text(json.dumps(rec, indent=1), encoding="utf-8")
print(json.dumps(rec))
print("total", round(sum(slot(l[0], l[2]) for l in L), 1), "s")
