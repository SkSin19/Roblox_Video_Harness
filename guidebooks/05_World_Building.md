# 05: World Building (sets and characters)

Everything here runs in Studio's **Edit** datamodel, through `execute_luau` (datamodel "Edit"), or pasted into the Command Bar. The builders `CastKit` and `SetKit` live in ServerStorage, and `Rig` lives in ReplicatedStorage. Install them with `python tools/studio_install.py`, then run each `roblox/_install/*.luau`.

## 1. World layout (the most important rule)

**Each location gets its own spot, at least 300 studs from the others.** Then a wide shot of the forest can never show the ballroom in the background.

| Location | Origin |
|---|---|
| Gate | (0, 0, -1750) |
| Ballroom (7 rooms) | (0, 0, -1500) |
| Plague village | (600, 0, -600) |
| Next location | (-600, 0, -600) |
| Next location | (0, 0, 600) |
| … | … |

Write the table into `projects/<slug>/notes/world.md`, so every later shot uses the same coordinates. In shots, `D.only({"Street"})` hides every other set.

## 2. Building sets with SetKit

```lua
local S = require(game.ServerStorage.SetKit)
local set = S.set("Lighthouse", Vector3.new(-600, 0, -600))
S.floor(set, Vector3.new(0,0,0), Vector3.new(200,1,200), S.C(80,85,70), Enum.Material.Grass)
S.room(set, Vector3.new(0,0,0), Vector3.new(24,14,24), {wall=S.C(200,200,190), floor=S.C(90,70,50), floorMat=Enum.Material.WoodPlanks,
       doors={{side="S", width=5, height=8}}, windows={{side="N", width=6, height=4, y=6, glow=S.C(120,160,255)}}})
S.torch(set, Vector3.new(4,0,10), S.C(255,160,80))
S.tree(set, Vector3.new(30,0,10), 18)
S.fence(set, Vector3.new(-40,0,40), Vector3.new(40,0,40))
```

| Builder | What it makes |
|---|---|
| `S.set(name, origin)` | Creates or gets the location model. Every position after it is relative to the origin. |
| `S.part(set, name, size, cframe, color, material, {props})` | Any block. |
| `S.floor(set, pos, size, color, material)` | A floor whose top sits at y=0. |
| `S.room(set, pos, size, {wall, floor, floorMat, ceiling, doors, windows, thick})` | A box room. Sides are N/S/E/W. Windows can glow. |
| `S.lamp(set, pos, color, height)` | A street lamp with a real light. |
| `S.torch(set, pos, color)` | A wall torch. Its *Flame part flickers with `D.lightFlames`. |
| `S.house(set, pos, size, wallColor, roofColor)` | A simple house with a roof. |
| `S.fence(set, a, b, color)` | A fence from a to b. |
| `S.tree(set, pos, height)` | A blocky tree. |
| `S.chandelier(set, pos, n, r)` | A ring of candles with lights. |

**Detail beats size.** One 30×30 room with props, light and fog looks better than an empty 300×300 hall. Add these:

- **Props:** tables, goblets, crates, paintings (coloured parts), rugs.
- **Practical lights:** torches and windows. A shot needs a visible light source.
- **Ground:** use a material (Cobblestone, WoodPlanks, Marble, Grass) and avoid a flat colour.
- **Free models:** `search_asset` (Creator Store, models). Insert one and check that it has no scripts and no logos. Keep it if it's original-looking. Group it under the set.

## 3. Characters with CastKit

```lua
local K = require(game.ServerStorage.CastKit)
K.make("Keeper", {skin=Color3.fromRGB(205,160,120), shirt=Color3.fromRGB(40,60,90), pants=Color3.fromRGB(40,40,45),
       accessories={--[[free hair/hat/beard ids]]}}, "Cast")
K.crowd("G", 10, {{shirt=Color3.fromRGB(120,30,30)}, {shirt=Color3.fromRGB(30,30,120)}}, "Cast")  -- G1..G10, used as extras
```

- **Finding accessories:** use `search_asset` with the type Accessory (Hat, Hair, Face). Pick free, plain items. Never use branded or copyrighted ones.
- **Clothes:** plain colours work well. For printed shirts, run `tools/clothes.py` to make a 585×559 template and `upload_image` it. The asset ID then goes in as `shirtId`.
- **Faces:** the dynamic head comes from FaceControls. The Director sets expressions with `D.face(m, "fear")`.
- **Always finish:** `K.finish(model)` runs `Rig.capture`. It stores the rest pose that the Director needs. Re-run it after you change a character.
- **Characters are anchored** and posed by code. They are not physics-driven, which gives full control and no falling over.

## 4. Characters checklist

| Check | Why |
|---|---|
| Each main character has a **distinct silhouette and colour** | The viewer must tell them apart in 0.3 s. |
| Main characters look different from the extras | The hero must read at a glance. |
| The villain or monster has a "wrong" detail | A mask, glowing eyes, too tall (`D.scale(m, 1.3)`). |
| No player avatar in the scene | Set `CharacterAutoLoads=false`. |

## 5. Saving

The place holds your sets and cast. **File > Save As** after building. The `.rbxl` is the only copy of the world.
