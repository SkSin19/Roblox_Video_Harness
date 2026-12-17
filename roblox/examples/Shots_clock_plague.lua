return function(D)
local C, V, rx, sh = D.C, D.V, D.rx, D.shots
local G, P0 = D.G, D.P0
local rad, sin, cos, abs = math.rad, math.sin, math.cos, math.abs
local black = workspace.RoomSet.Rooms["7_Black"]
local gate = workspace.RoomSet.Gate
local doors = gate.Doors
local doorsHome = doors:GetPivot()
-- ===== clock rig =====
local K = {}
for _, n in ipairs({"HandH", "HandM", "PendRod", "PendBob", "Dial", "Glow", "Window"}) do K[n] = black:FindFirstChild(n, true) end
local C0 = Vector3.new(176, 12.5, -1510.65)
local PIVOT = Vector3.new(176, 9.4, -1510.95)
local bobRot = K.PendBob.CFrame.Rotation
local hOff, mOff = K.HandH.Position.Y - C0.Y, K.HandM.Position.Y - C0.Y
function D.clock(hourAng, minAng, swing)
	K.HandH.CFrame = CFrame.new(C0) * CFrame.Angles(0, 0, -rad(hourAng)) * CFrame.new(0, hOff, 0)
	K.HandM.CFrame = CFrame.new(C0 + Vector3.new(0, 0, 0.02)) * CFrame.Angles(0, 0, -rad(minAng)) * CFrame.new(0, mOff, 0)
	local r = CFrame.new(PIVOT) * CFrame.Angles(0, 0, rad(swing))
	K.PendRod.CFrame = r * CFrame.new(0, -2.05, 0)
	K.PendBob.CFrame = r * CFrame.new(0, -4.3, 0) * bobRot
end
function D.pend(t) return 14 * sin(t * math.pi) end -- 1s per swing = tick every 1s? half period 1s
D.K = K
local function blackSetup()
	D.look("black")
	D.lightFlames(black, C(255, 80, 50), 16, 1.8)
	D.light(K.Window, C(255, 40, 30), 6, 0.6)
	local w = black:FindFirstChild("Window")
	for _, d in ipairs(black:GetChildren()) do if d.Name == "Window" and d.Material == Enum.Material.Neon then D.light(d, C(255, 30, 20), 22, 2.2) end end
	D.dust(V(rx(7), 8, -1500), Vector3.new(24, 14, 26), C(255, 140, 120), 18)
end
D.blackSetup = blackSetup
-- kneel pose winding a key
local KNEEL = {rl = {85, 85, 0}, ll = {-5, 95, 0}, lean = 6}
local KNEEL_DROP = 1.05

-- S03: servant kneels winding the clock; turns his head to us on "I was there"
sh.S03 = function(k)
	blackSetup()
	local s = D.cast("Servant")
	local keyhole = Vector3.new(176, 2.45, -1510.95)
	local key = D.prop("Key", Vector3.new(0.18, 0.18, 1.1), CFrame.new(keyhole + Vector3.new(0, 0, 0.55)), C(210, 170, 70), Enum.Material.Metal)
	local bow = D.prop("KeyBow", Vector3.new(0.12, 0.7, 0.7), CFrame.new(keyhole + Vector3.new(0, 0, 1.1)) * CFrame.Angles(0, rad(90), 0), C(210, 170, 70), Enum.Material.Metal, Enum.PartType.Cylinder)
	local look = k.look or 1.2
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.5
	return function(t)
		local a = t * 220
		key.CFrame = CFrame.new(keyhole + Vector3.new(0, 0, 0.55)) * CFrame.Angles(0, 0, rad(a))
		bow.CFrame = CFrame.new(keyhole + Vector3.new(0, 0, 1.1)) * CFrame.Angles(0, 0, rad(a)) * CFrame.Angles(0, rad(90), 0)
		local turn = D.ease(D.seg(t, look, look + 0.5))
		local p = table.clone(KNEEL)
		p.ra = {72 + 12 * sin(rad(a)), 8 + 10 * cos(rad(a)), 10}
		p.la = {20, 10, 20}
		p.head = {70 * turn, -6 + 8 * turn, 0}
		p.turn = 35 * turn
		D.put(s, Vector3.new(176.6, D.F - KNEEL_DROP, -1508.7), 0, p)
		D.face(s, turn > 0.5 and "stern" or "neutral")
		D.clock(0, 330 + t * 2, D.pend(t))
		if not k.nocam then D.camPath({p = {{0, Vector3.new(171.6, 3.4, -1510.1)}, {4, Vector3.new(172.6, 3.7, -1510.2)}}, l = {{0, Vector3.new(176.2, 4.4, -1509.6)}, {4, Vector3.new(176.4, 4.6, -1509.4)}}, f = {{0, 58}, {4, 50}}}, t, 0.18, D.smooth) end
	end
