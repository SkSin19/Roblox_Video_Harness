"""Create a new video project from the templates.

usage (harness root):  python tools/new_project.py <slug> ["Working title"] [--youtube]
Creates projects/<slug>/ with 01_brief.md, 02_story.md, 03_storyboard.md, lines.json, plan.json,
shotlist.md, sfx/, voice/, takes/, shots/, notes/, out/.
DEFAULT IS 9:16 ONLY (Shorts/Reels). Add --youtube only when a horizontal 16:9 version was asked for:
it also creates plan_16x9.json and takes_16x9/ (see guidebooks/14_Long_Video_16x9.md).
"""
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
args = [a for a in sys.argv[1:] if a != "--youtube"]
youtube = "--youtube" in sys.argv
slug = args[0]
title = args[1] if len(args) > 1 else slug.replace("-", " ").title()
P = ROOT / "projects" / slug
if P.exists():
    sys.exit(f"{P} already exists")
for d in ["sfx", "voice", "takes", "out", "notes", "shots"] + (["takes_16x9"] if youtube else []):
    (P / d).mkdir(parents=True)
T = ROOT / "templates"
for f in ["01_brief.md", "02_story.md", "03_storyboard.md", "shotlist.md", "lines.json", "plan.json"]:
    s = (T / f).read_text(encoding="utf-8").replace("{{TITLE}}", title).replace("{{SLUG}}", slug)
    (P / f).write_text(s, encoding="utf-8")
if youtube:
    plan = json.loads((P / "plan.json").read_text(encoding="utf-8"))
    plan["format"] = "video"
    (P / "plan_16x9.json").write_text(json.dumps(plan, indent=1, ensure_ascii=False), encoding="utf-8")
print("created", P)
print("next: fill 01_brief.md, then follow guidebooks/00_START_HERE.md")
