-- Cast for The Sub-Human League Part 1 (Edit mode). Costume parts are welded by pose group via the "Bone" attribute.
local K = require(game.ServerStorage.CastKit)
local C = Color3.fromRGB
local M = Enum.Material
local f = workspace:FindFirstChild("Cast") or Instance.new("Folder"); f.Name = "Cast"; f.Parent = workspace
for _, n in ipairs({"Havoc", "Velocity", "Cashier", "Shopper1", "Shopper2", "Shopper3"}) do local o = f:FindFirstChild(n); if o then o:Destroy() end end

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

-- LORD HAVOC: black armour, huge spiked red cape, red glowing eyes, horned helm ---------------
local hv = K.make("Havoc", {skin = C(215, 205, 200), shirt = C(25, 22, 28), pants = C(30, 26, 32), at = Vector3.new(-40, 3, 0)}, "Cast")
add(hv, "cape", "UpperTorso", "Cape", Vector3.new(2.6, 4.6, 0.15), CF(0, -1.55, 0.62) * A(r(-6), 0, 0), C(170, 10, 20), M.Fabric)
add(hv, "cape", "UpperTorso", "CapeLining", Vector3.new(2.5, 4.5, 0.05), CF(0, -1.55, 0.53) * A(r(-6), 0, 0), C(20, 10, 12), M.Fabric)
add(hv, "body", "UpperTorso", "Collar", Vector3.new(2.9, 1.3, 0.25), CF(0, 0.95, 0.55) * A(r(-25), 0, 0), C(170, 10, 20), M.Fabric)
for _, s in ipairs({{"armR1", "RightUpperArm", 1}, {"armL1", "LeftUpperArm", -1}}) do
	add(hv, s[1], s[2], "Pauldron", Vector3.new(1.3, 0.55, 1.3), CF(0, 0.5, 0), C(40, 36, 44), M.Metal)
	for k = -1, 1 do
		add(hv, s[1], s[2], "Spike", Vector3.new(0.25, 0.8, 0.25), CF(0.25 * s[3], 1.05, k * 0.4) * A(0, 0, r(-20 * s[3])), C(200, 20, 30), M.Metal)
	end
end
add(hv, "body", "UpperTorso", "ChestPlate", Vector3.new(1.6, 1.2, 0.15), CF(0, 0.15, -0.55), C(45, 40, 50), M.Metal)
add(hv, "body", "UpperTorso", "Emblem", Vector3.new(0.6, 0.6, 0.05), CF(0, 0.2, -0.64) * A(0, 0, r(45)), C(220, 20, 30), M.Neon)
add(hv, "body", "LowerTorso", "Belt", Vector3.new(2.1, 0.35, 1.15), CF(0, 0.15, 0), C(170, 10, 20), M.SmoothPlastic)
add(hv, "head", "Head", "Helm", Vector3.new(1.35, 0.55, 1.35), CF(0, 0.55, 0.02), C(30, 26, 34), M.Metal)
for _, sx in ipairs({-1, 1}) do
	add(hv, "head", "Head", "Horn", Vector3.new(0.25, 1.0, 0.25), CF(0.55 * sx, 1.05, 0) * A(0, 0, r(-28 * sx)), C(200, 20, 30), M.Metal)
	local e = add(hv, "head", "Head", "Eye", Vector3.new(0.22, 0.12, 0.05), CF(0.22 * sx, 0.12, -0.6), C(255, 30, 30), M.Neon)
	local l = Instance.new("PointLight"); l.Color = C(255, 40, 40); l.Range = 4; l.Brightness = 1.5; l.Parent = e
end
K.finish(hv)

-- VELOCITY: neon yellow + blue suit, lightning emblem, goggles, spiky blond hair, short blue cape --
local ve = K.make("Velocity", {skin = C(236, 190, 150), shirt = C(255, 220, 30), pants = C(30, 90, 220), at = Vector3.new(-50, 3, 0)}, "Cast")
add(ve, "cape", "UpperTorso", "Cape", Vector3.new(2.3, 3.4, 0.12), CF(0, -1.05, 0.6) * A(r(-5), 0, 0), C(30, 90, 220), M.Fabric)
for i, seg in ipairs({{-0.15, 0.55, 20}, {0.12, 0.15, -25}, {-0.1, -0.25, 20}}) do
	add(ve, "body", "UpperTorso", "Bolt", Vector3.new(0.28, 0.55, 0.05), CF(seg[1], seg[2], -0.6) * A(0, 0, r(seg[3])), C(30, 90, 220), M.Neon)
