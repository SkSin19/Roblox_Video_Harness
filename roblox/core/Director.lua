--[[ Roblox_Harness Director (client-side, Play mode)
Put this ModuleScript in ReplicatedStorage as "Dir". Shot modules are `return function(D) ... end` and add D.shots.ID.
World conventions (change freely per project):
  D.CAST_FOLDERS : workspace folders that hold characters (searched by D.cast(name))
  D.EXTRA_SOURCES: names of characters cloned as crowd extras by D.getExtra(i)
  D.SETS         : workspace models that D.hide()/D.show() move in and out (all are shown again before each shot)
Legacy constants D.O, D.G, D.P0, D.V, D.rx belong to the example world "The Seventh Room".
See guidebooks/06_Animation_and_Camera.md for the full API.
]]
local D = {}
D.CAST_FOLDERS = {"Cast", "RoomCast", "PawCast"}
D.ORIENT = "portrait"   -- "portrait" (Shorts/Reels: camera rolled 90 deg) or "landscape" (YouTube 16:9)
D.EXTRA_SOURCES = nil   -- nil = cast members with attribute Extra=true, else G1..G12
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local rad, sin, cos, abs, clamp, noise = math.rad, math.sin, math.cos, math.abs, math.clamp, math.noise
local C = Color3.fromRGB
D.C = C
D.O = Vector3.new(0, 0, -1500)
D.F = 0.5
D.G = Vector3.new(0, 0, -1750)
D.P0 = Vector3.new(600, 0, -600)
function D.V(x, y, z) return D.O + Vector3.new(x, y, z) end
function D.rx(i) return (i - 1) * 28 end
local cam = workspace.CurrentCamera

-- ========= easing / interpolation =========
function D.smooth(t) t = clamp(t, 0, 1); return t * t * (3 - 2 * t) end
function D.ease(t) t = clamp(t, 0, 1); return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end
function D.out(t) t = clamp(t, 0, 1); return 1 - (1 - t) ^ 3 end
function D.inn(t) t = clamp(t, 0, 1); return t * t * t end
function D.lerp(a, b, t) return a + (b - a) * t end
function D.seg(t, a, b) return clamp((t - a) / (b - a), 0, 1) end
-- keyframe track: keys = {{t, value}, ...}; value number|Vector3|pose table
local function mixv(a, b, t)
	if type(a) == "number" or typeof(a) == "Vector3" then return a + (b - a) * t end
	if type(a) == "table" then
		local o = {}
		for k, va in pairs(a) do
			local vb = b[k]
			if vb == nil then vb = (type(va) == "table") and {0, 0, 0} or 0 end
			if type(va) == "table" then o[k] = {D.lerp(va[1] or 0, vb[1] or 0, t), D.lerp(va[2] or 0, vb[2] or 0, t), D.lerp(va[3] or 0, vb[3] or 0, t)}
			else o[k] = D.lerp(va, vb, t) end
		end
		for k, vb in pairs(b) do
			if a[k] == nil then
				if type(vb) == "table" then o[k] = {vb[1] * t, (vb[2] or 0) * t, (vb[3] or 0) * t} else o[k] = vb * t end
			end
		end
		return o
	end
	return t < 0.5 and a or b
