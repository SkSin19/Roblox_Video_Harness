# 13: Genre Presets

Each preset gives you a `D.look` (in-game lighting), a grade, voice settings, captions, sound and pacing. Mix them freely.

| Genre | D.look | grade | voice_fx / ex | caption | beds and layers | pacing |
|---|---|---|---|---|---|---|
| Horror | `horror`, `night` (or custom rooms) | horror | narrator, ex 0.55–0.8 | white, red emphasis optional | eerie 0.22, drone 0.05, wind on exteriors | Slow build, 2–3 s shots; fast cuts after the twist |
| Mystery | `mystery`, `night` | cold | narrator, ex 0.5 | white + cyan `[80,220,255]` | eerie 0.12, tick on clue lines | Steady. Linger on clues for 1 more second. |
| Comedy | `comedy`, `day` | vibrant | dry, ex 0.35 (deadpan) or 0.85 (hype). Hype narrator: the high-pitch voice, Chatterbox + `voices/adam_high_ref.wav` (see 04 §9) | yellow, emph_scale 1.35 | music.wav (upbeat) 0.18, no drone | Fast: 1–1.8 s shots. Punchline, then a 0.5 s pause, then the reaction shot. |
| Drama / sad | `sunset`, `day` | warm | narrator, ex 0.55, tempo 0.9 | white, no emphasis colour | music.wav (piano) 0.15 | Slower. Hold on faces. |
| Sci-fi | `scifi`, `night` | cold | narrator or radio | white + cyan | drone 0.1, custom hum | Medium. Big wide reveals. |
| Fairy tale / kids | `day`, `sunset` | vibrant or dream | narrator, ex 0.6 | white, purple stroke, comicbd font | music.wav (light) 0.15 | Medium, clear |
| Action | `day`, `sunset` | vibrant | narrator, ex 0.75 | white + orange emphasis | music.wav (drums) 0.2 | Very fast: 0.8–1.5 s shots, shake on hits |

## D.look presets in Director.lua

`day`, `sunset`, `night`, `horror`, `mystery`, `comedy`, `scifi`, plus *The Seventh Room*'s own: `gate`, `plague`, `ballroom`, room colours.

**Make your own:** add a line to `looks` in Director.lua:

```lua
mylook = {Brightness = 2, Ambient = C(80,80,90), Outdoor = C(100,100,110), exp = 0.2,
          atmo = {density, color, decay, haze}, sat = 0, con = 0.1, tint = C(255,255,255), clock = 14, sun = true},
```

| Field | Meaning |
|---|---|
| `exp` | Exposure. Higher is brighter. |
| `sat` / `con` | Colour correction: saturation and contrast. |
| `tint` | Colour cast. |
| `clock` | Time of day. |
| `sun = true` | Shows the sun in the sky. |

## Colour palettes for sets (keep 3 main colours per location)

| Mood | Palette |
|---|---|
| Dread | black, blood red, bone white |
| Cosy | warm brown, cream, amber light |
| Eerie | teal, grey-green, sickly yellow |
| Comedy | candy pink, sky blue, sunny yellow |
| Royal | deep purple, gold, crimson |
