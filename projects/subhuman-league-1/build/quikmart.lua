-- QUIK-MART (original corner store) for The Sub-Human League. Run in Edit (fetched over local http).
-- Local frame: origin = front-left-bottom middle; +x goes INTO the store (front wall at x=0, faces -x = the road),
-- z = across the store front (-20..20), y = up from sidewalk top.
local S = require(game.ServerStorage.SetKit)
local C = S.C
local M = Enum.Material
local ORIGIN = Vector3.new(4, 1.8, 205)
local old = workspace:FindFirstChild("QuikMart"); if old then old:Destroy() end
local set = S.set("QuikMart", ORIGIN)
local W, D, H = 40, 32, 15          -- width (z), depth (x), height
local CREAM, RED, YEL, GREY = C(246, 236, 214), C(214, 40, 48), C(255, 205, 40), C(70, 72, 80)

local function P(name, size, pos, col, mat, opts)
	local cyl = opts and opts.Shape == Enum.PartType.Cylinder
	if cyl then size = Vector3.new(size.Y, size.X, size.Z) end  -- stand cylinders upright
	return S.part(set, name, size, CFrame.new(pos) * (cyl and CFrame.Angles(0, 0, math.rad(90)) or CFrame.new()), col, mat or M.SmoothPlastic, opts)
end
local function label(part, face, text, col, bg, font)
	local g = Instance.new("SurfaceGui"); g.Face = face; g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; g.PixelsPerStud = 40
	g.LightInfluence = 0.4; g.Parent = part
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = bg and 0 or 1
	if bg then t.BackgroundColor3 = bg end
	t.Text = text; t.TextScaled = true; t.TextColor3 = col; t.Font = font or Enum.Font.GothamBlack; t.Parent = g
	return t
end

-- shell ---------------------------------------------------------------------------------
P("Floor", Vector3.new(D, 0.4, W), Vector3.new(D / 2, 0.2, 0), C(236, 236, 232), M.Marble)
for i = 0, 7 do  -- checker tile stripes
	P("Tile", Vector3.new(D - 1, 0.05, 2.5), Vector3.new(D / 2, 0.42, -W / 2 + 2.5 + i * 5), C(205, 210, 220), M.SmoothPlastic)
end
P("Ceiling", Vector3.new(D, 0.6, W), Vector3.new(D / 2, H + 0.3, 0), C(240, 240, 240))
P("Roof", Vector3.new(D + 2, 1, W + 2), Vector3.new(D / 2, H + 1.1, 0), GREY, M.Concrete)
P("WallBack", Vector3.new(0.8, H, W), Vector3.new(D, H / 2, 0), CREAM, M.Plaster)
P("WallN", Vector3.new(D, H, 0.8), Vector3.new(D / 2, H / 2, -W / 2), CREAM, M.Plaster)
P("WallS", Vector3.new(D, H, 0.8), Vector3.new(D / 2, H / 2, W / 2), CREAM, M.Plaster)
-- red and yellow stripe band outside, all round
for _, z in ipairs({-W / 2 - 0.45, W / 2 + 0.45}) do
	P("Stripe", Vector3.new(D, 1.2, 0.1), Vector3.new(D / 2, 10.6, z), RED, M.SmoothPlastic)
	P("Stripe2", Vector3.new(D, 0.5, 0.1), Vector3.new(D / 2, 9.7, z), YEL, M.SmoothPlastic)
end

-- front wall (x = 0): pillars, window glass, sliding auto doors (centre), PULL door (z = +13)
local FW = 0.6
P("FrontHeader", Vector3.new(FW, 4, W), Vector3.new(0, H - 2, 0), CREAM, M.Plaster)
P("FrontBase", Vector3.new(FW, 1.4, W), Vector3.new(0, 0.7, 0), GREY, M.Concrete)
for _, z in ipairs({-W / 2 + 0.6, -4.2, 4.2, 9.7, 16.3, W / 2 - 0.6}) do
	P("Pillar", Vector3.new(FW + 0.2, H - 4, 1.2), Vector3.new(0, (H - 4) / 2, z), GREY, M.Metal)