end
-- S04: close on the key turning, pendulum swinging behind the glass
sh.S04 = function(k)
	local up = sh.S03({look = 99, nocam = true})
	local s = D.cast("Servant")
	return function(t)
		up(t)
		D.pose(s, CFrame.new(0, -500, 0), {})
		D.camPath({p = {{0, Vector3.new(177.6, 2.6, -1507.6)}, {3, Vector3.new(177.0, 3.4, -1508.2)}}, l = {{0, Vector3.new(176.1, 2.7, -1511)}, {3, Vector3.new(176.1, 5.2, -1511)}}, f = {{0, 46}, {3, 42}}}, t, 0.12, D.smooth)
	end
end
-- ===== plague street =====
local function plagueSetup()
	D.look("plague")
	D.hideRooms()
	D.fog(P0 + Vector3.new(0, 1, 38), Vector3.new(70, 2, 30), C(150, 160, 150), 14, 0.25)
	D.lightFlames(workspace.PawSet.Exterior, C(255, 190, 120), 18, 1.5)
	local lg = workspace.PawSet.Exterior:FindFirstChild("LampGlow")
	if lg then D.light(lg, C(255, 200, 140), 22, 2) end
	D.floorY = 0.16
end
local function cart(base)
	local parts = {}
	local function add(n, size, off, col, mat, shape) table.insert(parts, {D.prop(n, size, CFrame.new(), col, mat, shape), off}) end
	add("CartBed", Vector3.new(6, 0.5, 3.4), CFrame.new(0, 1.6, 0), C(70, 52, 36), Enum.Material.Wood)
	add("CartSide", Vector3.new(6, 1.1, 0.3), CFrame.new(0, 2.3, 1.6), C(60, 45, 30), Enum.Material.Wood)
	add("CartSide", Vector3.new(6, 1.1, 0.3), CFrame.new(0, 2.3, -1.6), C(60, 45, 30), Enum.Material.Wood)
	add("Handle", Vector3.new(3, 0.25, 0.25), CFrame.new(-4.3, 2.4, 1.2), C(60, 45, 30), Enum.Material.Wood)
	add("Handle", Vector3.new(3, 0.25, 0.25), CFrame.new(-4.3, 2.4, -1.2), C(60, 45, 30), Enum.Material.Wood)
	for _, sx in {-1.8, 1.8} do
		add("Wheel", Vector3.new(0.3, 2.1, 2.1), CFrame.new(sx, 1.05, 1.85) * CFrame.Angles(0, rad(90), 0), C(95, 72, 50), Enum.Material.Wood, Enum.PartType.Cylinder)
		add("Wheel", Vector3.new(0.3, 2.1, 2.1), CFrame.new(sx, 1.05, -1.85) * CFrame.Angles(0, rad(90), 0), C(95, 72, 50), Enum.Material.Wood, Enum.PartType.Cylinder)
	end
	for i = 1, 3 do
		add("Body", Vector3.new(4.8, 0.9, 1), CFrame.new(0.2, 2.2 + (i % 2) * 0.35, -1.1 + i * 0.6) * CFrame.Angles(0, rad(i * 5 - 10), 0), C(200, 190, 170), Enum.Material.Fabric)
		add("Stain", Vector3.new(1.2, 0.05, 0.7), CFrame.new(0.2 + i * 0.6 - 1, 2.66 + (i % 2) * 0.35, -1.1 + i * 0.6), D.BLOOD_DARK, Enum.Material.SmoothPlastic)
	end
	local hand = D.prop("Arm", Vector3.new(0.5, 1.5, 0.5), CFrame.new(), C(180, 160, 140), Enum.Material.SmoothPlastic)
	table.insert(parts, {hand, CFrame.new(2.2, 1.9, 1.8) * CFrame.Angles(rad(20), 0, rad(10))})
	return function(cf, wheelRot)
		for _, e in ipairs(parts) do
			local c = cf * e[2]
			if e[1].Name == "Wheel" then c = c * CFrame.Angles(rad(wheelRot), 0, 0) end
			e[1].CFrame = c
		end
	end
