-- Part 3 additions (Edit mode): Kid, two cops, props (basket, tickets, drink, police light bar, car) and street dressing
-- (grass planter + bushes, zebra crossing, walk sign). Run after Part 1's cast.lua and Part 2's cast2.lua.
local K = require(game.ServerStorage.CastKit)
local C = Color3.fromRGB
local M = Enum.Material
local f = workspace:FindFirstChild("Cast") or Instance.new("Folder"); f.Name = "Cast"; f.Parent = workspace
for _, n in ipairs({"Kid", "Cop1", "Cop2"}) do local o = f:FindFirstChild(n); if o then o:Destroy() end end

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
local O = Vector3.new(4, 1.8, 205)

-- KID: plain default-style colours (the editor shots scale him to ~0.55) ----------------------------
local kid = K.make("Kid", {skin = C(245, 205, 75), shirt = C(30, 120, 200), pants = C(40, 150, 60), at = Vector3.new(-70, 3, 0)}, "Cast")
K.finish(kid)

-- COPS: navy uniform, peaked cap, gold badge, belt --------------------------------------------------
local NAVY, GOLD = C(25, 35, 70), C(230, 185, 40)
for i, skin in ipairs({C(230, 185, 150), C(120, 80, 55)}) do
	local cp = K.make("Cop" .. i, {skin = skin, shirt = C(40, 60, 120), pants = NAVY, at = Vector3.new(-80 - i * 8, 3, 0)}, "Cast")
	add(cp, "head", "Head", "Cap", Vector3.new(1.35, 0.45, 1.35), CF(0, 0.62, 0), NAVY)
	add(cp, "head", "Head", "CapBand", Vector3.new(1.38, 0.12, 1.38), CF(0, 0.45, 0), C(15, 15, 20))
	add(cp, "head", "Head", "Peak", Vector3.new(1.1, 0.08, 0.5), CF(0, 0.42, -0.8) * A(r(-12), 0, 0), C(15, 15, 20))
	add(cp, "head", "Head", "CapBadge", Vector3.new(0.3, 0.3, 0.05), CF(0, 0.62, -0.69), GOLD, M.Metal)
	add(cp, "body", "UpperTorso", "Badge", Vector3.new(0.3, 0.35, 0.05), CF(-0.5, 0.35, -0.53), GOLD, M.Metal)
	add(cp, "body", "UpperTorso", "Pocket", Vector3.new(0.5, 0.4, 0.05), CF(0.5, 0.3, -0.53), C(30, 45, 95))
	add(cp, "body", "LowerTorso", "Belt", Vector3.new(2.05, 0.3, 1.1), CF(0, 0.15, 0), C(20, 20, 25))
	add(cp, "body", "LowerTorso", "Radio", Vector3.new(0.3, 0.5, 0.25), CF(0.9, 0.1, -0.5), C(20, 20, 25))
	K.finish(cp)
end

-- props the shots place ------------------------------------------------------------------------------
local P = workspace:FindFirstChild("Props3") or Instance.new("Folder"); P.Name = "Props3"; P.Parent = workspace
P:ClearAllChildren()
local AWAY = CFrame.new(0, -200, 0)
local function prop(name, size, col, mat, parent, cf)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.Color = col; p.Material = mat or M.SmoothPlastic
	p.Anchored = true; p.CanCollide = false; p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.CFrame = cf or AWAY; p.Parent = parent or P; return p
end
local function model(name, parts, primary)
	local m = Instance.new("Model"); m.Name = name; m.Parent = P
	for _, p in ipairs(parts) do p.Parent = m end
	m.PrimaryPart = primary or parts[1]
	return m
end
-- basket (pivot = handle top)
do
	local h = prop("Handle", Vector3.new(0.12, 0.12, 1.4), C(200, 30, 40))
	local b = prop("Bin", Vector3.new(1.3, 0.8, 1.6), C(220, 40, 50)); b.CFrame = h.CFrame * CF(0, -0.75, 0)
	local g = prop("Goods", Vector3.new(0.9, 0.5, 1.2), C(240, 230, 200)); g.CFrame = h.CFrame * CF(0, -0.4, 0)
	local mk = prop("Milk", Vector3.new(0.45, 0.8, 0.45), C(250, 250, 250)); mk.CFrame = h.CFrame * CF(0.2, -0.25, 0.3)
	model("Basket", {h, b, g, mk})
end
-- tickets (white slips with a red stripe)
for i = 1, 2 do
	local t = prop("Slip", Vector3.new(0.7, 1.0, 0.04), C(250, 250, 245))
	local s = prop("Stripe", Vector3.new(0.7, 0.18, 0.05), C(210, 30, 40)); s.CFrame = t.CFrame * CF(0, 0.35, 0)
	local l = prop("Lines", Vector3.new(0.5, 0.35, 0.05), C(150, 150, 160)); l.CFrame = t.CFrame * CF(0, -0.1, 0)
	model("Ticket" .. i, {t, s, l})
