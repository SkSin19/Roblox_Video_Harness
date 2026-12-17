# 00: Start Here (overview and workflow)

## What this harness makes

Story videos with blocky characters that move, emote and get hurt. The camera always moves, real sound effects land on exact words, and a cloned voice performs with emotion and pauses. Bold captions pop in word by word.

Every project makes:

- **Short / Reel (the default, always):** 1080×1920, 30–90 s. This is `final.mp4`.

Only if you ask for it:

- **YouTube video:** 1920×1080, the same story or a longer one. This is `final_16x9.mp4` (see 14).

## Who does what

| Step | You | AI |
|---|---|---|
| Idea | One line ("lighthouse horror, 3 parts") | 3 scored pitches |
| ⛔ Gate 1 | Pick or change a pitch | — |
| Storyboard | Read the short version, skim the detailed one | Writes both |
| ⛔ Gate 2 | Say "yes" or give changes | — |
| Production | Keep Studio open. Save at the end. | Voice, world, shots, recording, SFX, edit |
| Review | Watch final.mp4 and give notes | Fixes the notes |
| Upload | Upload with the given title, description and tags | — |

## The order (each step has a guidebook)

| # | Step | Guidebook | Output in `projects/<slug>/` |
|---|---|---|---|
| 1 | Story pitch and scoring | 02_Story_Engine | `02_story.md` |
| 2 | Storyboard, detailed then short | 03_Storyboarding | `03_storyboard.md`, `shotlist.md` |
| 3 | Voice lines | 04_Script_and_Voice | `lines.json` → `voice/*.wav`, `voice/timings.json` |
| 4 | Sets and characters | 05_World_Building | the Studio place (saved) |
| 5 | Shot code (motion and camera) | 06_Animation_and_Camera, 07_VFX_and_Blood | `shots/*.lua` |
| 6 | Record | 08_Recording_Shots | `takes/*.mp4` (plus `takes_16x9/*.mp4` only when 16:9 was asked for) |
| 7 | Sound | 09_Sound_Design | `sfx/*.wav` |
| 8 | Edit | 10_Captions_and_Edit | `plan.json` → `out/final.mp4` |
| 9 | QA and upload | 11_QA_and_Upload | title, description, tags |

The rest:

- **01_Setup:** a one-time install.
- **12_Troubleshooting:** every known error and its fix.
- **13_Genre_Presets:** the settings bundles for horror, comedy, mystery, sci-fi, drama and fairy tale.
- **14_Long_Video_16x9:** the horizontal YouTube version and longer videos. Use it only when asked.

## How long it takes (60 s Short)

| Step | Time |
|---|---|
| Story and storyboard | 10–20 min (mostly your reading) |
| Voice | ~12 min of generation for 35 lines |
| World and cast | 20–60 min. New locations take longer. Reusing sets is fast. |
| Shots and recording | 1–2 hours for 30–40 shots |
| Edit | ~5 min per render |

## Golden rules (learned the hard way on *The Seventh Room*)

1. **Every shot answers "what is the viewer looking at, and why now?"** If the narration says "he went pale", show his face going pale, not a wide hallway.
2. **Something moves in every frame:** a character, the camera, or particles. Static frames lose viewers.
3. **Sound lands on words.** A slam lands on "shut", not somewhere near it.
4. **A pause comes before a reveal, never after.**
5. **Record in batches of 20 s or less,** or the frame rate drops.
6. **Persist your Studio changes.** Play-mode changes vanish when play stops (see 08).
7. **Save the place** (File > Save As) at the end of every session.
