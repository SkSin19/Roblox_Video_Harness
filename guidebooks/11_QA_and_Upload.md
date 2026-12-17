# 11: QA and Upload

## 1. Automatic check

```
python tools/check_reel.py projects/<slug>/out/final.mp4
```

It shows:

- **The length.** Shorts must be 3 minutes or less. The best range is 50–70 s.
- **The loudness.** It should be −14 LUFS ±1.5.
- **Black or frozen stretches.** Freeze warnings usually mean a clip was too short. Black or frozen frames during the last 1–2 s are the end card, which is expected.
- **A contact sheet** (`final_qa.jpg`). Look at every frame.

## 2. Human check (watch it once with sound, once muted)

- [ ] Muted: is the story still clear from the visuals and captions?
- [ ] The hook works in the first 2 s.
- [ ] Every SFX matches its action and lands on time.
- [ ] No mispronounced words, no doubled words, no robotic stretches.
- [ ] Captions match the voice, nothing is misspelled, and no caption hides a face.
- [ ] No text touches the sides of the frame (tag, captions, end card). The editor keeps it inside `safe_x`.
- [ ] The voice is clear over every SFX. Look at the `duck` lines in the edit log. If a dip deeper than −10 dB sits on an important hit, move that hit into the pause after the word.
- [ ] No hidden sets, missing textures or default grey baseplate in a shot.
- [ ] The ending lands. The last frame isn't a stray frozen frame.

## 3. Upload checklist

| Item | What to use |
|---|---|
| Title | Under 60 characters. Hook-style. Add "(Part 2)" in a series. |
| Description | 1–2 lines of the story hook + "Based on *[Title]* by [Author] (public domain)" if it's a retelling + 3–5 hashtags |
| Hashtags | #shorts #robloxstory #horrorstory #[genre] #[story name] |
| Audience | **Not made for kids** (horror). For kid-friendly genres, decide honestly. |
| Altered / synthetic content | **Yes**: the voice is AI-generated. Tick YouTube's disclosure box. On Instagram, use the "AI info" label. |
| Pinned comment | A question that invites answers: "Who do you think guest 1001 was?" |
| Series | Add it to a playlist. Link the next part in the comments when it's live. |
| Thumbnail (16:9) | Use a frame from the twist or climax, with 2–4 big words. |

## 4. Deliver the final files

Copy every finished file into the delivery folder: `D:\1AFullStackProj\Youtube_AI\final\<story>\`.
- `shorts/`: each 9:16 Short, named `partN_<short_title>.mp4`. The same file is posted as the Instagram Reel.
- `videos/`: each long video (combined parts or 16:9). YouTube only.
- `upload_text/`: copy-paste text as plain `.txt` files, one field per file, one folder per platform:
  - `youtube_shorts/`: `partN_title.txt`, `partN_description.txt`, `partN_tags.txt`, `partN_pinned_comment.txt`, `settings.txt`.
  - `youtube_videos/`: `<name>_title.txt`, `<name>_description.txt`, `<name>_tags.txt`, `<name>_pinned_comment.txt`, `settings.txt` (e.g. `full_title.txt` for the combined video).
  - `instagram_reels/`: `partN_caption.txt` (hook + story line + part/follow line + AI note + at most 5 hashtags, all in one caption; Instagram has no title or tags field), `partN_first_comment.txt`, `settings.txt`.
  - Instagram gets the parts only. **There is never a full combined video on Instagram**, so there is no `instagram_videos/`.
  - Write the text into `projects/<slug>/upload.json` (the latest part's project) and run `python tools/upload_text.py projects/<slug>/upload.json ../final/<story>`. It writes all the files and stops if a platform limit is broken (YouTube title 100, description 5000, tags 500 chars; Instagram caption 2200 chars, 5 hashtags). Re-run it after any change instead of editing the `.txt` files by hand.
- `thumbnails/shorts/` (1080×1920, `partN_thumb.jpg`) and `thumbnails/videos/` (1280×720). Use a clean frame from `takes/` (no captions), a PART badge and 2–3 big words inside `safe_x`. Keep the bottom quarter and the right edge clear for the Shorts buttons. Example script: `projects/seventh-room-3/thumbs_src/make_thumbs.py`.
- `<story>` is one short snake_case name for the series (for example `red_death`), shared by all its parts.
- Copy, don't move: `projects/<slug>/out/final.mp4` stays where it is so the project can be re-edited.

## 5. Save the project

- Studio: **File > Save As**.
- Leave `projects/<slug>/` in place: the clips, voice and plan let you re-edit any time.