end
D.mix = mixv
function D.track(keys, t, easeF)
	easeF = easeF or D.ease
	if t <= keys[1][1] then return keys[1][2] end
	for i = 1, #keys - 1 do
		local a, b = keys[i], keys[i + 1]
		if t <= b[1] then return mixv(a[2], b[2], easeF((t - a[1]) / (b[1] - a[1]))) end
	end
	return keys[#keys][2]
end

-- ========= rigs =========
local cache = {}
local PIV = {"PivShoulderR", "PivShoulderL", "PivElbowR", "PivElbowL", "PivHipR", "PivHipL", "PivKneeR", "PivKneeL", "PivNeck", "PivWaist", "PivCape"}
function D.info(m)
	local c = cache[m]
	if c then return c end
	c = {parts = {}, piv = {}, m = m}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d:GetAttribute("Rest") then
			d.Anchored = true; d.CanCollide = false
			table.insert(c.parts, {p = d, rest = d:GetAttribute("Rest"), grp = d:GetAttribute("Grp"), lt = d.Name == "LowerTorso"})
		end
	end
	for _, n in ipairs(PIV) do c.piv[n] = m:GetAttribute(n) end
	c.footY = m:GetAttribute("FootY")
	c.hrp = m:FindFirstChild("HumanoidRootPart")
	c.s = m:GetScale()
	cache[m] = c
	return c
end
function D.uncache(m) cache[m] = nil end
function D.scale(m, s)
	if abs(m:GetScale() - s) > 1e-3 then m:ScaleTo(s) end
	D.info(m).s = s
end
local function around(p, rot) return CFrame.new(p) * rot * CFrame.new(-p) end
-- root: CFrame of HRP. pose: {ra={fwd,out,elbow}, la, rl={fwd,knee,out}, ll, head={yaw,pitch,roll}, lean, turn, side}
function D.pose(m, root, pose)
	local c = D.info(m)
	pose = pose or {}
	local s = c.s
	local piv = c.piv
	c.hrp.CFrame = root
	local waist = around(piv.PivWaist, CFrame.Angles(rad(-(pose.lean or 0)), rad(pose.turn or 0), rad(pose.side or 0)))
	local h = pose.head or {}
	local neck = around(piv.PivNeck, CFrame.Angles(rad(h[2] or 0), rad(h[1] or 0), rad(h[3] or 0)))
	local T = {}
	for _, side in ipairs({"R", "L"}) do
		local sx = side == "R" and 1 or -1
		local a = pose[side == "R" and "ra" or "la"] or {}
		local sh = around(piv["PivShoulder" .. side], CFrame.Angles(rad(a[1] or 0), 0, rad((a[2] or 0) * sx)))
		local el = around(piv["PivElbow" .. side], CFrame.Angles(rad(a[3] or 0), 0, 0))
		T["arm" .. side .. 1] = waist * sh
		T["arm" .. side .. 2] = waist * sh * el
		T["arm" .. side .. 3] = T["arm" .. side .. 2]
		local l = pose[side == "R" and "rl" or "ll"] or {}
		local hip = around(piv["PivHip" .. side], CFrame.Angles(rad(l[1] or 0), 0, rad((l[3] or 0) * sx)))
		local kn = around(piv["PivKnee" .. side], CFrame.Angles(rad(-(l[2] or 0)), 0, 0))
		T["leg" .. side .. 1] = hip
		T["leg" .. side .. 2] = hip * kn
		T["leg" .. side .. 3] = T["leg" .. side .. 2]
	end
	T.head = waist * neck
	if piv.PivCape then   -- costume cape (Bone="cape"): pose.cape = swing back (deg), pose.capeSide = flap (deg)
		T.cape = waist * around(piv.PivCape, CFrame.Angles(rad(-(pose.cape or 0)), 0, rad(pose.capeSide or 0)))
	end
	local list = {}
	local cfs = {}
	for _, e in ipairs(c.parts) do
		local t
		if e.grp == "body" then t = e.lt and CFrame.identity or waist else t = T[e.grp] or CFrame.identity end
		local cf = t * e.rest
		cf = cf - cf.Position + cf.Position * s
		table.insert(list, e.p); table.insert(cfs, root * cf)
	end
	workspace:BulkMoveTo(list, cfs, Enum.BulkMoveMode.FireCFrameChanged)
end
-- ground placement root
function D.root(m, pos, yaw, extra)
	local c = D.info(m)
	local cf = CFrame.new(pos + Vector3.new(0, c.footY * c.s, 0)) * CFrame.Angles(0, rad(yaw or 180), 0)
	if extra then cf = cf * extra end
	return cf
end
function D.put(m, pos, yaw, pose, extra) D.pose(m, D.root(m, pos, yaw, extra), pose) end
local FACES = {
	neutral = {},
	happy = {LeftLipCornerPuller = 0.7, RightLipCornerPuller = 0.7, LeftEyeUpperLidRaiser = 0.4, RightEyeUpperLidRaiser = 0.4},
	laugh = {JawDrop = 0.6, LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftEyeClosed = 0.6, RightEyeClosed = 0.6, LeftCheekRaiser = 1, RightCheekRaiser = 1},
	talk = {JawDrop = 0.4, LeftLipCornerPuller = 0.4, RightLipCornerPuller = 0.4},
	shock = {JawDrop = 0.75, LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftOuterBrowRaiser = 1, RightOuterBrowRaiser = 1},
	fear = {JawDrop = 0.35, LeftLipStretcher = 1, RightLipStretcher = 1, LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1},
	pain = {LeftEyeClosed = 0.8, RightEyeClosed = 0.8, LeftBrowLowerer = 1, RightBrowLowerer = 1, LeftLipStretcher = 0.9, RightLipStretcher = 0.9, JawDrop = 0.3, LeftNoseWrinkler = 1, RightNoseWrinkler = 1},
	dead = {LeftEyeClosed = 0.55, RightEyeClosed = 0.55, JawDrop = 0.45},
	smug = {RightLipCornerPuller = 0.9, LeftEyeClosed = 0.45, RightEyeClosed = 0.45, LeftOuterBrowRaiser = 0.8},
	angry = {LeftBrowLowerer = 1, RightBrowLowerer = 1, JawDrop = 0.25, LeftLipStretcher = 0.6, RightLipStretcher = 0.6},
	sad = {LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftLipCornerDown = 0.8, RightLipCornerDown = 0.8},
	nervous = {LeftLipStretcher = 1, RightLipStretcher = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6},
	proud = {LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftEyeClosed = 0.9, RightEyeClosed = 0.9, ChinRaiser = 0.5},
	stern = {LeftBrowLowerer = 0.6, RightBrowLowerer = 0.6, LeftLipPressor = 0.6, RightLipPressor = 0.6},
	bored = {LeftEyeClosed = 0.55, RightEyeClosed = 0.55, LeftLipPressor = 0.5, RightLipPressor = 0.5, LeftLipCornerDown = 0.3, RightLipCornerDown = 0.3},
	strain = {LeftEyeClosed = 1, RightEyeClosed = 1, LeftBrowLowerer = 1, RightBrowLowerer = 1, LeftLipStretcher = 1, RightLipStretcher = 1, JawDrop = 0.15, LeftNoseWrinkler = 1, RightNoseWrinkler = 1, LeftCheekRaiser = 1, RightCheekRaiser = 1},
	hero = {LeftLipCornerPuller = 0.8, RightLipCornerPuller = 0.8, LeftBrowLowerer = 0.3, RightBrowLowerer = 0.3, ChinRaiser = 0.6},
	evil = {LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftBrowLowerer = 1, RightBrowLowerer = 1, JawDrop = 0.2},
	yell = {JawDrop = 1, LeftBrowLowerer = 1, RightBrowLowerer = 1, LeftLipStretcher = 0.8, RightLipStretcher = 0.8, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6},
}
D.FACES = FACES
local ALL = {}
for _, f in pairs(FACES) do for k in pairs(f) do ALL[k] = true end end
function D.face(m, name, amt)
	local fc = m:FindFirstChild("Head") and m.Head:FindFirstChildWhichIsA("FaceControls")
	if not fc then return end
	amt = amt or 1
	for k in pairs(ALL) do pcall(function() fc[k] = 0 end) end
	for k, v in pairs(FACES[name] or {}) do pcall(function() fc[k] = v * amt end) end
end

-- ========= motion library =========
-- walk cycle: ph in radians (2pi per stride pair)
function D.walk(ph, amt, base)
	amt = amt or 1
	local s = sin(ph)
	local p = base and table.clone(base) or {}
	p.rl = {30 * s * amt, (10 + 35 * math.max(0, -cos(ph))) * amt, 0}
	p.ll = {-30 * s * amt, (10 + 35 * math.max(0, cos(ph))) * amt, 0}
	if not (base and base.ra) then p.ra = {-24 * s * amt + 4, 6, 18} end
	if not (base and base.la) then p.la = {24 * s * amt + 4, 6, 18} end
	p.turn = (p.turn or 0) + 5 * s * amt
	p.lean = (p.lean or 0) + 4 * amt
	return p, 0.12 * abs(cos(ph)) * amt -- pose, bob
end
-- idle breathing
function D.idle(t, seed, base)
	seed = seed or 0
	local p = base and table.clone(base) or {}
	local h = p.head or {0, 0, 0}
	p.head = {h[1] + 5 * noise(t * 0.35, seed), h[2] + 3 * noise(t * 0.4, seed + 7), h[3] or 0}
	p.lean = (p.lean or 0) + 1.5 * sin(t * 1.6 + seed)
	local ra, la = p.ra or {0, 0, 0}, p.la or {0, 0, 0}
	p.ra = {ra[1] + 2 * sin(t * 1.6 + seed), (ra[2] or 0) + 2, (ra[3] or 0) + 4}
	p.la = {la[1] + 2 * sin(t * 1.6 + seed + 1), (la[2] or 0) + 2, (la[3] or 0) + 4}
	return p
end
-- waltz/party dance, returns pose, offset(Vector3), yawAdd
local STYLES = {
	function(t, s) -- waltz hold
		local w = sin(t * 3.2 + s)
		return {ra = {75, 30, 45}, la = {55, 50, 70}, rl = {18 * w, 15 + 10 * w, 0}, ll = {-18 * w, 15 - 10 * w, 0}, head = {12 * w, -8, 6}, lean = 3, side = 5 * w}, Vector3.new(cos(t * 1.6 + s) * 1.1, 0, sin(t * 1.6 + s) * 1.1), t * 92 + s * 40
	end,
	function(t, s) -- goblet cheer
		local w = sin(t * 4 + s)
		return {ra = {150 + 15 * w, 15, 20}, la = {25, 20, 30 + 15 * w}, head = {8 * w, -12, 0}, lean = -4 + 3 * w, rl = {8 * w, 8, 0}, ll = {-8 * w, 8, 0}}, Vector3.new(0, 0.15 * abs(w), 0), 15 * w
	end,
	function(t, s) -- arms up spin
		local w = sin(t * 5 + s)
		return {ra = {160, 25 + 15 * w, 20}, la = {160, 25 - 15 * w, 20}, head = {0, -15, 10 * w}, rl = {25 * w, 20, 0}, ll = {-25 * w, 20, 0}, side = 6 * w}, Vector3.new(0, 0.2 * abs(w), 0), t * 140 + s * 50
	end,
	function(t, s) -- jig
		local w = sin(t * 7 + s)
		return {ra = {40 + 30 * w, 60, 80}, la = {40 - 30 * w, 60, 80}, rl = {35 * math.max(0, w), 40 * math.max(0, w), 0}, ll = {35 * math.max(0, -w), 40 * math.max(0, -w), 0}, head = {10 * w, -5, 0}, turn = 20 * w}, Vector3.new(0, 0.25 * abs(w), 0), 25 * w
	end,
	function(t, s) -- sway clap
		local w = sin(t * 3 + s)
		local clap = abs(sin(t * 6 + s))
		return {ra = {70, -10 + 25 * clap, 60}, la = {70, -10 + 25 * clap, 60}, head = {10 * w, -8, 8 * w}, side = 8 * w, rl = {5, 5, 0}, ll = {-5, 5, 0}}, Vector3.new(0.4 * w, 0, 0), 20 * w
	end,
}
D.STYLES = STYLES
function D.dance(t, seed, style)
	local f = STYLES[((style or seed) % #STYLES) + 1]
	return f(t, seed)
end
D.FROZEN = {ra = {80, 40, 60}, la = {50, 30, 30}, head = {0, 6, 0}}

-- ========= cast management =========
local function castFolders()
	local list = {}
	for _, n in ipairs(D.CAST_FOLDERS) do local f = workspace:FindFirstChild(n); if f then table.insert(list, f) end end
	return list
end
D.castFolders = castFolders
D.castFolder = castFolders()[1]
local extras = Instance.new("Folder"); extras.Name = "DirExtras"; extras.Parent = workspace
D.extras = {}
function D.getExtra(i)
	local e = D.extras[i]
	if e then return e end
	local srcs = {}
	if D.EXTRA_SOURCES then
		for _, n in ipairs(D.EXTRA_SOURCES) do local c = D.cast(n); if c then table.insert(srcs, c) end end
	else
		for _, f in ipairs(castFolders()) do for _, c in ipairs(f:GetChildren()) do if c:GetAttribute("Extra") then table.insert(srcs, c) end end end
		if #srcs == 0 then for k = 1, 12 do local c = D.cast("G" .. k); if c then table.insert(srcs, c) end end end
	end
	assert(#srcs > 0, "no crowd extras: tag cast members with attribute Extra=true or set D.EXTRA_SOURCES")
	local src = srcs[(i - 1) % #srcs + 1]
	e = src:Clone(); e.Name = "X" .. i; e.Parent = extras
	-- vary colours a little
	local rng = Random.new(i * 13)
	for _, d in ipairs(e:GetDescendants()) do
		if d:IsA("Shirt") or d:IsA("Pants") then
		elseif d:IsA("BodyColors") then
		end
	end
	D.extras[i] = e
	return e
end
function D.cast(n)
	for _, f in ipairs(castFolders()) do local c = f:FindFirstChild(n); if c then return c end end
	return nil
end
local active = {}
function D.parkAll()
	local all = {}
	for _, f in ipairs(castFolders()) do for _, c in ipairs(f:GetChildren()) do table.insert(all, c) end end
	for _, c in ipairs(extras:GetChildren()) do table.insert(all, c) end
	for i, c in ipairs(all) do
		if c:FindFirstChild("HumanoidRootPart") and c:GetAttribute("Rest") == nil then
			D.scale(c, 1)
			D.pose(c, CFrame.new(1000 + i * 8, -400, 0), {})
			D.face(c, "neutral")
		end
	end
end

-- ========= props / vfx =========
D.props = nil
function D.newProps()
	if D.props then D.props:Destroy() end
	D.props = Instance.new("Folder"); D.props.Name = "DirProps"; D.props.Parent = workspace
end
function D.prop(name, size, cf, col, mat, shape, parent)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.CastShadow = false
	p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent or D.props
	return p
end
D.TEX = {
	smoke = "rbxasset://textures/particles/smoke_main.dds",
	fire = "rbxasset://textures/particles/fire_main.dds",
	spark = "rbxasset://textures/particles/sparkles_main.dds",
}
function D.emitter(parent, opts)
	local e = Instance.new("ParticleEmitter")
	for k, v in pairs(opts) do e[k] = v end
	e.Parent = parent
	return e
end
function D.anchorAt(pos, size)
	local p = D.prop("FxAnchor", size or Vector3.new(0.2, 0.2, 0.2), CFrame.new(pos), C(0, 0, 0))
	p.Transparency = 1
	return p
end
local NS = NumberSequence.new
local CS = ColorSequence.new
local NSK = NumberSequenceKeypoint.new
D.NS, D.CS, D.NSK = NS, CS, NSK
function D.fog(pos, size, col, rate, opacity)
	local a = D.anchorAt(pos, size)
	return D.emitter(a, {Texture = D.TEX.smoke, Color = CS(col or C(150, 150, 155)), Size = NS({NSK(0, 6), NSK(1, 12)}),
		Transparency = NS({NSK(0, 1), NSK(0.3, 1 - (opacity or 0.18)), NSK(0.7, 1 - (opacity or 0.18)), NSK(1, 1)}),
		Lifetime = NumberRange.new(7, 11), Rate = rate or 8, Speed = NumberRange.new(0.6, 1.6), SpreadAngle = Vector2.new(180, 10),
		Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-12, 12), LightInfluence = 1, Shape = Enum.ParticleEmitterShape.Box,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, EmissionDirection = Enum.NormalId.Top, Acceleration = Vector3.new(0.3, 0.05, 0)})
end
function D.flame(part, size, col)
	local e = D.emitter(part, {Texture = D.TEX.fire, Color = CS(col or C(255, 160, 60)), Size = NS({NSK(0, size or 0.6), NSK(1, 0.05)}),
		Transparency = NS({NSK(0, 0.15), NSK(1, 1)}), Lifetime = NumberRange.new(0.25, 0.5), Rate = 40, Speed = NumberRange.new(1.5, 3),
		SpreadAngle = Vector2.new(8, 8), LightEmission = 1, LightInfluence = 0, EmissionDirection = Enum.NormalId.Top, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-90, 90)})
	e.Name = "DirFlame"
	return e
end
function D.light(part, col, range, bright, shadows)
	local l = part:FindFirstChild("DirLight") or Instance.new("PointLight")
	l.Name = "DirLight"; l.Color = col or C(255, 170, 90); l.Range = range or 14; l.Brightness = bright or 2; l.Shadows = shadows or false
	l.Parent = part
	return l
end
function D.sparks(part, col)
	return D.emitter(part, {Texture = D.TEX.spark, Color = CS(col or C(255, 190, 90), C(255, 90, 20)), Size = NS({NSK(0, 0.25), NSK(1, 0)}),
		Transparency = NS(0), Lifetime = NumberRange.new(0.3, 0.9), Rate = 0, Speed = NumberRange.new(12, 26), SpreadAngle = Vector2.new(70, 70),
		LightEmission = 1, LightInfluence = 0, Acceleration = Vector3.new(0, -45, 0), Drag = 1.5, EmissionDirection = Enum.NormalId.Front})
end
function D.dust(pos, size, col, rate)
	local a = D.anchorAt(pos, size)
	return D.emitter(a, {Texture = D.TEX.spark, Color = CS(col or C(255, 220, 180)), Size = NS({NSK(0, 0), NSK(0.5, 0.08), NSK(1, 0)}),
		Transparency = NS(0.3), Lifetime = NumberRange.new(4, 7), Rate = rate or 10, Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(180, 180),
		LightEmission = 0.6, Shape = Enum.ParticleEmitterShape.Box, ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume, Acceleration = Vector3.new(0, 0.05, 0)})
end
-- blood: simulated drops
D.BLOOD = C(105, 2, 4)
D.BLOOD_DARK = C(62, 0, 2)
-- hide/show whole sets so they never appear in the background of another location
D.hidden = {}
local hideBox = Instance.new("Folder"); hideBox.Name = "DirHidden"; hideBox.Parent = game.ReplicatedStorage
function D.hide(inst)
	if typeof(inst) == "string" then inst = workspace:FindFirstChild(inst, true) end
	if inst and inst.Parent ~= hideBox then D.hidden[inst] = inst.Parent; inst.Parent = hideBox end
end
function D.show(inst)
	if typeof(inst) == "string" then inst = hideBox:FindFirstChild(inst, true) end
	if inst and D.hidden[inst] then inst.Parent = D.hidden[inst]; D.hidden[inst] = nil end
end
function D.showAll() for inst, par in pairs(D.hidden) do inst.Parent = par end; table.clear(D.hidden) end
-- only show these top-level workspace models (others hidden); e.g. D.only({"Street", "Cast"})
function D.only(keep)
	local k = {}
	for _, n in ipairs(keep) do k[n] = true end
	for _, n in ipairs(D.CAST_FOLDERS) do k[n] = true end
	k.Camera, k.Terrain, k.DirExtras, k.DirProps = true, true, true, true
	for _, c in ipairs(workspace:GetChildren()) do if not k[c.Name] and (c:IsA("Model") or c:IsA("Folder") or c:IsA("BasePart")) and c.Name ~= "Baseplate" then D.hide(c) end end
end
-- legacy (example world)
local roomsF = workspace:FindFirstChild("RoomSet") and workspace.RoomSet:FindFirstChild("Rooms")
function D.hideRooms() if roomsF then D.hide(roomsF) end end
function D.showRooms() if roomsF then D.show(roomsF) end end
local drops = {}
function D.spurt(origin, dir, n, speed, spread, size)
	local rng = Random.new()
	for i = 1, n do
		local d = (dir.Unit + Vector3.new(rng:NextNumber(-1, 1), rng:NextNumber(-1, 1), rng:NextNumber(-1, 1)) * (spread or 0.4)).Unit
		local sz = (size or 0.22) * rng:NextNumber(0.5, 1.3)
		local p = D.prop("Drop", Vector3.new(sz, sz, sz), CFrame.new(origin), D.BLOOD, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		p.Reflectance = 0.05
		table.insert(drops, {p = p, pos = origin, vel = d * (speed or 12) * rng:NextNumber(0.6, 1.2), sz = sz})
	end
end
D.floorY = 0.5
function D.splat(pos, r, col)
	local p = D.prop("Splat", Vector3.new(0.04, r * 2, r * 2), CFrame.new(pos) * CFrame.Angles(0, 0, rad(90)), col or D.BLOOD, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	p.Reflectance = 0.04
	return p
end
function D.stepBlood(dt)
	for i = #drops, 1, -1 do
		local d = drops[i]
		d.vel = d.vel + Vector3.new(0, -50, 0) * dt
		d.pos = d.pos + d.vel * dt
		local fy = d.floor or D.floorY
		if d.pos.Y <= fy + 0.02 then
			D.splat(Vector3.new(d.pos.X, fy + 0.02 + math.random() * 0.01, d.pos.Z), d.sz * math.random(8, 15) / 10)
			d.p:Destroy(); table.remove(drops, i)
		else
			local v = d.vel.Magnitude
			d.p.Size = Vector3.new(d.sz, d.sz, d.sz + math.min(v * 0.02, 0.6))
			d.p.CFrame = CFrame.lookAt(d.pos, d.pos + d.vel)
		end
	end
end
function D.clearBlood() for _, d in ipairs(drops) do d.p:Destroy() end; table.clear(drops) end
-- growing pool
function D.pool(pos, rMax, t, grow)
	local r = rMax * D.out(t / (grow or 2))
	if not D._pools then D._pools = {} end
	local key = tostring(pos)
	local p = D._pools[key]
	if not p or not p.Parent then p = D.splat(pos, 0.05, D.BLOOD_DARK); D._pools[key] = p end
	p.Size = Vector3.new(0.05, math.max(0.1, r * 2), math.max(0.1, r * 2 * 0.8))
end

-- ========= lighting =========
local function get(class, name, parent)
	parent = parent or Lighting
	local o = parent:FindFirstChild(name)
	if not o then o = Instance.new(class); o.Name = name; o.Parent = parent end
	return o
end
D.looks = {
	ball = {Brightness = 2.4, Ambient = C(60, 55, 52), exp = 0.1, atmo = {0.05, C(60, 55, 55), C(30, 28, 30), 0}, sat = 0.05, con = 0.12},
	black = {Brightness = 1.5, Ambient = C(72, 14, 14), exp = 0.15, atmo = {0.12, C(60, 8, 8), C(25, 0, 0), 0.3}, sat = 0.05, con = 0.18, tint = C(255, 215, 210)},
	gate = {Brightness = 1.2, Ambient = C(60, 34, 40), Outdoor = C(120, 60, 60), exp = 0.45, atmo = {0.32, C(130, 50, 45), C(70, 25, 25), 1.4}, sat = -0.02, con = 0.16, tint = C(255, 222, 215)},
	-- generic presets for new projects (see guidebooks/13_Genre_Presets.md)
	day = {Brightness = 3, Ambient = C(120, 120, 125), Outdoor = C(150, 150, 160), exp = 0, atmo = {0.25, C(200, 215, 235), C(110, 130, 160), 0.5}, sat = 0.1, con = 0.08, tint = C(255, 252, 245), clock = 13},
	sunset = {Brightness = 2.2, Ambient = C(110, 80, 70), Outdoor = C(140, 95, 80), exp = 0.1, atmo = {0.3, C(255, 170, 120), C(140, 80, 70), 1}, sat = 0.15, con = 0.1, tint = C(255, 225, 200), clock = 17.6},
	night = {Brightness = 0.8, Ambient = C(40, 45, 70), Outdoor = C(55, 60, 95), exp = 0.6, atmo = {0.35, C(60, 70, 110), C(25, 30, 55), 0.8}, sat = -0.05, con = 0.15, tint = C(205, 215, 255), clock = 22},
	horror = {Brightness = 1, Ambient = C(50, 40, 45), Outdoor = C(70, 60, 65), exp = 0.45, atmo = {0.4, C(90, 70, 75), C(40, 30, 32), 1.5}, sat = -0.15, con = 0.2, tint = C(240, 225, 225)},
	mystery = {Brightness = 1.2, Ambient = C(35, 55, 70), Outdoor = C(60, 85, 100), exp = 0.4, atmo = {0.45, C(90, 120, 135), C(40, 60, 70), 1.2}, sat = -0.1, con = 0.15, tint = C(215, 235, 245)},
	comedy = {Brightness = 3.2, Ambient = C(140, 135, 130), Outdoor = C(160, 160, 165), exp = 0.1, atmo = {0.15, C(220, 230, 245), C(140, 160, 190), 0.2}, sat = 0.25, con = 0.05, tint = C(255, 250, 240), clock = 12, sun = true},
	scifi = {Brightness = 1.4, Ambient = C(30, 60, 80), Outdoor = C(40, 80, 110), exp = 0.3, atmo = {0.2, C(60, 160, 200), C(20, 60, 90), 0.6}, sat = 0.1, con = 0.18, tint = C(210, 240, 255)},
	plague = {Brightness = 1.1, Ambient = C(45, 52, 56), Outdoor = C(90, 104, 108), exp = 0.45, atmo = {0.45, C(110, 120, 112), C(60, 66, 60), 2}, sat = -0.18, con = 0.14, tint = C(228, 240, 232)},
}
D.roomTint = {Blue = C(175, 200, 255), Purple = C(220, 185, 255), Green = C(185, 248, 195), Orange = C(255, 214, 165), White = C(252, 250, 244), Violet = C(232, 205, 255)}
D.roomAmb = {Blue = C(32, 46, 100), Purple = C(70, 30, 90), Green = C(26, 76, 38), Orange = C(100, 54, 18), White = C(90, 90, 86), Violet = C(80, 50, 100)}
function D.look(name, room)
	local p = table.clone(D.looks[name])
	if room then p.tint = D.roomTint[room]; p.Ambient = D.roomAmb[room]; p.Outdoor = D.roomAmb[room] end
	Lighting.ClockTime = p.clock or 14.3; Lighting.GeographicLatitude = 80
	pcall(function() Lighting.LightingStyle = Enum.LightingStyle.Realistic end)
	Lighting.Brightness = p.Brightness
	Lighting.Ambient = p.Ambient
	Lighting.OutdoorAmbient = p.Outdoor or p.Ambient
	Lighting.EnvironmentDiffuseScale = 0.2; Lighting.EnvironmentSpecularScale = 0.35
	Lighting.GlobalShadows = true
	Lighting.ExposureCompensation = p.exp or 0.3
	local a = get("Atmosphere", "PawAtmo")
	for _, o in Lighting:GetChildren() do if o:IsA("Atmosphere") and o ~= a then o:Destroy() end end
	a.Density, a.Color, a.Decay, a.Haze, a.Glare, a.Offset = p.atmo[1], p.atmo[2], p.atmo[3], p.atmo[4], 0, 0.1
	for _, o in Lighting:GetChildren() do
		if o:IsA("ColorCorrectionEffect") or o:IsA("BloomEffect") or o:IsA("SunRaysEffect") or o:IsA("DepthOfFieldEffect") then o.Enabled = false end
	end
	local cc = get("ColorCorrectionEffect", "DirCC")
	cc.Enabled = true; cc.Saturation = p.sat or 0; cc.Contrast = p.con or 0.12; cc.Brightness = 0.02; cc.TintColor = p.tint or C(240, 240, 236)
	local sky = Lighting:FindFirstChildWhichIsA("Sky")
	if sky and not p.sun then sky.CelestialBodiesShown = false; sky.SunAngularSize = 0; sky.MoonAngularSize = 0 end
	local b = get("BloomEffect", "DirBloom")
	b.Enabled = true; b.Intensity = 0.7; b.Size = 28; b.Threshold = 1.05
	local dof = get("DepthOfFieldEffect", "DirDOF")
	dof.Enabled = false
	D.cc, D.bloom, D.dof = cc, b, dof
end
function D.setDOF(focus, near, far, inFocus)
	D.dof.Enabled = true; D.dof.FocusDistance = focus; D.dof.NearIntensity = near or 0.3; D.dof.FarIntensity = far or 0.4; D.dof.InFocusRadius = inFocus or 6
end
-- give every flame in a region real light + flicker
D.flames = {}
function D.lightFlames(root, col, range, bright)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name:find("Flame") or d.Name:find("Fire")) then
			local l = D.light(d, col or (d.Name == "BrazierFire" and C(255, 90, 60) or C(255, 170, 90)), range or (d.Name:find("Brazier") and 18 or 12), bright or 1.6)
			if not d:FindFirstChild("DirFlame") then D.flame(d, d.Size.X * 1.3, d.Color) end
			table.insert(D.flames, {l = l, b = l.Brightness, seed = math.random() * 100, p = d})
		end
	end
end
function D.flicker(t)
	for _, f in ipairs(D.flames) do
		if f.l.Parent then f.l.Brightness = f.b * (0.82 + 0.18 * noise(t * 6, f.seed) + 0.08 * sin(t * 23 + f.seed)) end
	end
end

-- ========= camera =========
-- keys: {{t, pos, look, fov}}
D.shake = 0
function D.camSet(pos, look, fov, roll)
	local cf = CFrame.lookAt(pos, look)
	cam.FieldOfView = fov or 50
	cam.CFrame = cf * CFrame.Angles(0, 0, rad((D.ORIENT == "landscape" and 0 or 90) + (roll or 0)))
end
function D.camPath(keys, t, hand, easeF)
	local pos = D.track(keys.p, t, easeF)
	local look = D.track(keys.l, t, easeF)
	local fov = keys.f and D.track(keys.f, t, easeF) or 50
	local roll = keys.r and D.track(keys.r, t, easeF) or 0
	hand = (hand or 0.15) + D.shake
	local ox = noise(t * 0.7, 1.3) * hand + noise(t * 9, 4.1) * D.shake * 0.6
	local oy = noise(t * 0.6, 7.7) * hand + noise(t * 9, 8.8) * D.shake * 0.6
	local cf = CFrame.lookAt(pos, look)
	cf = cf * CFrame.Angles(rad(oy * 2), rad(ox * 2), rad(noise(t * 0.5, 3.3) * hand * 1.5 + roll))
	if D.ORIENT == "landscape" then fov = fov * (D.LAND_FOV or 0.85) end   -- keep similar subject size in 16:9
	cam.FieldOfView = fov
	cam.CFrame = cf * CFrame.Angles(0, 0, rad(D.ORIENT == "landscape" and 0 or 90))
end

-- ========= screen gui (markers) =========
local plr = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui"); gui.Name = "DirGui"; gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 100
gui.Parent = plr:WaitForChild("PlayerGui")
local mark = Instance.new("Frame"); mark.Size = UDim2.fromScale(1, 1); mark.BorderSizePixel = 0; mark.BackgroundColor3 = C(255, 0, 255); mark.Visible = false; mark.Parent = gui
D.gui = gui
pcall(function() game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
cam.CameraType = Enum.CameraType.Scriptable

-- ========= sequencer =========
D.shots = {}
D.log = {}
function D.runOne(id, dur, tail)
	tail = tail or 0.35
	local def = D.shots[id]
	assert(def, "no shot " .. id)
	mark.Visible = true
	D.showAll()
	D.floorY = 0.5
	D.newProps(); D.clearBlood(); D._pools = {}; D.flames = {}; D.shake = 0
	for _, d in ipairs(workspace:GetDescendants()) do if d.Name == "DirLight" or d.Name == "DirFlame" then d:Destroy() end end
	D.parkAll()
	local upd = def({dur = dur})
	upd(0, 0)
	task.wait(0.25)
	upd(0, 0)
	for i = 1, 3 do RunService.RenderStepped:Wait() end
	mark.Visible = false
	local t0 = os.clock()
	local last = t0
	while true do
		local now = RunService.RenderStepped:Wait()
		local t = os.clock() - t0
		local dt = math.min(os.clock() - last, 0.1); last = os.clock()
		D.stepBlood(dt)
		D.flicker(t)
		upd(t, dt)
		if t >= dur + tail then break end
	end
	table.insert(D.log, {id, dur})
end
function D.run(list)
	D.log = {}
	D.done = false
	for _, it in ipairs(list) do D.runOne(it[1], it[2], it[3]) end
	mark.BackgroundColor3 = C(0, 255, 0); mark.Visible = true
	for i = 1, 8 do RunService.RenderStepped:Wait() end
	mark.Visible = false; mark.BackgroundColor3 = C(255, 0, 255)
	D.done = true
end
return D
