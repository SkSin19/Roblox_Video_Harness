# 07: VFX and Blood

VFX should **mean something**. They land on story beats, not as decoration. Every effect is created inside a shot's setup and is cleaned up automatically before the next shot (`D.newProps`, `D.clearBlood`).

## Built-in effects

| Effect | Call | Good for |
|---|---|---|
| Fog | `D.fog(pos, size, color, rate, opacity)` | Exteriors, dread, dream scenes |
| Flame | `D.flame(part, size, color)` | Torches, candles, fires |
| Light | `D.light(part, color, range, brightness, shadows)` | Practical lights: lamp, window, glowing eyes |
| Flicker | `D.lightFlames(model, color, range, brightness)`. Then flicker runs every frame by itself. | Torches, candles, power failing |
| Sparks | `D.sparks(part, color)`, then `emitter:Emit(60)` | Welding, metal hits, magic, electricity |
| Dust | `D.dust(pos, size, color, rate)` | Floating motes in light beams, old rooms |
| Dust burst | `D.emitter(D.anchorAt(pos, size), {...})`, then `:Emit(40)` | Door slams, falls, impacts |
| Blood spurt | `D.spurt(origin, direction, count, speed, spread, size)` | Wounds. Drops fly with gravity and splat on the floor. |
| Blood pool | `D.pool(pos, radius, t, growTime)` (call every frame) | A body on the floor |
| Splat | `D.splat(pos, radius, color)` | Static stains |
| Screen shake | `D.shake = 1.2` | Impacts. It decays by itself in `camPath`. |
| Depth of field | `D.setDOF(focus, near, far, inFocus)` | Close-ups, dreamy shots |
| Room colour | `D.look(name, room)` | Lighting presets (13_Genre_Presets) |

Custom particles use `D.emitter(part, {Texture = D.TEX.smoke|fire|spark, Color = D.CS(...), Size = D.NS({D.NSK(0,a), D.NSK(1,b)}), Lifetime = NumberRange.new(..), Rate = n, Speed = NumberRange.new(..)})`.

## Recipes

| Effect | How to build it |
|---|---|
| **Blood on skin / bruises** | Small flat parts, Material **Plastic**, Color (58,0,2), 0.05 thick, welded to the limb. Bright red looks pink in Roblox, so use dark red. |
| **Coughing blood** | `D.spurt(mouth, lookVector, 12, 6, 0.3, 0.12)` on the cough frame. Add an "ehh" head-pitch pose and the `cough` sound. |
| **Stab / hit** | `D.spurt` ×20 + `D.shake = 1` + a flash in plan.json (`"flash": "word"`) + an impact sound. |
| **Ghost / invisible** | Set the character's parts to Transparency 0.6 and Material ForceField. Fade it with `D.track`. |
| **Candles going out** | Remove the flame emitter and light. Spawn a small grey smoke `Emit(8)` at the wick. |
| **Glowing eyes** | Two small Neon parts on the face + `D.light(part, color, 6, 2)`. |
| **Magic / sci-fi** | Spark emitter with a cyan colour sequence, plus a Neon ring part that scales up with `D.track`. |
| **Explosion** | Fire emitter `Emit(80)` + smoke `Emit(40)` + sparks + `D.shake=1.5` + a white flash + the `boom` sound. |
| **Rain** | An emitter over the camera area: Texture spark, Size 0.05, long Lifetime, Speed 60 straight down. |
| **Comedy pop** | Spark burst in bright colours + the `pop` sound (synth) + a punch zoom. |

## Edit-side effects (set in plan.json)

| Key | What it does |
|---|---|
| `"flash": "word"` | A white flash, a zoom punch, and a red-edge vignette fading out. The edge colour is set by `hit_color`. Use for big hits. |
| `"shake": "word"` | Shakes the frame for 0.55 s. |
| Every cut | Gets a 4 % punch-in and a 0.05 s dip, so cuts feel energetic. |

## Rules

- **Light the effect.** Fire without a light source looks fake. Pair `D.flame` with `D.light`.
- **Time the impacts:** compute a hit flag inside the update function (for example `if t > 0.47 and not hit then ...`), so the particles burst on the exact frame.
- Keep the blood dark red: `D.BLOOD` for fresh, `D.BLOOD_DARK` for pools. For family-friendly genres, swap it for ink, slime or sparks.
