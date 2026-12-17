# 14: YouTube 16:9 Video (and longer videos)

**Only when asked.** The default output of every project is the 9:16 Short/Reel. Follow this guide only when the user asks for a horizontal or YouTube version. Create the project with `python tools/new_project.py <slug> "Title" --youtube`, or add `plan_16x9.json` and `takes_16x9/` to an existing project.

## Same story, two formats

Record every shot twice: once in portrait (`takes/`) and once in landscape (`takes_16x9/`). The voice, the sound and almost all of plan.json are shared.

1. **Portrait batch:** `D.ORIENT = "portrait"` (the default), record, then split:
   ```
   sh tools/take.sh projects/<slug>/takes S01 ...
   ```
2. **Landscape batch:** `_G.D.ORIENT = "landscape"`, run the same batches, then split:
   ```
   sh tools/take.sh --landscape projects/<slug>/takes_16x9 S01 ...
   ```
3. `plan_16x9.json` is a copy of `plan.json` with `"format": "video"`. `new_project.py` makes it. After editing plan.json, copy it again and keep `"format": "video"`.
4. Build both:
   ```
   python tools/edit_reel.py projects/<slug>
   python tools/edit_reel.py projects/<slug> plan_16x9.json
   ```

## Framing for 16:9

- Landscape shows more to the left and right. **Dress the sides of the set** (props, extras) so it doesn't look empty.
- Two-shots work better in 16:9: put the characters on the left and right thirds.
- Use `D.LAND_FOV` (0.85 by default) to make landscape tighter or wider overall. Set `_G.D.LAND_FOV = 0.75` for tighter.
- Captions in 16:9 are smaller and lower (size 64, y 850) and fit up to 4 words.

## Longer YouTube videos (3–10 min)

- **Combine the parts** of a series into one video: put all the lines in one lines.json and use one plan with every part's lines in order. Remove the part end cards, and keep one final end card.
- Or **write long-form directly**, with chapters. Each chapter follows the 5-beat spine (02 §B), with a re-hook every 45–60 s.
- Record in batches of 20 s or less, as always. A 5-minute video is about 120 shots, so plan a full session.
- Add chapter titles with the `tag` field: make one plan per chapter, render each one, then join them:
  ```
  ffmpeg -f concat -safe 0 -i list.txt -c copy out/full.mp4
  ```
  `list.txt` lists the files, one `file 'x.mp4'` line per chapter.
- The thumbnail is a 1280×720 frame from the twist, with 2–4 words in big bold text.
