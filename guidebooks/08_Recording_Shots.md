# 08: Recording Shots

## Steps (the AI does these through the Roblox MCP)

1. **Edit mode:** install the modules and shots:
   ```
   python tools/studio_install.py <slug>
   ```
   Then run each file in `roblox/_install/` with `execute_luau` (Edit).
2. **Start Play:** `start_stop_play` (is_start=true).
3. **Boot the director (Client):** run the contents of `roblox/core/Boot.lua`. It answers `Director ready: N shots`.
4. **Only if a 16:9 YouTube version was asked for**, record a second pass after running (Client):
   ```lua
   _G.D.ORIENT = "landscape"
   ```
5. **Record one batch:**
   1. `video_capture` start (Client).
   2. ```lua
      return _G.go({{"S01", 2.8}, {"S02", 2.2}, {"S03", 3.0}})
      ```
   3. `video_capture` stop.

   **A batch is 20 s or less in total.** Each shot's length is its storyboard length + 0.4 s.
6. **Split:**
   ```
   sh tools/take.sh projects/<slug>/takes S01 S02 S03
   ```
   For landscape (only when asked):
   ```
   sh tools/take.sh --landscape projects/<slug>/takes_16x9 S01 S02 S03
   ```
7. **Look at the contact sheet** `takes/_sheet_S01.jpg`. It has 3 frames per shot. Check each one against the sense checks in 06 §5.
8. **Fix and re-record** only the bad shots.

## How the markers work

- Before each shot, the screen goes magenta for a few frames while the shot sets up.
- After the last shot, it goes green.
- `split_takes.py` finds those colours, cuts each shot, rotates portrait clips, crops, scales and writes `takes/<ID>.mp4` plus `takes/durations.json`.

## Fixing shots live (fast loop)

During Play you can patch a shot module without stopping:

```lua
_G.patch("Shots_A", {{"FOV 45", "FOV 38"}})  -- find-and-replace in the module source
_G.reload()                                 -- reload all shot modules
return _G.go({{"S03", 3.0}})
```

**Persist the patches.** Play-mode edits vanish when Play stops.

1. Before stopping, run `return _G.patchesJSON()` (Client) and save the output.
2. Stop Play.
3. Replay the same patches in **Edit** on the same modules. The AI does this.
4. Also copy the final shot code into `projects/<slug>/shots/`, so the project files stay the source of truth.

## Quality checks after every batch

- `take.sh` prints `capture Xs, N frames = F fps`. **If F is below 24, re-record**: the motion will look choppy. Causes:
  - The batch was too long.
  - Studio was not the visible window.
  - Another heavy app was using the GPU.
- Each shot's clip must be at least its storyboard length. The editor slows a short clip down to 0.55× at most, then freezes the last frame. A freeze is visible, so avoid it.

## Recording real game sound (for SFX)

See 09 §3. `video_capture` records the game audio too.
