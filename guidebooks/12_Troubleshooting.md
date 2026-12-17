# 12: Troubleshooting (every problem we hit, and the fix)

| Problem | Cause | Fix |
|---|---|---|
| Choppy video. `take.sh` says fewer than 24 fps. | The batch was too long, the Studio window was hidden or not focused, or the GPU was busy (on 2026-12-15 even 10 s batches came out at 10 fps while Studio sat behind other windows) | Bring Studio to the front and keep it visible, close heavy apps (also: don't record while voice generation runs), and use batches of 20 s or less. Re-record. If you bring Studio forward by launching it, Studio may open an extra "Welcome" home window over the game view: minimise that window (2026-12-16: 9.7 fps → 25 fps). |
| "0 magenta markers" | The capture has an extra thumbnail video stream | Already fixed: the tools use `-map 0:v:0`. Make sure you're on the harness version. |
| Fewer markers than shots | A shot errored during setup | `_G.go` returns `ERROR ...`. Fix that shot and re-record the batch. |
| A character shows the back of their head | The camera is on the wrong side, or the head yaw sign is wrong | Move the camera to the face side. Try head yaw with the opposite sign (06 §5). |
| A character stares the wrong way | The yaw is measured from −z | yaw = `math.deg(math.atan2(-dir.X, -dir.Z))` for a direction vector. |
| Blood looks pink | Bright red plus the lighting | Color (58,0,2), Material Plastic. Lower the room's exposure. |
| A face is washed out | Too much light or exposure | Lower `exp` in `D.look`, or set `Lighting.ExposureCompensation` lower for that shot. |
| A prop is upside down | Orientation | Multiply its CFrame by `CFrame.Angles(0,0,math.pi)`. |
| Another location shows in the background | Sets are too close together | `D.only({"ThisSet"})` in the shot setup, or move sets 300+ studs apart. |
| "Edit datamodel not available" | Studio is in Play mode | Stop Play first (`start_stop_play` false). |
| Changes are gone after Play stops | Play-mode edits aren't saved | Persist the patches into Edit (08). Save the place. |
| Output over ~100 KB gets cut off in a Studio read | MCP result size limit | Read modules in 2 parts. |
| Luau HTTP refused | Assistant HTTP permission not configured | Don't work around it. Paste the code with `execute_luau` (studio_install.py does this). |
| Edit crash: "box offset can't be negative" | A shake pushed the crop outside the frame | Already fixed (zoom of at least 1.05 and a clamped box). |
| A voice line repeats a phrase | A Chatterbox sampling glitch | Redo it with `takes` 3 and ex ±0.1. |
| A caption word is wrong ("1 000") | Whisper spelled it differently | Keep the script and transcript word counts equal, and the editor uses the script spelling. Otherwise, rewrite the line ("one thousand"). |
| A shot freezes at its end | The clip is shorter than the line time | Re-record it longer, or split the line across two shots. |
| A sound is "not in sfx_lib" | Wrong name | The name must match a wav file in `projects/<slug>/sfx/` or `sfx_lib/`, or a synth name (whoosh, riser, heart, stinger, pop, ding). |
| Too quiet or too loud | — | Already normalised to −14 LUFS. Change the relative levels with `sfx_gain`, `beds` and `layers`. |
