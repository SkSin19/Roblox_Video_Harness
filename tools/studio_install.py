"""Turn the harness Luau files into paste-ready execute_luau snippets (no HTTP needed).

usage (harness root):  python tools/studio_install.py [project_slug]
Writes roblox/_install/*.luau. Each file, run with execute_luau in the EDIT datamodel, creates or replaces
one ModuleScript with the file's source:
  Rig                   -> ReplicatedStorage (pose capture; used by CastKit)
  CastKit, SetKit       -> ServerStorage   (Edit-time builders)
  Dir                   -> ReplicatedStorage (client director, required by Boot.lua)
  projects/<slug>/shots/*.lua -> ReplicatedStorage.Shots.<name>
"""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "roblox" / "_install"
OUT.mkdir(exist_ok=True)
items = [("Rig", "ReplicatedStorage", ROOT / "roblox/core/Rig.lua"),
         ("CastKit", "ServerStorage", ROOT / "roblox/core/CastKit.lua"),
         ("SetKit", "ServerStorage", ROOT / "roblox/core/SetKit.lua"),
         ("Dir", "ReplicatedStorage", ROOT / "roblox/core/Director.lua")]
if len(sys.argv) > 1:
    for f in sorted((ROOT / "projects" / sys.argv[1] / "shots").glob("*.lua")):
        items.append((f.stem, "ReplicatedStorage.Shots", f))


def bracket(src):
    n = 2
    while f"]{'=' * n}]" in src:
        n += 1
    return f"[{'=' * n}[", f"]{'=' * n}]"


for name, where, path in items:
    src = path.read_text(encoding="utf-8")
    a, b = bracket(src)
    parent = "game:GetService('ServerStorage')" if where == "ServerStorage" else "game:GetService('ReplicatedStorage')"
    extra = ""
    if where.endswith(".Shots"):
        extra = ("local f = rs:FindFirstChild('Shots') or Instance.new('Folder'); f.Name = 'Shots'; f.Parent = rs\n")
        parent_line = "local rs = game:GetService('ReplicatedStorage')\n" + extra + "local par = f\n"
    else:
        parent_line = f"local par = {parent}\n"
    code = (f"-- install {name} -> {where}  (run with execute_luau, datamodel Edit)\n{parent_line}"
            f"local m = par:FindFirstChild('{name}') or Instance.new('ModuleScript')\n"
            f"m.Name = '{name}'\nm.Source = {a}{src}{b}\nm.Parent = par\nreturn '{name} installed: ' .. #m.Source .. ' chars'\n")
    (OUT / f"{name}.luau").write_text(code, encoding="utf-8")
    print("wrote", OUT / f"{name}.luau", len(code))
