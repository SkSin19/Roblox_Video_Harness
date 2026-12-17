# Roblox_Harness

A kit for making story videos with blocky Roblox-style characters. **By default it makes vertical Shorts/Reels (1080×1920).** A horizontal YouTube version (1920×1080) is made only when you ask for it. It works in any genre: horror, comedy, mystery, sci-fi, drama, fairy tale.

Any AI assistant can drive it, whether Claude or ChatGPT, on any account. You paste one prompt, and the assistant follows the steps and stops for your approval at each gate.

## Quick start (5 steps)

1. **One-time setup:** follow [guidebooks/01_Setup.md](guidebooks/01_Setup.md).
2. **Start a project:**
   ```
   python tools/new_project.py my-story "My Story Title"
   ```
3. **Open a new chat** with Claude (Claude Code with the Roblox Studio MCP is best) or ChatGPT. Paste the whole of [START_HERE_PROMPT.md](START_HERE_PROMPT.md), then add one line saying what you want, for example: *"A 60-second horror Short about a lighthouse keeper, Part 1 of 3."*
4. **Approve two things:**
   - The story pitch (hook, twist, ending).
   - The storyboard. You get it twice: in full detail, and as a short version.

   Nothing gets built before you say yes.
5. **The AI does the rest:** voice, Roblox world, characters, animated shots, recording, sound design, captions and the final edit. You watch `projects/<slug>/out/final.mp4` and upload it.

## The pipeline at a glance

```
IDEA ─► 02 Story Engine ─► 03 Storyboard (detailed + short) ─► ✅ YOU APPROVE
     ─► 04 Script & Voice (lines.json → voice/*.wav + word timings)
     ─► 05 World (SetKit sets, CastKit characters)  ─► 06 Shots (Director: motion + camera)
     ─► 07 VFX ─► 08 Record (video_capture → takes/*.mp4)
     ─► 09 Sound (real Roblox SFX + beds) ─► 10 Edit (plan.json → captions, grade, mix)
     ─► 11 QA ─► final.mp4 (9:16 Short/Reel)   [+ final_16x9.mp4 only if you asked for YouTube 16:9]
```

## Folder map

| Folder | What's in it |
|---|---|
| `START_HERE_PROMPT.md` | The master prompt. Paste it into any AI chat to start. |
| `guidebooks/` | The manual. Read in order: 00 → 14. |
| `templates/` | Blank brief, story, storyboard, shotlist, lines.json, plan.json and shot module. `new_project.py` copies these. |
| `tools/` | Python and shell tools (table below). |
| `roblox/core/` | Luau modules that go into Studio: Director (motion, camera, VFX, lighting), Rig, CastKit (characters), SetKit (sets), Boot (loader), SfxRecorder. |
| `roblox/examples/` | Real shot modules from *The Seventh Room*: gate, clock/plague village, ballroom. Copy from these. |
| `roblox/_install/` | Paste-ready installers made by `tools/studio_install.py`. |
| `sfx_lib/` | Real recorded sound effects (wav) that every project can use. `catalog.json` lists asset IDs and search tips. |
| `voices/` | Reference voices for cloning. `michael_ref.wav` is the default narrator. |
| `examples/the-seventh-room/` | A complete finished project (script, lines, plan) to copy from. |
| `projects/<slug>/` | Your videos. There is one folder per video and nothing is shared between them. |

## Tools

| Command (run from the harness folder) | What it does |
|---|---|
| `python tools/new_project.py <slug> "Title"` | Creates a project folder from the templates (9:16 only). Add `--youtube` only if you want a 16:9 version too. |
| `D:/1AFullStackProj/cb-venv/Scripts/python tools/voice_chatterbox.py projects/<slug>/lines.json projects/<slug>/voice` | Generates the emotional cloned voice and word timings. Add line IDs at the end to redo only those lines. |
| `python tools/voice_kokoro.py ...` | Fallback voice (faster, less emotional). |
| `python tools/studio_install.py [slug]` | Makes the paste-ready Luau that installs the modules and shots into Studio. |
| `sh tools/take.sh projects/<slug>/takes S01 S02 ...` | Splits the latest Studio recording into one clip per shot (vertical). |
| `sh tools/take.sh --landscape projects/<slug>/takes_16x9 S01 ...` | The same, for the horizontal YouTube version (only when asked). |
| `python tools/sfx_cut.py projects/<slug>/sfx name1 name2 ...` | Cuts recorded Roblox sound effects into wav files. |
| `python tools/edit_reel.py projects/<slug>` | Builds the Short: voice fx, captions, grade, SFX, music, loudness → `out/final.mp4`. |
| `python tools/edit_reel.py projects/<slug> plan_16x9.json` | Builds the YouTube version → `out/final_16x9.mp4` (only when asked). |
| `python tools/check_reel.py projects/<slug>/out/final.mp4` | QA check: length, loudness, black or frozen frames, contact sheet. |
| `python tools/make_patch.py old.lua new.lua` | Makes small text patches for Studio modules, so you don't re-paste whole files. |
| `python tools/clothes.py` | Helps make shirt and pants images for characters. |

## Rules that never change

- **Original stories only,** or public-domain retellings, credited. No copyrighted characters, game names, logos or music.
- **You approve the story and the storyboard** before any production work.
- **Save the Roblox place** (File > Save As) after each work session.