end
local GLASS = {Transparency = 0.75, Reflectance = 0.15, CanCollide = false, CastShadow = false}
P("WindowL", Vector3.new(0.2, H - 5.4, 15), Vector3.new(0, 1.4 + (H - 5.4) / 2, -12.1), C(200, 230, 255), M.Glass, GLASS)
P("WindowR", Vector3.new(0.2, H - 5.4, 5.4), Vector3.new(0, 1.4 + (H - 5.4) / 2, 7), C(200, 230, 255), M.Glass, GLASS)
P("WindowR2", Vector3.new(0.2, H - 5.4, 3.5), Vector3.new(0, 1.4 + (H - 5.4) / 2, 18.1), C(200, 230, 255), M.Glass, GLASS)
P("DoorTrack", Vector3.new(0.8, 0.5, 8.4), Vector3.new(0, H - 4.25, 0), C(150, 150, 155), M.Metal)
-- the two sliding panels (shots slide them along z: DoorL to -z, DoorR to +z)
for i, z in ipairs({-2.05, 2.05}) do
	local d = P(i == 1 and "DoorL" or "DoorR", Vector3.new(0.25, H - 4.6, 4.1), Vector3.new(0, 0.1 + (H - 4.6) / 2, z), C(200, 230, 255), M.Glass, GLASS)
	d:SetAttribute("ClosedZ", z)
	P(d.Name .. "Frame", Vector3.new(0.35, H - 4.6, 0.25), Vector3.new(0, 0.1 + (H - 4.6) / 2, z + (i == 1 and 2 or -2)), C(150, 150, 155), M.Metal)
end
-- PULL door (manual, hinged at z = 10.3)
local pd = P("PullDoor", Vector3.new(0.25, 9.8, 5.9), Vector3.new(-0.05, 1.4 + 4.9, 13), C(200, 230, 255), M.Glass, GLASS)
local handle = P("PullHandle", Vector3.new(0.4, 2.2, 0.3), Vector3.new(-0.4, 5.5, 15.2), C(190, 190, 195), M.Metal)
local sign = P("PullSign", Vector3.new(0.05, 1.3, 2.8), Vector3.new(-0.2, 7.6, 13), C(255, 255, 255), M.SmoothPlastic)
label(sign, Enum.NormalId.Left, "PULL", C(200, 20, 30), C(255, 255, 255))
label(sign, Enum.NormalId.Right, "PUSH", C(200, 20, 30), C(255, 255, 255))
P("PullDoorTop", Vector3.new(FW, 1.4, 6.6), Vector3.new(0, 1.4 + 9.8 + 0.7, 13), GREY, M.Metal)

-- big sign + awning ------------------------------------------------------------------------
local board = P("SignBoard", Vector3.new(0.6, 3.4, 26), Vector3.new(-0.7, H - 2, 0), RED, M.SmoothPlastic)
label(board, Enum.NormalId.Left, "QUIK-MART", C(255, 240, 120))
P("SignTrim", Vector3.new(0.7, 0.4, 26.6), Vector3.new(-0.75, H - 3.85, 0), YEL, M.Neon)
P("SignTrim2", Vector3.new(0.7, 0.4, 26.6), Vector3.new(-0.75, H - 0.15, 0), YEL, M.Neon)
local open = P("OpenSign", Vector3.new(0.1, 1.4, 4), Vector3.new(0.3, 8.6, -12), C(30, 10, 10), M.SmoothPlastic)
label(open, Enum.NormalId.Left, "OPEN 24/7", C(255, 60, 70), nil, Enum.Font.Arcade)
local hrs = P("PosterA", Vector3.new(0.05, 3, 2.4), Vector3.new(0.25, 4.5, -16), C(255, 230, 60), M.SmoothPlastic)
label(hrs, Enum.NormalId.Left, "FIZZ\n2 for $3", C(200, 20, 30), C(255, 230, 60))

-- interior lights (fluorescent strips) ---------------------------------------------------
for _, x in ipairs({7, 16, 25}) do
	for _, z in ipairs({-11, 0, 11}) do
		local l = P("Fluoro", Vector3.new(5, 0.25, 0.9), Vector3.new(x, H - 0.15, z), C(245, 250, 255), M.Neon)
		local s = Instance.new("SurfaceLight"); s.Face = Enum.NormalId.Bottom; s.Angle = 120; s.Range = 18; s.Brightness = 1.4
		s.Color = C(250, 250, 255); s.Shadows = false; s.Parent = l
	end
