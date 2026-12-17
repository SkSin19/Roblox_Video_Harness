"""Write copy-paste upload text files for every platform from one spec.

Usage: python tools/upload_text.py <upload.json> <final_story_dir>
  e.g. python tools/upload_text.py projects/subhuman-league-3/upload.json ../final/sub_human_league

Writes <final_story_dir>/upload_text/:
  youtube_shorts/   partN_title.txt  partN_description.txt  partN_tags.txt  partN_pinned_comment.txt
  youtube_videos/   <name>_title.txt <name>_description.txt <name>_tags.txt <name>_pinned_comment.txt
  instagram_reels/  partN_caption.txt  partN_first_comment.txt
  (each folder also gets settings.txt)
Instagram gets Reels only: the combined full video is YouTube-only.

Spec (any section may be left out):
{
  "youtube_shorts":  {"settings": "...", "parts":  [{"n": 1, "title": "", "description": "", "tags": "", "pinned_comment": ""}]},
  "youtube_videos":  {"settings": "...", "videos": [{"name": "full", "title": "", "description": "", "tags": "", "pinned_comment": ""}]},
  "instagram_reels": {"settings": "...", "parts":  [{"n": 1, "caption": "", "first_comment": ""}]}
}
"""
import json
import os
import re
import sys

LIMITS = {  # platform hard limits; the script stops if one is broken
    "yt_title": 100, "yt_desc": 5000, "yt_tags": 500, "ig_caption": 2200, "ig_hashtags": 5,
}


def write(path, text):
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text.strip() + "\n")


def check(cond, msg):
    if not cond:
        sys.exit("upload_text: " + msg)


def youtube(items, key, folder, warn_title=60):
    for it in items:
        tag = f"part{it['n']}" if key == "n" else it["name"]
        t, d, g = it["title"], it["description"], it.get("tags", "")
        check(len(t) <= LIMITS["yt_title"], f"{tag} title is {len(t)} chars (max 100)")
        check(len(d) <= LIMITS["yt_desc"], f"{tag} description is {len(d)} chars (max 5000)")
        check(len(g) <= LIMITS["yt_tags"], f"{tag} tags are {len(g)} chars (max 500)")
        if len(t) > warn_title:
            print(f"  note: {tag} title is {len(t)} chars; it may be cut off on phones")
        write(f"{folder}/{tag}_title.txt", t)
        write(f"{folder}/{tag}_description.txt", d)
        if g:
            write(f"{folder}/{tag}_tags.txt", g)
        if it.get("pinned_comment"):
            write(f"{folder}/{tag}_pinned_comment.txt", it["pinned_comment"])


def main():
    spec = json.load(open(sys.argv[1], encoding="utf-8"))
    root = os.path.join(sys.argv[2], "upload_text")
    for sec in ("youtube_shorts", "youtube_videos", "instagram_reels"):
        if sec not in spec:
            continue
        folder = os.path.join(root, sec)
        os.makedirs(folder, exist_ok=True)
        s = spec[sec]
        if s.get("settings"):
            write(f"{folder}/settings.txt", s["settings"])
        if sec == "youtube_shorts":
            youtube(s["parts"], "n", folder)
        elif sec == "youtube_videos":
            youtube(s["videos"], "name", folder, warn_title=70)
        else:
            for it in s["parts"]:
                c = it["caption"]
                check(len(c) <= LIMITS["ig_caption"], f"reel part{it['n']} caption is {len(c)} chars (max 2200)")
                n_tags = len(re.findall(r"#\w+", c))
                check(n_tags <= LIMITS["ig_hashtags"], f"reel part{it['n']} has {n_tags} hashtags (max 5)")
                write(f"{folder}/part{it['n']}_caption.txt", c)
                if it.get("first_comment"):
                    write(f"{folder}/part{it['n']}_first_comment.txt", it["first_comment"])
        print("wrote", folder, sorted(os.listdir(folder)))


if __name__ == "__main__":
    main()
