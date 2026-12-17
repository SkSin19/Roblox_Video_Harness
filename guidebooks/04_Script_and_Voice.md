# 04: Script and Voice (natural spoken English, pauses, emphasis)

## 1. Write for the ear, not the page

- Short sentences: 4–12 words.
- Use contractions: "didn't", "he'd", "that's".
- Open with concrete nouns and verbs: "He welded the gates shut", not "The gates were subsequently sealed".
- One idea per line. If you'd breathe, start a new line.
- **The pause trick:** a pause is a *new line* in `lines.json`. Split right before the reveal word:
  - `"And underneath…"` (pause 0.9) `"Nothing."`
- Lists: say them fast with tiny pauses, as one line per 2–3 items, or split for drama.
- End lines on the strongest word: "It came **anyway**", not "Anyway, it came".

## 2. Emphasis (natural stress)

People stress **the new or contrasting word**, not every big word.

- "They locked a **thousand** people inside… to keep **death** out." Then "It came **anyway**."
- In `plan.json`, put those words in the line's `"emph"` list. The caption makes them bigger, and coloured if `caption.emph_color` is set.
- For the voice: put the stressed word late in its own short line, raise `ex` a little, and slow it with `tempo` 0.85–0.92.

## 3. lines.json

```json
{"ref": "voices/michael_ref.wav", "ex": 0.55, "cfg": 0.45, "temp": 0.75, "takes": 1,
 "lines": [
  {"id": "R01a", "text": "They locked a thousand people inside a castle,", "ex": 0.5, "cfg": 0.45, "takes": 2},
  {"id": "R01b", "text": "to keep death out.", "ex": 0.6, "cfg": 0.35, "tempo": 0.92},
  {"id": "R02", "text": "It came anyway.", "ex": 0.8, "cfg": 0.25, "tempo": 0.78, "takes": 2}
 ]}
```

The `ref` path is relative to the harness root.

## 4. Emotion settings table (Chatterbox)

| Feeling | ex | cfg | temp | tempo | Notes |
|---|---|---|---|---|---|
| Calm narration | 0.45–0.55 | 0.45–0.5 | 0.75 | 1.0 | Default |
| Ominous / slow dread | 0.6–0.7 | 0.3–0.35 | 0.7 | 0.85–0.9 | Lower cfg means slower and heavier |
| Whispered secret | 0.4 | 0.4 | 0.7 | 0.9 | Add `"fx": "whisper"` in plan.json |
| Shock / reveal | 0.8–0.9 | 0.25 | 0.8 | 0.78–0.85 | Short line, `takes` 2–3 |
| Angry shout (a character quote) | 0.9–1.0 | 0.3 | 0.85 | 1.0 | Keep under 6 words |
| Fast list | 0.5 | 0.55 | 0.75 | 1.08 | |
| Sad / tender | 0.55 | 0.35 | 0.7 | 0.88 | |
| Comedy deadpan | 0.35 | 0.5 | 0.7 | 1.0 | Flat delivery sells jokes |
| Comedy hype | 0.85 | 0.45 | 0.85 | 1.05 | |

`takes` makes several versions and keeps the one whose transcript best matches the text. Use 2–3 on important lines.

## 5. Generate

```
D:/1AFullStackProj/cb-venv/Scripts/python tools/voice_chatterbox.py projects/<slug>/lines.json projects/<slug>/voice
```

- To redo some lines, add their IDs at the end: `... voice R07 R13`.
- It writes `voice/<id>.wav` and `voice/timings.json` (word start and end times from faster-whisper).
- Expect about 20 s per line on a GPU.

## 6. Check every line

- Read the printed transcript next to the script. Redo a line if:
  - a word is wrong or repeated, or
  - its timing looks stretched (one word longer than 1.5 s).
- A fix that worked: raise `takes` to 3 and change `ex` by ±0.1.

## 7. Voice fx (applied in the edit, set in plan.json)

| fx | Use for |
|---|---|
| `narrator` | The default. Warm, slight room, compressed. |
| `dry` | Clean, close. Good for comedy or YouTube talk. |
| `radio` | Phone, radio, walkie-talkie. |
| `whisper` | Breathy, secretive. |
| `demon` | Pitched down, with echo: monsters, possessed voices. |
| `cave` | Big echo: tunnels, dreams, flashbacks. |

Set `"voice_fx"` for the whole video, or `"fx"` on a single line in plan.json.

## 8. Character voices

- Put a reference wav per character in `voices/`, for example `voices/prince_ref.wav`.
- Give those lines a `"ref"` override in lines.json, for example `{"id":"R08","text":"Who dares?","ref":"voices/prince_ref.wav","ex":0.95}`.
- Keep character quotes short. The narrator carries the story.

## 9. The high-pitch narrator ("high pitch voice")

When the user asks for **"a high pitch voice"**, always use this one, and nothing else.

- **What it is:** a Chatterbox clone of `voices/adam_high_ref.wav`. That reference is Kokoro `am_adam` at speed 1.1, pitched up 4 semitones, tempo 1.06.
- **History:** the user picked the `03_am_adam_HIGH` timbre on 2026-12-17. Then, in an A/B test the same day, they chose the Chatterbox clone over raw Kokoro, because raw Kokoro is flat and its stress lands wrong.
- **Settings:** `"ref": "voices/adam_high_ref.wav", "ex": 0.6, "cfg": 0.5, "temp": 0.8, "takes": 2`.
- **Write whole natural sentences, one per line.** Don't split a sentence into fragments, and don't add commas English wouldn't use. Chatterbox places the stress itself when it gets the full sentence.
- **Characters:** give each character's lines their own `"ref"`. Refs made from Kokoro voices sound synthetic, so a real human clip of 10–20 s per character is much better.
- **Rebuilding the ref:** if it's lost, `voice_kokoro.py` with `"preset": "high"` makes the timbre again. That preset is the Kokoro-only fallback.

```
D:/1AFullStackProj/cb-venv/Scripts/python tools/voice_chatterbox.py projects/<slug>/lines.json projects/<slug>/voice
```