end

-- counter (front-left, cashier stands behind it at z = -17) --------------------------------
P("Counter", Vector3.new(9, 2.75, 3), Vector3.new(6.5, 1.775, -13.5), C(170, 40, 45), M.SmoothPlastic)
P("CounterTop", Vector3.new(9.4, 0.3, 3.4), Vector3.new(6.5, 3.3, -13.5), C(230, 230, 225), M.Marble)
P("Register", Vector3.new(1.6, 1.2, 1.8), Vector3.new(5, 4.05, -13.5), C(45, 45, 50), M.SmoothPlastic)
P("RegisterScreen", Vector3.new(0.2, 0.9, 1.4), Vector3.new(5.4, 5.05, -13.9), C(30, 140, 90), M.Neon)
P("Drawer", Vector3.new(1.4, 0.45, 1.6), Vector3.new(3.8, 3.65, -13.5), C(55, 55, 60), M.SmoothPlastic)
for i = 1, 4 do
	P(i == 1 and "Dollar" or "DollarStack", Vector3.new(0.6, 0.04, 1.2), Vector3.new(3.8, 3.89 + i * 0.01, -14.1 + i * 0.3), C(120, 175, 110), M.SmoothPlastic)
end
P("NapkinBox", Vector3.new(0.8, 0.6, 0.9), Vector3.new(8.5, 3.75, -13.2), C(240, 240, 240), M.SmoothPlastic)
P("Napkin", Vector3.new(0.7, 0.03, 0.7), Vector3.new(9.6, 3.48, -12.6), C(252, 252, 252), M.Fabric)
for i = 1, 6 do  -- FIZZ cans stacked on the counter end
	P("Fizz", Vector3.new(0.45, 0.8, 0.45), Vector3.new(9.6 + (i % 2) * 0.55, 3.87, -14.5 + math.floor((i - 1) / 2) * 0.55), C(230, 40, 60), M.Metal, {Shape = Enum.PartType.Cylinder})
end
P("BackShelf", Vector3.new(9, 8, 1.2), Vector3.new(6.5, 4, -19.3), C(120, 80, 50), M.WoodPlanks)