end
-- S05: hooded man pushes a cart of bodies down the foggy street
sh.S05 = function(k)
	plagueSetup()
	local mv = cart()
	local man = D.cast("Stranger")
	return function(t)
		local x = -12 + t * 2.4
		local base = CFrame.new(P0 + Vector3.new(x, 0.16 - 0.1, 37))
		mv(base, -t * 95)
		local pose, bob = D.walk(t * 2.4 / 0.9, 0.8, {ra = {80, 5, 20}, la = {80, 5, 20}, lean = 18, head = {0, 15, 0}})
		D.put(man, P0 + Vector3.new(x - 6.2, 0.16 + bob, 37), 90 + 180, pose)
		D.camPath({p = {{0, P0 + Vector3.new(-12, 7.5, 49)}, {5, P0 + Vector3.new(-2, 7, 48)}}, l = {{0, P0 + Vector3.new(-12, 2.2, 37)}, {5, P0 + Vector3.new(-1, 2.2, 37)}}, f = {{0, 55}, {5, 52}}}, t, 0.2, D.smooth)
	end
end
-- S05b: "the Red Death" - close on the cart, blood dripping onto the road, red mist
sh.S05b = function(k)
	plagueSetup()
	local mv = cart()
	local base = CFrame.new(P0 + Vector3.new(0, 0.06, 37))
	mv(base, 0)
	local red = D.fog(P0 + Vector3.new(0, 1.5, 38), Vector3.new(14, 2, 8), C(200, 20, 20), 12, 0.22)
	local nextDrip = 0
	return function(t)
		if t > nextDrip then nextDrip = t + 0.18; D.spurt(P0 + Vector3.new(1.5 + math.random() * 1.5, 1.3, 38.2 + math.random()), Vector3.new(0, -1, 0), 1, 1, 0.1, 0.16) end
		D.pool(P0 + Vector3.new(2.2, 0.22, 38.6), 1.6, t, 4)
		D.camPath({p = {{0, P0 + Vector3.new(3.5, 6.2, 43.5)}, {4, P0 + Vector3.new(2.8, 5.2, 42)}}, l = {{0, P0 + Vector3.new(0.5, 1.6, 37.6)}, {4, P0 + Vector3.new(1.2, 1.0, 38)}}, f = {{0, 50}, {4, 44}}}, t, 0.12, D.smooth)
	end
end
-- villager staggering
local function herbert() local h = D.cast("Herbert"); D.scale(h, 1); return h end
sh.S06 = function(k)
	plagueSetup()
	local h = herbert()
	return function(t)
		local z = 31 + t * 1.1
		local wob = sin(t * 2.2)
		local pose, bob = D.walk(t * 1.1 / 0.8, 0.55, {ra = {155, -15, 115}, head = {12 * wob, 18, 14 * wob}, lean = 12 + 5 * wob, side = 9 * wob})
		D.put(h, P0 + Vector3.new(1 + 0.5 * wob, 0.16 + bob, z), 180 + 10 * wob, pose)
		D.face(h, "pain", 0.8)
		D.camPath({p = {{0, P0 + Vector3.new(1.5, 3.6, 41)}, {3, P0 + Vector3.new(1.5, 3.4, 40)}}, l = {{0, P0 + Vector3.new(1, 3.4, 31)}, {3, P0 + Vector3.new(1, 3.2, 33)}}, f = {{0, 48}, {3, 44}}, r = {{0, -6}, {0.8, 7}, {1.6, -8}, {2.4, 6}, {3.2, -5}}}, t, 0.35)
	end
