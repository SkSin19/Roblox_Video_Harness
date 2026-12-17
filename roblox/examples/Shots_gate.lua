return function(D)
local C, V, rx, sh = D.C, D.V, D.rx, D.shots
local G, P0 = D.G, D.P0
local rad, sin, cos = math.rad, math.sin, math.cos
local doors = workspace.RoomSet.Gate.Doors
local doorsHome = doors:GetPivot()
local gate = workspace.RoomSet.Gate
local function doorsAt(up) doors:PivotTo(doorsHome + Vector3.new(0, up, 0)) end
-- walker: moves model along a line, returns current pos
local function walker(m, a, b, t, spd, stride, base, amt)
	local dir = (b - a)
	local L = dir.Magnitude
	local d = math.min(t * spd, L)
	local pos = a + dir.Unit * d
	local yaw = math.deg(math.atan2(-dir.X, -dir.Z))
	local moving = d < L
	local ph = d / (stride or 1.1)
	local pose, bob = D.walk(ph, moving and (amt or 1) or 0, base)
	if not moving then pose = D.idle(t, 1, base) bob = 0 end
	D.put(m, pos + Vector3.new(0, bob, 0), yaw, pose)
	return pos, moving
end
D.walker = walker
local function gateSetup(fogRate)
	D.look("gate")
	D.hideRooms()
	D.lightFlames(gate, C(255, 150, 70), 22, 2.4)
	for _, d in ipairs(gate:GetChildren()) do if d.Name == "TowerWin" then D.light(d, C(255, 120, 80), 10, 1) end end
	D.fog(G + Vector3.new(0, 1, 40), Vector3.new(60, 1, 70), C(140, 70, 70), fogRate or 10, 0.22)
end
D.gateSetup = gateSetup

-- S01: guests walk up the road into the castle, portcullis raised
sh.S01 = function(k)
	gateSetup(8)
	doorsAt(15)
	local gs = {}
	local spots = {{-2.5, 0}, {2, -2}, {-1, -5}, {3, -7}, {-3, -9}, {1, -11}, {-1.5, -14}, {2.5, -16}}
	for i, s in ipairs(spots) do
		local m = D.getExtra(i)
		gs[i] = {m = m, a = G + Vector3.new(s[1], 0.7, 40 - s[2] * -1 + 0), seed = i}
	end
	return function(t)
		for i, g in ipairs(gs) do
			local a = G + Vector3.new(spots[i][1], 0.7, 34 + spots[i][2] * -1)
			walker(g.m, a, a + Vector3.new(0, 0, -60), t + i * 0.13, 4.2, 1.15)
		end
		D.camPath({p = {{0, G + Vector3.new(4, 2.2, 58)}, {4, G + Vector3.new(2.5, 5.5, 50)}}, l = {{0, G + Vector3.new(0, 7, 0)}, {4, G + Vector3.new(0, 9, 0)}}, f = {{0, 52}, {4, 46}}}, t, 0.2, D.smooth)
	end
end
-- S01b: the portcullis slams down
sh.S01b = function(k)
	gateSetup(10)
	local dust = D.anchorAt(G + Vector3.new(0, 0.8, 2), Vector3.new(12, 0.5, 2))
	local de = D.emitter(dust, {Texture = D.TEX.smoke, Color = D.CS(C(120, 100, 95)), Size = D.NS({D.NSK(0, 1.5), D.NSK(1, 5)}), Transparency = D.NS({D.NSK(0, 0.5), D.NSK(1, 1)}),
		Lifetime = NumberRange.new(1.2, 2.2), Rate = 0, Speed = NumberRange.new(3, 7), SpreadAngle = Vector2.new(80, 20), Shape = Enum.ParticleEmitterShape.Box, LightInfluence = 1, EmissionDirection = Enum.NormalId.Top})
	local sp = D.anchorAt(G + Vector3.new(0, 0.9, 2.2)); local se = D.sparks(sp)
	local hit = false
	local T0 = 0.25
	return function(t)
		local u = D.seg(t, T0, T0 + 0.22)
		local y = 15 * (1 - u * u)
		if t > T0 + 0.22 then
			local b = t - (T0 + 0.22)
			y = math.max(0, 0.6 * math.exp(-b * 9) * math.abs(sin(b * 26)))
			if not hit then hit = true; de:Emit(40); se:Emit(60); D.shake = 1.2 end
		end
		D.shake = D.shake * 0.9
		doorsAt(y)
		D.camPath({p = {{0, G + Vector3.new(-1.5, 3.2, 21)}, {3, G + Vector3.new(-1, 3.6, 17)}}, l = {{0, G + Vector3.new(0, 7.5, 0)}, {3, G + Vector3.new(0, 7, 0)}}, f = {{0, 52}, {3, 50}}}, t, 0.15)
	end