-- aisles: 3 double shelves running into the store ------------------------------------------
local prodCols = {C(230, 60, 60), C(60, 140, 230), C(250, 200, 50), C(80, 190, 90), C(240, 130, 40), C(180, 80, 200), C(250, 250, 250)}
local rng = Random.new(3)
for ai, z in ipairs({-3, 5, 13}) do
	local x0, len = 12, 15
	P("Aisle" .. ai, Vector3.new(len, 7, 2.2), Vector3.new(x0 + len / 2, 3.5 + 0.4, z), C(200, 205, 210), M.Metal)
	for lvl = 0, 3 do
		P("ShelfLip", Vector3.new(len, 0.15, 3.0), Vector3.new(x0 + len / 2, 1.2 + lvl * 1.7, z), C(170, 175, 180), M.Metal)
		for bx = 0, len - 1.2, 1.2 do
			local col = prodCols[rng:NextInteger(1, #prodCols)]
			for _, side in ipairs({-1, 1}) do
				P("Product", Vector3.new(0.9, 1.1, 0.5), Vector3.new(x0 + 0.6 + bx, 1.85 + lvl * 1.7, z + side * 1.25), col, M.SmoothPlastic)
			end
		end
	end
end

-- spinning chip rack (shots rotate the "ChipRack" model around its pole) ---------------------
local rack = Instance.new("Model"); rack.Name = "ChipRack"; rack.Parent = set
local pole = S.part(rack, "Pole", Vector3.new(0.4, 7, 0.4), CFrame.new(ORIGIN + Vector3.new(7, 3.9, 3)), C(150, 150, 155), M.Metal)
rack.PrimaryPart = pole
local base = S.part(rack, "RackBase", Vector3.new(2.6, 0.3, 2.6), CFrame.new(ORIGIN + Vector3.new(7, 0.55, 3)), C(150, 150, 155), M.Metal, {Shape = Enum.PartType.Cylinder})
base.CFrame = base.CFrame * CFrame.Angles(0, 0, math.rad(90))
local chipCols = {C(250, 200, 30), C(230, 40, 40), C(40, 120, 230), C(60, 180, 70), C(240, 120, 30)}
for lvl = 0, 3 do
	for k = 0, 7 do
		local a = k / 8 * math.pi * 2
		local p = ORIGIN + Vector3.new(7 + math.cos(a) * 1.15, 2.2 + lvl * 1.55, 3 + math.sin(a) * 1.15)
		S.part(rack, "ChipBag", Vector3.new(0.9, 1.25, 0.25), CFrame.lookAt(p, Vector3.new(ORIGIN.X + 7, p.Y, ORIGIN.Z + 3)), chipCols[(k + lvl) % #chipCols + 1], M.SmoothPlastic)
	end
end
local topSign = S.part(rack, "RackSign", Vector3.new(2, 0.9, 0.1), CFrame.new(ORIGIN + Vector3.new(7, 7.7, 3)), YEL, M.SmoothPlastic)
label(topSign, Enum.NormalId.Front, "CHIPS!", RED)
label(topSign, Enum.NormalId.Back, "CHIPS!", RED)

-- milk fridge on the back wall ---------------------------------------------------------------
P("Fridge", Vector3.new(2.5, 9, 22), Vector3.new(D - 1.7, 4.9, 2), C(225, 228, 232), M.Metal)
for i = 0, 3 do
	local g = P("FridgeGlass", Vector3.new(0.15, 7.6, 5.2), Vector3.new(D - 3.05, 4.6, -6.6 + i * 5.5), C(210, 240, 255), M.Glass, GLASS)
	local lt = Instance.new("SurfaceLight"); lt.Face = Enum.NormalId.Left; lt.Range = 6; lt.Brightness = 0.8; lt.Color = C(220, 240, 255); lt.Parent = g
	for row = 0, 3 do
		for k = 0, 3 do
			P("Milk", Vector3.new(0.6, 1.2, 0.6), Vector3.new(D - 2.3, 1.7 + row * 1.85, -8.4 + i * 5.5 + k * 1.2), row % 2 == 0 and C(250, 250, 250) or C(110, 170, 240), M.SmoothPlastic)
		end
	end
end
local fs = P("FridgeSign", Vector3.new(0.1, 1.2, 8), Vector3.new(D - 3.2, 10.2, 2), C(40, 110, 220), M.SmoothPlastic)
label(fs, Enum.NormalId.Left, "COLD MILK", C(255, 255, 255), C(40, 110, 220))

-- outside props ------------------------------------------------------------------------------
P("Mat", Vector3.new(3, 0.05, 7), Vector3.new(-1.6, 0.03, 0), C(60, 60, 65), M.Fabric)
P("Bin", Vector3.new(1.6, 3, 1.6), Vector3.new(-2.5, 1.5, -19), C(40, 110, 60), M.Metal, {Shape = Enum.PartType.Cylinder})
local stand = P("NewsBox", Vector3.new(1.6, 3.4, 1.8), Vector3.new(-2.5, 1.7, 18.5), C(40, 70, 170), M.Metal)
label(stand, Enum.NormalId.Left, "DAILY\nMILD", C(255, 255, 255))

-- neighbours: two prefab buildings from the Modern City template kit, turned to face the road
local kit = workspace:FindFirstChild("Endorsed Models") and workspace["Endorsed Models"]:FindFirstChild("PrefabBuildings")
if kit then
	for _, nb in ipairs({{"B", 156.5, -11}, {"D", 243.5, -1}}) do
		local b = kit:FindFirstChild(nb[1]):Clone()
		local cf, sz = b:GetBoundingBox()
		b.Name = "Neighbor" .. nb[1]
		b:PivotTo(CFrame.new(4 + sz.Z / 2 + nb[3], 1.8 + sz.Y / 2, nb[2]) * CFrame.Angles(0, math.rad(90), 0) * cf:ToObjectSpace(b:GetPivot()))
		for _, d in ipairs(b:GetDescendants()) do if d:IsA("Script") or d:IsA("LocalScript") or d:IsA("Sound") then d:Destroy() end end
		b.Parent = set
	end
end
for _, d in ipairs(set:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = true end end
return "QuikMart parts: " .. #set:GetDescendants()