end
add(ve, "body", "LowerTorso", "Belt", Vector3.new(2.1, 0.3, 1.15), CF(0, 0.15, 0), C(30, 90, 220), M.SmoothPlastic)
for _, s in ipairs({{"armR3", "RightHand"}, {"armL3", "LeftHand"}}) do add(ve, s[1], s[2], "Glove", Vector3.new(0.55, 0.6, 0.55), CF(0, 0.05, 0), C(30, 90, 220), M.SmoothPlastic) end
for _, s in ipairs({{"legR3", "RightFoot"}, {"legL3", "LeftFoot"}}) do add(ve, s[1], s[2], "Boot", Vector3.new(0.75, 0.5, 1.15), CF(0, 0.05, -0.05), C(30, 90, 220), M.SmoothPlastic) end
add(ve, "head", "Head", "GogBand", Vector3.new(1.25, 0.22, 1.25), CF(0, 0.3, 0), C(40, 40, 45), M.SmoothPlastic)
for _, sx in ipairs({-1, 1}) do
	add(ve, "head", "Head", "Lens", Vector3.new(0.4, 0.32, 0.12), CF(0.25 * sx, 0.32, -0.62), C(120, 220, 255), M.Glass)
end
for k = -2, 2 do
	add(ve, "head", "Head", "Hair", Vector3.new(0.3, 0.7, 0.3), CF(k * 0.22, 0.75, 0.1 + math.abs(k) * 0.05) * A(r(25), 0, r(-k * 12)), C(250, 220, 90), M.SmoothPlastic)
end
add(ve, "head", "Head", "HairCap", Vector3.new(1.22, 0.3, 1.22), CF(0, 0.5, 0.05), C(250, 220, 90), M.SmoothPlastic)
K.finish(ve)

-- CASHIER: green apron, cap, name tag; always bored ------------------------------------------------
local ca = K.make("Cashier", {skin = C(150, 100, 70), shirt = C(235, 235, 230), pants = C(50, 50, 60), at = Vector3.new(-60, 3, 0)}, "Cast")
add(ca, "body", "UpperTorso", "Apron", Vector3.new(1.9, 1.7, 0.1), CF(0, -0.15, -0.55), C(40, 150, 80), M.Fabric)
add(ca, "body", "LowerTorso", "ApronLow", Vector3.new(1.95, 1.1, 0.1), CF(0, -0.5, -0.58), C(40, 150, 80), M.Fabric)
add(ca, "body", "UpperTorso", "Tag", Vector3.new(0.45, 0.22, 0.05), CF(0.45, 0.35, -0.62), C(255, 255, 255), M.SmoothPlastic)
add(ca, "head", "Head", "Cap", Vector3.new(1.25, 0.35, 1.25), CF(0, 0.6, 0.02), C(40, 150, 80), M.SmoothPlastic)
add(ca, "head", "Head", "Brim", Vector3.new(1.1, 0.1, 0.6), CF(0, 0.45, -0.75), C(40, 150, 80), M.SmoothPlastic)
K.finish(ca)

-- SHOPPERS ------------------------------------------------------------------------------------
local shoppers = {
	{"Shopper1", C(240, 200, 170), C(230, 120, 160), C(70, 90, 140)},
	{"Shopper2", C(110, 75, 55), C(90, 170, 220), C(200, 190, 160)},
	{"Shopper3", C(225, 180, 140), C(250, 150, 60), C(40, 40, 50)},
}
for i, s in ipairs(shoppers) do
	local m = K.make(s[1], {skin = s[2], shirt = s[3], pants = s[4], at = Vector3.new(-70 - i * 8, 3, 0)}, "Cast")
	if i == 2 then  -- headphones
		add(m, "head", "Head", "Band", Vector3.new(1.4, 0.15, 0.25), CF(0, 0.68, 0), C(30, 30, 35), M.SmoothPlastic)
		for _, sx in ipairs({-1, 1}) do add(m, "head", "Head", "Cup", Vector3.new(0.25, 0.55, 0.55), CF(0.68 * sx, 0.05, 0), C(230, 40, 60), M.SmoothPlastic) end
	elseif i == 1 then
		add(m, "head", "Head", "Hair", Vector3.new(1.3, 0.5, 1.3), CF(0, 0.5, 0.08), C(90, 50, 30), M.SmoothPlastic)
		add(m, "head", "Head", "Bun", Vector3.new(0.6, 0.6, 0.6), CF(0, 0.95, 0.35), C(90, 50, 30), M.SmoothPlastic, Enum.PartType.Ball)
	else
		add(m, "head", "Head", "Beanie", Vector3.new(1.3, 0.55, 1.3), CF(0, 0.55, 0.03), C(60, 120, 70), M.Fabric)
	end
	K.finish(m)
end
return "cast ok: " .. #f:GetChildren()