end
-- S02: "It came anyway" - a tall shape walks out of the fog toward the shut gate
sh.S02 = function(k)
	gateSetup(16)
	doorsAt(0)
	local f = D.cast("Figure")
	D.scale(f, 1.4)
	D.fog(G + Vector3.new(0, 1, 55), Vector3.new(40, 2, 40), C(110, 40, 40), 18, 0.3)
	return function(t)
		game.Lighting.PawAtmo.Density = 0.5
		local fp = walker(f, G + Vector3.new(0.5, 0.7, 30), G + Vector3.new(0.5, 0.7, 12), t, 2.0, 1.7, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -12, 0}}, 0.35)
		D.camPath({p = {{0, G + Vector3.new(1.8, 1.6, 3)}, {4, G + Vector3.new(1.6, 1.8, 3.5)}}, l = {{0, fp + Vector3.new(0, 5.5, 0)}, {4, fp + Vector3.new(0, 6.5, 0)}}, f = {{0, 30}, {4, 34}}}, t, 0.1, D.smooth)
	end
end
-- ===== the Guest: grave-shroud upgrade (client only) =====
function D.dressFigure()
	local f = D.cast("Figure")
	if f:GetAttribute("Dressed") then return end
	D.scale(f, 1)
	local home = CFrame.new(0, 300, 0)
	D.pose(f, home, {})
	local hrp = f.HumanoidRootPart
	local LINEN, ROT, DIRT = C(172, 160, 138), C(78, 60, 42), C(120, 104, 84)
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("BasePart") then
			if d.Name == "Shroud" or d.Name == "Rag" or d.Name == "Cowl" or d.Name == "CowlTop" then d.Color = d.Name == "Rag" and DIRT or LINEN; d.Material = Enum.Material.Fabric end
			if d.Name == "Face" and d.Parent.Name == "CorpseMask" then d.Color = C(196, 190, 170); d.Material = Enum.Material.SmoothPlastic end
			if d.Parent.Name ~= "CorpseMask" and d.Name ~= "HumanoidRootPart" and d.Name ~= "Shroud" and d.Name ~= "Rag" and d.Name ~= "Head" then d.Color = C(150, 140, 122) end
		end
	end
	local function addPart(name, size, cf, col, mat, grp, shape)
		local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Color = col; p.Material = mat or Enum.Material.Fabric
		p.Anchored = true; p.CanCollide = false; p.CastShadow = true
		if shape then p.Shape = shape end
		p:SetAttribute("Rest", hrp.CFrame:ToObjectSpace(cf)); p:SetAttribute("Grp", grp)
		p.Parent = f
		return p
	end
	local lt, ut, head = f.LowerTorso, f.UpperTorso, f.Head
	-- long hem down to the floor, tattered strips
	addPart("Hem", Vector3.new(2.7, 2.6, 1.7), lt.CFrame * CFrame.new(0, -1.35, 0), LINEN, nil, "body")
	for i = -2, 2 do
		addPart("Tatter", Vector3.new(0.45, 0.6 + (i % 2) * 0.3, 0.08), lt.CFrame * CFrame.new(i * 0.5, -2.85, -0.86), i % 2 == 0 and LINEN or DIRT, nil, "body")
	end
	-- rot / grave-dirt stains and fresh blood on the chest
	local rng = Random.new(11)
	for i = 1, 7 do
		addPart("Rot", Vector3.new(rng:NextNumber(0.3, 0.8), rng:NextNumber(0.3, 1.2), 0.04), ut.CFrame * CFrame.new(rng:NextNumber(-1, 1), rng:NextNumber(-2.2, 0.6), -0.76), ROT, Enum.Material.SmoothPlastic, "body")
	end
	for i = 1, 9 do
		local r = rng:NextNumber(0.12, 0.32)
		addPart("BloodSpat", Vector3.new(0.03, r, r), ut.CFrame * CFrame.new(rng:NextNumber(-0.9, 0.9), rng:NextNumber(-0.6, 0.7), -0.79) * CFrame.Angles(0, math.rad(90), 0), C(110, 0, 4), Enum.Material.SmoothPlastic, "body", Enum.PartType.Cylinder)
	end
	-- mask: bigger spatter, drips, and two red pin-point eyes deep in the sockets
	local front = head.CFrame * CFrame.new(0, 0, -head.Size.Z / 2 - 0.12)
	for i = 1, 8 do
		local r = rng:NextNumber(0.08, 0.22)
		addPart("MaskBlood", Vector3.new(0.03, r, r), front * CFrame.new(rng:NextNumber(-0.45, 0.45), rng:NextNumber(-0.45, 0.4), -0.04) * CFrame.Angles(0, math.rad(90), 0), C(120, 0, 6), Enum.Material.SmoothPlastic, "head", Enum.PartType.Cylinder)
	end
	for _, x in ipairs({-0.24, 0.26}) do
		addPart("EyeGlint", Vector3.new(0.09, 0.09, 0.09), front * CFrame.new(x, 0.14, 0.02), C(255, 30, 20), Enum.Material.Neon, "head", Enum.PartType.Ball)
		addPart("Tear", Vector3.new(0.06, 0.5, 0.03), front * CFrame.new(x, -0.2, -0.04), C(110, 0, 4), Enum.Material.SmoothPlastic, "head")
	end
	f:SetAttribute("Dressed", true)
	D.uncache(f)
end
D.dressFigure()
end
