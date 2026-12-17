# 06: Animation and Camera (the Director)

Shots run in **Play mode**, on the client, using `ReplicatedStorage.Dir` (Director.lua). Each shot is a function that sets things up once and then returns an update function that runs every frame.

## 1. Shot module layout

File: `projects/<slug>/shots/A_intro.lua` (install with `python tools/studio_install.py <slug>`).

```lua
return function(D)
local sh, C = D.shots, D.C
local O = Vector3.new(-600, 0, -600)          -- this location's origin (from notes/world.md)

-- S01: keeper climbs the stairs, lantern swinging, camera follows
sh.S01 = function(k)                           -- k.dur = shot length
	D.only({"Lighthouse"})                     -- hide all other sets
	D.look("night")                            -- lighting preset (13_Genre_Presets)
	local keeper = D.cast("Keeper")
	D.face(keeper, "nervous")
	return function(t, dt)                     -- t = seconds since the shot started
		local pose, bob = D.walk(t * 7, 1)       -- walk cycle (phase, amount)
		local pos = O + Vector3.new(0, 0.5 + bob, 10 - t * 3)
		D.put(keeper, pos, 0, pose)            -- (model, position, yaw degrees, pose)
		D.camPath({p = {{0, pos + Vector3.new(4, 3, 8)}, {k.dur, pos + Vector3.new(3, 4, 6)}},
		           l = {{0, pos + Vector3.new(0, 3, 0)}, {k.dur, pos + Vector3.new(0, 3.5, 0)}},
		           f = {{0, 45}, {k.dur, 38}}}, t, 0.2)
	end
end
end
```

Run it during Play, from `execute_luau` (Client):

```lua
return _G.go({{"S01", 3.0}, {"S02", 2.4}})
```

`_G.go` is set up by `roblox/core/Boot.lua`. Paste Boot.lua into the Client once after each Play start.

## 2. Pose format (degrees)

```lua
{ ra = {fwd, out, elbow}, la = {fwd, out, elbow},  -- arms: raise forward, out to side, bend elbow
  rl = {fwd, knee, out},  ll = {fwd, knee, out},   -- legs
  head = {yaw, pitch, roll},                       -- yaw + = look to character's left (check per shot!)
  lean = deg, turn = deg, side = deg }             -- torso: forward lean, twist, side bend
```

Useful poses:

| Pose | Values |
|---|---|
| Point | `ra={90,0,0}` |
| Hands up (scared) | `ra={150,20,40}, la={150,20,40}` |
| Clutch chest | `ra={60,-30,110}` |
| Cower | `lean=25, head={0,25,0}, ra={100,10,120}, la={100,10,120}` |
| Kneel | `rl={90,90,0}, ll={0,90,0}` plus lower the root y by 1.3 |
| Fall dead | Animate `lean` from 0 to 90 and the root y down with `D.track` |
| Frozen mid-dance | `D.FROZEN` |

## 3. Motion helpers

| Helper | Use |
|---|---|
| `D.walk(phase, amount, basePose)` | Walk cycle. phase = distance / stride × 2π (about t×7 for a normal walk). Returns pose and bob. |
| `D.idle(t, seed, basePose)` | Breathing and small head moves. **Use it on everyone standing still.** |
| `D.dance(t, seed, style)` | 5 party styles. Returns pose, offset and yawAdd. |
| `D.track({{t,v},...}, t, ease)` | Keyframes for numbers, Vector3s or whole poses. Blends between poses. |
| `D.seg(t,a,b)`, `D.smooth`, `D.ease`, `D.out`, `D.inn` | Timing and easing. |
| `D.face(m, name, amt)` | Expressions: neutral, happy, laugh, talk, shock, fear, pain, dead, smug, angry, sad, nervous, proud, stern. |
| `D.put(m, pos, yaw, pose)` | Places and poses a character in one call. |
| `D.scale(m, s)` | A giant or a child. |
| `D.getExtra(i)` | Crowd extra number i (cast members with Extra=true, or G1..G12). |
| `D.walker(m, a, b, t, speed)` | Walks from a to b, then idles. Defined in examples/Shots_gate.lua; copy it. |

**Talking:** switch `D.face(m, "talk")` and `"neutral"` every 0.12 s while their line plays. Add a small head nod with `sin(t*8)*4`.

## 4. Camera grammar

`D.camPath({p = positions, l = look-at points, f = FOV keys, r = roll keys}, t, handheld, ease)`

| Feeling | Camera |
|---|---|
| Rising tension | Slow push-in: FOV 45→32, moving 2–4 studs closer |
| Reveal | Pull-out or crane up. Start tight on a detail. |
| Power, threat | Low angle (camera y below the eyes), looking up |
| Weak, trapped | High angle, looking down |
| Panic | Handheld 0.5–1.2, quick moves |
| Calm, dread | Handheld 0.1, very slow drift |
| Wrong, unsettling | Roll keys ±8° (Dutch) |
| Hit, impact | Set `D.shake = 1.2` at the moment of impact. It decays: `D.shake = D.shake * 0.9` per frame. |

**Every shot must move.** The minimum is a slow 1–2 stud drift with handheld 0.15.

## 5. Sense checks (do them on every contact sheet)

- Does the subject's face show? If you're behind them, move the camera to the front side.
- **Head yaw sign:** check it once per character orientation with a test frame. In *The Seventh Room*, a servant facing −z needed head yaw +70 to face a camera at −x.
- Eyelines between shots match (see 03).
- Nothing clips through a wall or prop, and no hidden set shows up.
- The FOV isn't so wide that faces get tiny. Use 30–45 for faces.

## 6. Portrait vs landscape

- `D.ORIENT = "portrait"` (the default) rolls the camera 90°, so the 1680×672 capture becomes 9:16.
- `D.ORIENT = "landscape"` records 16:9 directly. Use it only when a YouTube version was asked for.
- In landscape, the FOV is multiplied by `D.LAND_FOV` (0.85), so subjects stay a similar size.

Frame portrait shots with the subject in the centre third. Landscape needs more set to the sides (see 14).
