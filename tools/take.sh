#!/bin/sh
# Split the newest Roblox Studio capture into one clip per shot.
# usage (from the harness root):  sh tools/take.sh [--landscape] projects/<slug>/takes ID1 ID2 ...
#   landscape clips: use projects/<slug>/takes_16x9 as the folder
CAP="${LOCALAPPDATA:-C:/Users/$USERNAME/AppData/Local}/Roblox/tmp-capture-storage/mcp"
CAP=$(echo "$CAP" | sed 's#\\#/#g')
d=$(ls -td "$CAP"/*/ | head -1)
v=$(ls "$d"*.mp4 | head -1)
python - "$d/manifest.json" <<'PY'
import json, sys
m = json.load(open(sys.argv[1])).get("video", {})
fps = m.get("encoded_frame_count", 0) / max(0.1, m.get("duration_seconds", 1))
print(f"capture {m.get('duration_seconds', 0):.1f}s, {m.get('encoded_frame_count', 0)} frames = {fps:.1f} fps")
if fps < 24:
    print("WARNING: choppy capture (< 24 fps). Re-record this batch (shorter batch, close other GPU apps). See guidebooks/12_Troubleshooting.md")
PY
if [ "$1" = "--landscape" ]; then shift; python "$(dirname "$0")/split_takes.py" --landscape "$v" "$@"; else python "$(dirname "$0")/split_takes.py" "$v" "$@"; fi
