"""Make a small plain-text patch list (JSON) that turns one source into another, for pasting into Studio
instead of the whole file.  usage: python tools/make_patch.py old.lua new.lua > patch.json
Apply in order, each on the result of the previous: a,b = s:find(old,1,true); s = s:sub(1,a-1)..new..s:sub(b+1)."""
import difflib, json, sys
a = open(sys.argv[1], encoding="utf-8").read(); b = open(sys.argv[2], encoding="utf-8").read()
ops = [o for o in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if o[0] != "equal"]
cur, shift, out = a, 0, []
for op, i1, i2, j1, j2 in ops:
    lo, hi = i1 + shift, i2 + shift              # region in the current text
    while True:
        seg = cur[lo:hi]
        if seg and cur.count(seg) == 1:
            break
        lo = max(0, lo - 8); hi = min(len(cur), hi + 8)
    new = cur[lo:i1 + shift] + b[j1:j2] + cur[i2 + shift:hi]
    out.append([cur[lo:hi], new])
    cur = cur[:lo] + new + cur[hi:]
    shift += (j2 - j1) - (i2 - i1)
assert cur == b
print(json.dumps(out))