end
-- drink: cup + straw (pivot = cup centre)
do
	local cup = prop("Cup", Vector3.new(0.5, 0.8, 0.5), C(230, 40, 60), M.SmoothPlastic); cup.Shape = Enum.PartType.Cylinder
	cup.Size = Vector3.new(0.8, 0.5, 0.5); cup.CFrame = AWAY * A(0, 0, r(90))
	local lid = prop("Lid", Vector3.new(0.1, 0.55, 0.55), C(250, 250, 250)); lid.Shape = Enum.PartType.Cylinder; lid.CFrame = cup.CFrame * CF(0.42, 0, 0)
	local straw = prop("Straw", Vector3.new(0.08, 0.8, 0.08), C(255, 220, 40)); straw.CFrame = AWAY * CF(0, 0.7, 0) * A(0, 0, r(10))
	model("Drink", {cup, lid, straw})
end
-- police light bar: red + blue neon halves with point lights
do
	local base = prop("Base", Vector3.new(0.4, 0.3, 3.2), C(20, 20, 25))
	local red = prop("Red", Vector3.new(0.5, 0.35, 1.5), C(255, 30, 40), M.Neon); red.CFrame = base.CFrame * CF(0, 0.3, -0.8)
	local blue = prop("Blue", Vector3.new(0.5, 0.35, 1.5), C(40, 90, 255), M.Neon); blue.CFrame = base.CFrame * CF(0, 0.3, 0.8)
	for _, p in ipairs({red, blue}) do local l = Instance.new("PointLight"); l.Color = p.Color; l.Range = 30; l.Brightness = 4; l.Parent = p end
	model("PoliceBar", {base, red, blue})
end
-- car: a copy of the city kit's white sedan
do
	local src = workspace.City_Template.Vehicles:FindFirstChild("Sedan (white)")
	if src then
		local car = src:Clone(); car.Name = "Car"
		for _, d in ipairs(car:GetDescendants()) do
			if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end
			if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("VehicleSeat") then pcall(function() d.Disabled = true end) end
		end
		car.Parent = P
		car:PivotTo(AWAY)
	end
end

-- street dressing (static) ----------------------------------------------------------------------------
local S = workspace.QuikMart:FindFirstChild("Street3") or Instance.new("Model"); S.Name = "Street3"; S.Parent = workspace.QuikMart
S:ClearAllChildren()
local function st(name, size, cf, col, mat, shape)
	local p = prop(name, size, col, mat, S, cf); if shape then p.Shape = shape end; p.CastShadow = true; return p
end
-- grass planter between the doors and the street: x -12..-17, z -7..5
st("PlanterRim", Vector3.new(5.6, 0.5, 12.6), CF(O + Vector3.new(-14.5, 0.25, -1)), C(150, 145, 140), M.Concrete)
st("Grass", Vector3.new(5, 0.52, 12), CF(O + Vector3.new(-14.5, 0.27, -1)), C(80, 160, 60), M.Grass)
for i, b in ipairs({{-13.4, -5.6, 1.6}, {-15.6, -3.0, 1.9}, {-13.6, 2.2, 1.7}, {-15.5, 3.9, 1.5}}) do
	st("Bush" .. i, Vector3.new(b[3], b[3] * 0.85, b[3]), CF(O + Vector3.new(b[1], 0.5 + b[3] * 0.35, b[2])), C(50, 120, 45), M.Grass, Enum.PartType.Ball)
end
-- zebra crossing across the road at z 30 (road x -34..-80, road top y -0.7)
for i = 0, 8 do
	st("Zebra" .. i, Vector3.new(2.4, 0.06, 6), CF(O + Vector3.new(-37 - i * 4.6, -0.68, 30)), C(245, 245, 245), M.SmoothPlastic)
end
-- walk sign at the kerb
local pole = st("SignPole", Vector3.new(0.3, 9, 0.3), CF(O + Vector3.new(-33, 4.5, 25.5)), C(60, 60, 65), M.Metal)
local box = st("SignBox", Vector3.new(1.6, 1.6, 1.0), CF(O + Vector3.new(-33, 8, 25.5)) * A(0, r(-90), 0), C(30, 30, 30), M.Metal)
local walk = st("Walk", Vector3.new(1.2, 1.2, 0.05), box.CFrame * CF(0, 0, -0.53), C(240, 240, 240), M.Neon)
local hand = st("Hand", Vector3.new(1.2, 1.2, 0.05), box.CFrame * CF(0, 0, -0.53), C(255, 80, 30), M.Neon)
hand.Transparency = 1
return "Part 3 cast + props ok: kid/cops " .. #kid:GetDescendants() .. ", props " .. #P:GetChildren() .. ", street " .. #S:GetChildren()
