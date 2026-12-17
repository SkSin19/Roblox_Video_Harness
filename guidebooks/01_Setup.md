# 01: One-Time Setup

Everything installs on **D:** (C: is small). The paths below are the ones already used on this PC.

## 1. Roblox Studio and the MCP (lets the AI control Studio)

1. Install Roblox Studio and sign in.
2. Studio > **Assistant** (or Plugins) > turn on **MCP server**. Claude Code connects through `.mcp.json` in the project. It's already set up here; see the memory note "Roblox Studio MCP setup".
3. Open a place:
   - New: File > New > Baseplate.
   - Or the saved story place.
4. Set these once per place (the AI can do it with `execute_luau` in Edit):

   | Setting | Value |
   |---|---|
   | `workspace.StreamingEnabled` | false |
   | `Players.CharacterAutoLoads` | false (no player avatar in your shots) |
   | Lighting | Technology = Future, LightingStyle = Realistic |

5. **File > Save As** a `.rbxl` file, for example `D:\1AFullStackProj\Youtube_AI\places\my-story.rbxl`.

## 2. Python tools

- Python 3.11 or newer on PATH, with:
  ```
  pip install numpy scipy pillow
  ```
- **ffmpeg** and **ffprobe** on PATH. Check with:
  ```
  ffmpeg -version
  ```

## 3. Voice: Chatterbox (emotional voice cloning) in `D:/1AFullStackProj/cb-venv`

Already installed here. To recreate it:

```
py -3.11 -m venv D:/1AFullStackProj/cb-venv
D:/1AFullStackProj/cb-venv/Scripts/pip install chatterbox-tts==0.1.7 faster-whisper soundfile
setx HF_HOME D:/1AFullStackProj/hf_cache
```

- The first run downloads the models (about 3 GB) into `D:/1AFullStackProj/hf_cache`.
- An NVIDIA GPU makes it about 5× faster. A CPU works, just slower.
- Reference voices go in `voices/`. They should be 10–20 s of clean speech, wav. The default is `voices/michael_ref.wav`.

**Fallback voice (Kokoro):** faster but flatter. See the docstring in `tools/voice_kokoro.py`.

## 4. Fonts

Captions use **Arial Black** (`C:/Windows/Fonts/ariblk.ttf`). Titles use Georgia. You can change either in `plan.json` → `caption.font`.

## 5. Check everything works

```
python tools/new_project.py test-setup "Test"
python tools/studio_install.py
```

Then ask the AI: *"Install the harness modules into Studio and run the Boot check."* It should answer `Director ready: N shots`.

## Using ChatGPT or another account

ChatGPT can't control Studio. With it, you get the story, storyboard, `lines.json`, `plan.json` and shot Luau code as text.

To install shot code into Studio by hand:

1. Paste each `roblox/_install/*.luau` file into Studio's **Command Bar** (View > Command Bar), then press Enter.
2. Play the game (F5).
3. Record with the Studio video recorder. It's the record button in the top bar.
4. Run the Python tools yourself.
