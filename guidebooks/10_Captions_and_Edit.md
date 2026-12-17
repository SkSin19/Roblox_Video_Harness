# 10: Captions and Edit (plan.json)

`python tools/edit_reel.py projects/<slug> [plan.json]` builds the whole video from three things:

- the voice files and their word timings,
- the recorded shot clips,
- `plan.json`.

## 1. plan.json, top-level settings

```json
{
 "format": "short",                      "short" = 1080x1920 from takes/   |  "video" = 1920x1080 from takes_16x9/
 "tag": "THE SEVENTH ROOM · PART 2",     small title at the top (or null)
 "end_title": ["PART 3", "THE SEVENTH ROOM"],   end card text (or null)
 "end_color": [226, 36, 30],
 "grade": "horror",                      neutral | horror | warm | cold | vibrant | noir | dream | any ffmpeg filter
 "vignette": 0.5, "grain": 4.5,          0 = off
 "hit_color": [120, 0, 0],               colour of the vignette after a flash
 "voice_fx": "narrator",                 narrator | dry | radio | whisper | demon | cave
 "caption": {"font": "C:/Windows/Fonts/ariblk.ttf", "size": 82, "color": [255,255,255],
             "stroke": 9, "stroke_color": [0,0,0], "y": 1290, "max_words": 3,
             "uppercase": true, "emph_scale": 1.22, "emph_color": null, "pop": 0.1},
 "beds":   {"eerie": 0.22, "drone": 0.05, "wind": 0.08},
 "layers": {"walla": 0.16, "music": 0.15},
 "sfx_gain": {"slam": 0.8},
 "exterior": ["S01", "S02"],             shots that get the wind bed
 "lines": [ ... ]
}
```

(The notes on the right are explanations only. Real JSON can't contain comments; see `templates/plan.json`.)

## 2. One entry per voice line

```json
{"id": "R05", "shots": [["S05", null], ["S05b", "mask"], ["S06@0.8", "red"]],
 "pause": 0.4, "pause_shot": "S06",
 "emph": ["corpse", "red"],
 "fx": "whisper",
 "sfx": [["glass", "dropped", -0.05, 1.0], ["riser", "red", -2.4, 0.8]],
 "layer": [["music", "off", "died", 0]],
 "flash": "red", "shake": "dropped", "tick": true}
```

| Key | Meaning |
|---|---|
| `shots` | `[clip, word]`. The clip starts on that word; null means the line's start. `S06@0.8` means skip the first 0.8 s of the clip. |
| `pause` | Seconds of silence after the line. 0.08 is a breath, 0.4 a beat, 0.9 or more a held silence. |
| `pause_shot` | A clip shown during the pause. Otherwise the last shot keeps running. |
| `emph` | Words shown bigger, and in `emph_color` if it's set. |
| `fx` | Voice effect for this line only. |
| `sfx` | `[name, word | 0 | "end", offset seconds, gain]`. |
| `layer` | `[layerName, "on" | "off", word, offset]`. |
| `flash` / `shake` | The word they land on. |
| `tick` | Clock ticks under this line. |
| `end_card` | The end title starts at this line. Put it on the last line, which is said over the black card. |

## 3. Caption style

- **The default** is bold, white, all caps, with a black outline, up to 3 words at a time, and a word-by-word pop. This is the style the channel uses.
- A new caption group starts at every pause longer than 0.18 s. This keeps phrases natural.
- **Emphasis:** mark 1–2 words per line at most. Emphasis everywhere is emphasis nowhere.
- **Spelling:** the editor uses the script's spelling when the word counts match. Numbers and names come out right.
- **Position:** `y` 1290 sits in the lower-middle of a Short, clear of the UI. For 16:9, the default is y=850 and size 64.
- **Side safe zone (automatic):** no text crosses `safe_x` pixels from either side (140 on a Short, 160 on 16:9). Phones crop the edges, and the Shorts like/comment buttons sit on the right. The editor:
  - wraps a caption onto as many lines as it needs, measuring each word at its biggest (emphasis + pop),
  - shrinks the whole caption if a single word is still too wide,
  - shrinks the tag and the end-card titles until they fit.
  Change it with `"safe_x": 160` in plan.json if a platform crops more. Never fix a cut-off by shortening words by hand.

| Genre | Caption settings |
|---|---|
| Horror | white + `emph_color` null, or deep red `[220,30,30]` |
| Comedy | yellow `[255,230,0]`, `emph_scale` 1.35 |
| Mystery | white + cyan emphasis |
| Kids / fairy tale | white with a purple outline, font `C:/Windows/Fonts/comicbd.ttf` |

## 4. Build

```
python tools/edit_reel.py projects/<slug>                   # Short → out/final.mp4
python tools/edit_reel.py projects/<slug> plan_16x9.json    # only if asked: YouTube → out/final_16x9.mp4
```

The editor prints the shot timeline first. Check that no shot is longer than about 3.5 s, and that none is under 0.4 s unless it's a deliberate fast cut.

## 5. Grades

| Grade | Look |
|---|---|
| `neutral` | Light clean-up |
| `horror` | A little brighter, contrast, gamma 1.08. Roblox is dark, so this lifts the shadows. |
| `warm` | Golden, nostalgic |
| `cold` | Blue, lonely |
| `vibrant` | Comedy, kids, games |
| `noir` | Black and white, high contrast |
| `dream` | Soft and bright |

Grading happens on top of the in-game lighting from `D.look`. Get the look right in Studio first, then grade lightly.
