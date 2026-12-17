-- Part 2 additions (Edit mode): General Gravity + props (broom, buffering ring, flags). Run after Part 1's cast.lua.
local K = require(game.ServerStorage.CastKit)
local C = Color3.fromRGB
local M = Enum.Material
local f = workspace:FindFirstChild("Cast") or Instance.new("Folder"); f.Name = "Cast"; f.Parent = workspace
for _, n in ipairs({"Gravity"}) do local o = f:FindFirstChild(n); if o then o:Destroy() end end

local function add(m, bone, on, name, size, off, col, mat, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.Color = col; p.Material = mat or M.SmoothPlastic
	p.Anchored = true; p.CanCollide = false; p.CastShadow = true
	if shape then p.Shape = shape end
	p.CFrame = m[on].CFrame * off
	p:SetAttribute("Bone", bone)
	p.Parent = m
	return p
end
local CF, A = CFrame.new, CFrame.Angles
local r = math.rad
local OLIVE, GOLD, DARK = C(85, 95, 55), C(230, 185, 40), C(50, 56, 34)

-- GENERAL GRAVITY: olive armour, medals, giant round helmet with a star, epaulettes, moustache --
local gv = K.make("Gravity", {skin = C(225, 175, 140), shirt = OLIVE, pants = DARK, at = Vector3.new(-60, 3, 0)}, "Cast")
add(gv, "head", "Head", "Helmet", Vector3.new(2.1, 1.2, 2.1), CF(0, 0.55, 0.05), OLIVE, M.Metal, Enum.PartType.Ball)
add(gv, "head", "Head", "Brim", Vector3.new(2.3, 0.12, 2.3), CF(0, 0.22, 0), DARK, M.Metal, Enum.PartType.Cylinder).CFrame = gv.Head.CFrame * CF(0, 0.22, 0) * A(0, 0, r(90))
add(gv, "head", "Head", "Star", Vector3.new(0.45, 0.45, 0.06), CF(0, 0.75, -1.02) * A(0, 0, r(45)), GOLD, M.Neon)
add(gv, "head", "Head", "Moustache", Vector3.new(0.6, 0.12, 0.06), CF(0, -0.18, -0.61), C(60, 40, 25))
for _, sx in ipairs({-1, 1}) do
	add(gv, sx > 0 and "armR1" or "armL1", sx > 0 and "RightUpperArm" or "LeftUpperArm", "Epaulette", Vector3.new(1.2, 0.25, 1.2), CF(0, 0.55, 0), GOLD, M.Metal)
	for k = -1, 1 do
		add(gv, sx > 0 and "armR1" or "armL1", sx > 0 and "RightUpperArm" or "LeftUpperArm", "Fringe", Vector3.new(0.12, 0.35, 0.12), CF(0.45 * sx, 0.3, k * 0.35), GOLD, M.Metal)
	end
end
add(gv, "body", "UpperTorso", "Chest", Vector3.new(2.15, 1.7, 1.2), CF(0, 0.05, 0), OLIVE, M.Metal)
for row = 0, 1 do
	for col = 0, 3 do
		add(gv, "body", "UpperTorso", "Medal", Vector3.new(0.22, 0.28, 0.05), CF(-0.75 + col * 0.24, 0.35 - row * 0.4, -0.63),
			({GOLD, C(200, 30, 40), C(40, 90, 200), GOLD})[col + 1], M.Metal)
	end
end
add(gv, "body", "UpperTorso", "Sash", Vector3.new(0.3, 2.0, 0.05), CF(0.35, 0, -0.63) * A(0, 0, r(35)), C(170, 20, 30))
add(gv, "body", "LowerTorso", "Belt", Vector3.new(2.15, 0.35, 1.2), CF(0, 0.15, 0), C(40, 30, 20))
add(gv, "body", "LowerTorso", "Buckle", Vector3.new(0.4, 0.3, 0.05), CF(0, 0.15, -0.62), GOLD, M.Metal)
for _, s in ipairs({{"legR3", "RightFoot"}, {"legL3", "LeftFoot"}}) do add(gv, s[1], s[2], "Boot", Vector3.new(0.8, 0.6, 1.2), CF(0, 0.1, -0.05), C(30, 25, 20), M.SmoothPlastic) end
K.finish(gv)

-- props folder (the Director clones/positions these in shots) ------------------------------------
local P = workspace:FindFirstChild("Props2") or Instance.new("Folder"); P.Name = "Props2"; P.Parent = workspace
P:ClearAllChildren()
local function prop(name, size, col, mat, parent)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = col; p.Material = mat or M.SmoothPlastic
	p.Anchored = true; p.CanCollide = false; p.CFrame = CFrame.new(0, -200, 0); p.Parent = parent or P; return p
end
local broom = Instance.new("Model"); broom.Name = "Broom"; broom.Parent = P
local stick = prop("Stick", Vector3.new(0.15, 4.2, 0.15), C(150, 110, 60), M.Wood, broom)
local head = prop("Bristles", Vector3.new(1.3, 0.6, 0.35), C(200, 170, 80), M.Fabric, broom)
head.CFrame = stick.CFrame * CFrame.new(0, -2.3, 0)
broom.PrimaryPart = stick
-- buffering ring: 8 dots in a circle
local ring = Instance.new("Model"); ring.Name = "Buffer"; ring.Parent = P
local hub = prop("Hub", Vector3.new(0.1, 0.1, 0.1), C(255, 255, 255), M.Neon, ring); hub.Transparency = 1
for i = 0, 7 do
	local a = i / 8 * math.pi * 2
	local d = prop("Dot" .. i, Vector3.new(0.45, 0.45, 0.45), C(35, 40, 55), M.SmoothPlastic, ring)
	d.Shape = Enum.PartType.Ball; d.Transparency = i / 9
	d.CFrame = hub.CFrame * CFrame.new(math.cos(a) * 1.1, math.sin(a) * 1.1, 0)
end
ring.PrimaryPart = hub
-- two flags on poles outside the store (street side, x < 0)
local O = Vector3.new(4, 1.8, 205)
for i, z in ipairs({-10, 10}) do
	local pole = prop("FlagPole", Vector3.new(0.25, 14, 0.25), C(200, 200, 205), M.Metal)
	pole.CFrame = CFrame.new(O + Vector3.new(-14, 7, z))
	local fl = prop("Flag", Vector3.new(0.08, 2.6, 4.2), i == 1 and OLIVE or C(170, 20, 30), M.Fabric)
	fl.CFrame = CFrame.new(O + Vector3.new(-14, 12.5, z + 2.2))
	local st = prop("FlagStar", Vector3.new(0.1, 1.0, 1.0), GOLD, M.Neon)
	st.CFrame = fl.CFrame * CFrame.Angles(math.rad(45), 0, 0)
end
return "Gravity + props ok: " .. #gv:GetDescendants()
