# 09: Sound Design

**No generic sounds.** Every effect is a real recording (from the Roblox Creator Store or `sfx_lib/`) chosen for that exact action, and timed to the word.

## 1. Layers (bottom to top)

| Layer | What | Level | Set in plan.json |
|---|---|---|---|
| Bed | A constant mood: drone, eerie tone, wind (exteriors), room tone | Quiet: 0.05–0.25 | `"beds": {"eerie":0.22, "drone":0.05, "wind":0.08}` |
| Layers | Loops that switch on and off with the story: crowd walla, music, rain, fire crackle | 0.1–0.2 (dips under the voice with everything else) | `"layers": {"walla":0.16, "music":0.15}`, then per line `"layer": [["walla","on","word",0]]` <br>`["beds","off","stopped",0]` cuts every bed to dead silence (a stopped clock, a held breath); `"on"` brings them back. |
| Tick | A clock tick under tense lines | Auto | `"tick": true` on a line |
| SFX | The events: slams, falls, bells, steps | Loud, on the word | `"sfx": [["slam","shut",-0.05,1.0]]` |
| Synth hits | whoosh, riser, heart, stinger, pop, ding | Used when no real file has that name | Same as sfx |
| Voice | Always on top and never turned down. Music, beds and SFX dip a little under it automatically (see below). | — | — |

### Ducking (automatic)

**The voice is never turned down.** Everything else steps aside for it, in two stages:

1. **Gentle dip.** While the narrator is talking, all music, beds (eerie, drone, wind, ticking) and SFX drop by `under_voice_db` (4 dB). They fade down in 0.15 s and come back up in 0.5 s once the line ends. This is a small dip: the atmosphere stays, but the words sit on top. Between lines everything plays at full level.
2. **Loud-hit dip.** On top of that, the editor checks every SFX hit against the voice in the speech band (200–4000 Hz, the part of a sound that covers words; deep booms and heartbeats count less). A hit that is still more than `fx_over_voice_db` louder than the voice (a stinger on a word, glass, a riser) **fades down further, just before the loud moment, and back up after the words**. A hit in a pause keeps its full punch.

| Setting | Default | Meaning |
|---|---|---|
| `under_voice_db` | 4 | Gentle dip for music, beds and SFX while the voice talks. 3 = barely there, 6 = clearly voice-first, 0 = off |
| `under_attack` / `under_release` | 0.15 s / 0.5 s | How fast the gentle dip fades in and back out |
| `fx_over_voice_db` | 6 | How much louder than the voice an SFX may be while someone talks |
| `max_cut_db` | 12 | The deepest dip allowed |
| `attack` | 0.08 s | How fast it fades down (smooth, no click) |
| `release` | 0.45 s | How slowly it comes back up |
| `lookahead` | 0.06 s | It starts dipping this much before the loud hit |

Set them in plan.json: `"duck": {"under_voice_db": 6}` for a clearly voice-first mix. Turn all ducking off with `"duck": false`. The edit log prints the gentle dip (`under-voice duck: -4.0 dB …`), every loud-hit dip (`duck 12.34s -7.5 dB`), and `voice above music/beds/SFX while talking: X dB`. Aim for 0 dB or more; if it's below −2 dB, raise `under_voice_db` or lower the beds. For a quick check without rendering video: `python tools/edit_reel.py projects/<slug> --audio-only --duck-stats` (about 20 s; writes out/mix.wav). **Want a hit at full power? Put it in a pause, not on top of a word.**

The final mix is loudness-normalised to **−14 LUFS** (YouTube and Instagram target).

## 2. Timing rules

- **Impacts land on, or a hair before, the word** that names them. Use an offset of −0.05 to −0.1 s: `["slam", "shut", -0.08, 1.0]`.
- **Steps** start at the line's start (`0`) and run under it.
- **Risers** end on the reveal word: put them 2.4 s before it, `["riser", "nothing", -2.4, 1]`.
- **Silence before a reveal:** switch the music and walla `"off"` on the word before. The tick bed can carry the silence.
- **The `"#2"` suffix** picks the second time a word appears: `"red#2"`.
- **Don't stack** more than 2 SFX within 0.3 s, or it turns to mush.

## 3. Getting real sounds from Roblox

1. **Search** (the AI): `search_asset` with type Audio and scope creator_store, for example "door slam", "glass shatter", "cough", "sword unsheathe". Prefer **ProSoundEffects** items. They're clean, real recordings.
2. **Record:**
   1. Copy `roblox/core/SfxRecorder.lua` and fill in `LIST = {{assetId, seconds, startAt}, ...}`.
   2. Start Play, then start `video_capture` (Client).
   3. Run the recorder (Client).
   4. Stop the capture. Keep each recording under 25 s.
3. **Cut:**
   ```
   python tools/sfx_cut.py projects/<slug>/sfx glass cough unsheathe
   ```
   The names go in the same order as the LIST.
4. **Listen** to the cut files. Trim or redo any that are wrong.
5. Sounds worth reusing go into `sfx_lib/`, with their IDs added to `sfx_lib/catalog.json`.

## 4. What's already in sfx_lib

`slam`, `fall`, `fall2`, `boom`, `gclock` (grandfather-clock chime), `bell`, `toll`, `weld`, `wagon`, `walla` (crowd), `steps`, `eerie`. Their asset IDs are in `sfx_lib/catalog.json`.

**Music:**
- Put a file named `music.wav` in `projects/<slug>/sfx/` to use your own (royalty-free only).
- Otherwise the editor makes a muffled minor music-box waltz.
- For comedy and upbeat genres, always provide a `music.wav`.

## 5. Common sound choices

| Moment | Use |
|---|---|
| Hook impact | `boom` or `slam` + `shake` |
| Door / gate | `slam` |
| Body falls | `fall` or `fall2` |
| Clock / time | `gclock`, `tick` |
| Bell / death toll | `toll`, `bell` |
| Crowd | `walla` layer |
| Jump scare | `stinger` + `flash` |
| Building tension | `riser` → cut to silence |
| Heartbeat (fear POV) | `heart` |
| Comedy beat | `pop`, `ding` |
