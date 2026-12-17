# 03: Storyboarding (detailed, then short, then approval)

The storyboard is the contract. **Nothing gets built until you approve it.** The AI writes two versions:

1. **DETAILED:** every shot, for the AI and for you to check.
2. **SHORT:** about 10 lines, for you to read in 20 seconds.

## 1. Detailed storyboard: one row per shot

| Column | What to write | Example |
|---|---|---|
| T | Start time | 0:05 |
| Line | Narration line ID + text | R03 "He was taller than anyone in the room." |
| Shot | Shot ID (S + number, a letter for inserts) | S03, S03b |
| Location | A set from the world list | Ballroom |
| Who / action | Characters and exactly what their bodies do | Guest walks 3 steps toward camera, stops, head tilts |
| Face | Expression preset | stern → shock |
| Camera | Type + move + lens | Low-angle MS, slow push-in, FOV 40→32 |
| Look | `D.look` preset + practical lights | ballroom, candles flicker |
| VFX | Particles, blood, fog, flashes | Red droplets on the mask, slow fog |
| SFX @ word | Sound and the word it hits | glass shatter @ "dropped" |
| Music / bed | What plays underneath, and on/off | waltz OFF @ "died" |
| Caption emphasis | Words to make bigger | taller, burial |
| Dur | Seconds | 2.4 |

### Camera vocabulary (use these words)

| Kind | Terms |
|---|---|
| **Sizes** | ECU (eyes or one object), CU (face), MCU (chest up), MS (waist up), WS (full body + room), EWS (location) |
| **Angles** | eye-level (neutral), low angle (power, threat), high angle (weak, trapped), Dutch tilt (wrong, uneasy), over-the-shoulder (OTS), POV |
| **Moves** | push-in (rising tension), pull-out (reveal, loneliness), orbit (importance), track (follow a walk), crane up or down, whip (fast transition), handheld (panic), locked off (dread, used rarely) |
| **Lens** | FOV 25–35 is tight and cinematic (faces). 50–60 is normal. 70+ is wide (rooms). |

### Shot logic rules (the "does it make sense?" check)

1. **Show what's said.** For "she screamed", show her face screaming, not the room.
2. **Eyelines:** if A looks left at B, the next shot of B has B looking right.
3. **The 180° rule:** keep the camera on one side of the line between two characters in a scene.
4. **New info every shot:** never cut to an image that tells us nothing new.
5. **Never the back of a head** unless it's an OTS or a deliberate "who is behind them" shot.
6. **Establish before detail:** a wide of a new place, then the close-ups.
7. **Reaction shots** after every big event. The audience feels what the face feels.

## 2. Short storyboard (what you read)

```
0:00  HOOK   — Masked stranger, extreme close-up. "The gates were welded shut. So who was guest 1001?"
0:05  WHO    — Low angle: tall figure in burial clothes, corpse mask, red spatter.
0:14  SHOCK  — Music dies, glass shatters, every face turns.
0:20  RAGE   — Prince: "Who dares? Rip off that mask!" Nobody moves.
0:32  WALK   — Stranger walks past the prince, room to room; candles die as he passes.
0:44  SPREAD — A guest who touched his robe coughs blood.
0:53  CLOCK  — He stops in the black room by the clock. The servant hides behind it.
0:58  CLIFF  — Prince draws a dagger, goes in alone. "I saw everything." → PART 3
```

## 3. Build list (comes with the storyboard)

| List | What goes in it |
|---|---|
| **Sets** | Each location: new or reused, size, and coordinates (≥300 studs apart) |
| **Characters** | Name, look (colours, clothes, accessories), role, how many extras |
| **Props** | Dagger, mask, goblets… |
| **Sounds** | Each SFX: whether it's in `sfx_lib`, or a search term for the Creator Store |
| **Risk shots** | Hard shots (crowds, liquids, faces) and a fallback idea for each |

## 4. Retention check

Copy the checklist from 02_Story_Engine §E and tick every box. Fix what fails before asking for approval.

## 5. ⛔ Approval

Ask: **"Approve this storyboard? (yes / changes)"**. Wait. Only after "yes", write `lines.json` and start building.

Template: `templates/03_storyboard.md`.