end
-- S07: blood blooms through the skin
sh.S07 = function(k)
	plagueSetup()
	local h = herbert()
	local pose = {ra = {70, -5, 70}, la = {70, -5, 70}, head = {0, 30, 0}, lean = 10}
	D.put(h, P0 + Vector3.new(1, 0.16, 33), 180, pose)
	D.face(h, "fear")
	local spots = {}
	local rng = Random.new(7)
	local targets = {}
	for _, n in ipairs({"Head", "Head", "Head", "RightHand", "LeftHand", "RightLowerArm", "LeftLowerArm", "Head", "UpperTorso"}) do local p = h:FindFirstChild(n); if p then table.insert(targets, p) end end
	for i = 1, 26 do
		local part = targets[(i - 1) % #targets + 1]
		local off = Vector3.new(rng:NextNumber(-0.45, 0.45), rng:NextNumber(-0.45, 0.45), -part.Size.Z / 2 - 0.01)
		local p = D.prop("Bruise", Vector3.new(0.02, 0.02, 0.02), part.CFrame, D.BLOOD, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		p.Reflectance = 0
		p.Material = Enum.Material.Plastic
		p.Color = C(58, 0, 2)
		table.insert(spots, {p = p, part = part, off = off, t0 = rng:NextNumber(0, 1.6), r = rng:NextNumber(0.05, 0.13)})
	end
	local nextDrip = 0
	return function(t)
		local ip = D.idle(t, 3, pose)
		ip.ra[1] = ip.ra[1] + 6 * sin(t * 9) ; ip.la[1] = ip.la[1] + 6 * sin(t * 9 + 1)
		D.put(h, P0 + Vector3.new(1, 0.16, 33), 180, ip)
		for _, s in ipairs(spots) do
			local g = D.out(D.seg(t, s.t0, s.t0 + 0.8))
			local r = math.max(0.02, s.r * g)
			local cf = s.part.CFrame * CFrame.new(s.off) * CFrame.Angles(0, rad(90), 0)
			s.p.Size = Vector3.new(0.05, r * 2, r * 2)
			s.p.CFrame = cf
			if g > 0.9 and math.random() < 0.012 then D.spurt(cf.Position, Vector3.new(0, -1, 0), 1, 1.5, 0.1, 0.11) end
		end
		D.camPath({p = {{0, P0 + Vector3.new(2.6, 4.6, 37)}, {3, P0 + Vector3.new(1.8, 4.5, 35.8)}}, l = {{0, P0 + Vector3.new(1, 4.1, 33)}, {3, P0 + Vector3.new(1, 4.3, 33)}}, f = {{0, 50}, {3, 46}}}, t, 0.15, D.smooth)
	end
end
-- S08: collapses face-first; blood pools
sh.S08 = function(k)
	plagueSetup()
	local h = herbert()
	local c = D.info(h)
	local foot = P0 + Vector3.new(1, 0.16, 33)
	D.face(h, "dead")
	local fell = false
	return function(t)
		local u1 = D.inn(D.seg(t, 0.05, 0.45))   -- knees buckle
		local u2 = D.inn(D.seg(t, 0.35, 0.75))   -- topple
		local drop = 1.0 * u1
		local pitch = -88 * u2
		local root = CFrame.new(foot) * CFrame.Angles(0, rad(180), 0) * CFrame.new(0, 0, -0.6 * u1) * CFrame.Angles(rad(pitch), 0, 0) * CFrame.new(0, c.footY * c.s - drop * (1 - u2) + 0.0, 0) * CFrame.new(0, 0, 0.45 * u2)
		local pose = {rl = {60 * u1 * (1 - u2), 90 * u1 * (1 - u2), 0}, ll = {60 * u1 * (1 - u2), 90 * u1 * (1 - u2), 0}, ra = {30 + 120 * u2, 20, 20}, la = {20 + 60 * u2, 35, 10}, head = {25 * u2, -20 * u2, 0}, lean = 20 * u1}
		D.pose(h, root, pose)
		if u2 >= 1 and not fell then fell = true; D.shake = 0.9 end
		D.shake = D.shake * 0.9
		if t > 0.8 then D.pool(foot + Vector3.new(0, 0.06, 4.3), 2.2, t - 0.8, 2.5) end
		D.camPath({p = {{0, foot + Vector3.new(3.5, 9, 7)}, {3, foot + Vector3.new(3, 10.5, 6)}}, l = {{0, foot + Vector3.new(0, 2, 1.5)}, {3, foot + Vector3.new(0, 0.5, 2.5)}}, f = {{0, 50}, {3, 46}}}, t, 0.12)
	end
end
-- ===== gate: welding, locked out, guards =====
local function doorsAt(up) doors:PivotTo(doorsHome + Vector3.new(0, up, 0)) end
sh.S10 = function(k)
	D.gateSetup(8)
	doorsAt(0)
	local w = D.cast("Soldier")
	local spot = G + Vector3.new(0.6, 6.2, 1.75)
	local tip = D.anchorAt(spot)
	local sp = D.sparks(tip)
	sp.Rate = 260
	local hot = D.prop("Hot", Vector3.new(0.5, 0.5, 0.5), CFrame.new(spot + Vector3.new(0, 0, -0.4)), C(255, 140, 40), Enum.Material.Neon, Enum.PartType.Ball)
	local L = D.light(tip, C(200, 220, 255), 18, 4)
	local torch = D.prop("Torch", Vector3.new(0.3, 0.3, 1.6), CFrame.new(), C(60, 60, 64), Enum.Material.Metal)
	return function(t)
		L.Brightness = 3 + 3 * math.random()
		hot.Size = Vector3.new(1, 1, 1) * (0.35 + 0.25 * D.out(t / 2))
		local p = D.idle(t, 5, {ra = {95, -10, 40}, la = {85, 10, 50}, head = {0, 20, 0}, lean = 8})
		D.put(w, G + Vector3.new(1.6, 0.7, 4.8), 10, p)
		torch.CFrame = CFrame.lookAt(spot + Vector3.new(0.6, -0.3, 1.4), spot) * CFrame.new(0, 0, -0.2)
		D.camPath({p = {{0, G + Vector3.new(-3.6, 6.6, 7.5)}, {3, G + Vector3.new(-3.0, 6.4, 6.6)}}, l = {{0, spot + Vector3.new(1.2, -0.6, 1.5)}, {3, spot + Vector3.new(1, -0.4, 1.2)}}, f = {{0, 50}, {3, 46}}}, t, 0.2)
	end
end
local function insideSetup()
	D.gateSetup(10)
	doorsAt(0)
	local inside = gate:FindFirstChild("Inside")
	if inside then inside.Transparency = 1 end
	D.look("gate")
	local amb = D.anchorAt(G + Vector3.new(0, 10, -8))
	D.light(amb, C(255, 150, 90), 30, 1.2)
	local outl = D.anchorAt(G + Vector3.new(0, 7, 6))
	D.light(outl, C(255, 120, 80), 16, 3)
end
local VILL = {"Herbert", "Father", "Mother", "Stranger"}
local function villagers(t)
	for i, n in ipairs(VILL) do
		local m = D.cast(n)
		local x = -4.5 + (i - 1) * 3
		local w = sin(t * 7 + i * 1.7)
		D.put(m, G + Vector3.new(x, 0.7, 2.2 + 0.25 * w), 0, {ra = {150 + 12 * w, 8, 25}, la = {140 - 12 * w, 8, 25}, head = {6 * w, -10, 0}, lean = -4})
		D.face(m, i % 2 == 0 and "fear" or "pain")
	end
end
-- S11: "No one gets in" - the sick press against the bars, seen from inside
sh.S11 = function(k)
	insideSetup()
	D.fog(G + Vector3.new(0, 1, 15), Vector3.new(30, 2, 20), C(140, 70, 70), 12, 0.25)
	return function(t)
		villagers(t)
		D.camPath({p = {{0, G + Vector3.new(1.2, 4.4, -6)}, {3, G + Vector3.new(0.8, 4.6, -4.2)}}, l = {{0, G + Vector3.new(0, 4.8, 3)}, {3, G + Vector3.new(0, 4.8, 3)}}, f = {{0, 52}, {3, 48}}}, t, 0.2)
	end
end
-- S12: "No one gets out" - a guard turns his back and walks off, hands reaching through behind him
sh.S12 = function(k)
	insideSetup()
	local gd = D.cast("Soldier")
	return function(t)
		villagers(t)
		local turn = D.ease(D.seg(t, 0, 0.6))
		local yaw = 0 + 180 * turn
		if t < 0.6 then
			D.put(gd, G + Vector3.new(0.5, 0.7, -3), yaw, D.idle(t, 2, {head = {0, 0, 0}}))
		else
			D.walker(gd, G + Vector3.new(0.5, 0.7, -3), G + Vector3.new(0.5, 0.7, -30), t - 0.6, 2.4, 1.1)
		end
		D.face(gd, "stern")
		D.camPath({p = {{0, G + Vector3.new(-1.5, 2.4, -11)}, {3, G + Vector3.new(-1.8, 2.8, -17)}}, l = {{0, G + Vector3.new(0, 4, 0)}, {3, G + Vector3.new(0, 4.2, 0)}}, f = {{0, 50}, {3, 50}}}, t, 0.15)
	end
end
end
