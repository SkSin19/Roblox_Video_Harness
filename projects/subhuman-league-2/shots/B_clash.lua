-- The Sub-Human League · Part 2 "Clash of the Sub-Titans"
-- Same QUIK-MART frame as Part 1: Q(x, y, z) = origin (4, 1.8, 205) + offset. +x = into the store, front wall at x = 0, street at x < 0.
-- Floor inside y = 0.4, sidewalk y = 0. Yaw: 90 faces -x, -90 faces +x, 0 faces -z, 180 faces +z. head = {yaw, pitch, roll}.
-- Face-off spot: Velocity Q(3.6, IN, 0.3) facing +x, Havoc Q(8.0, IN, 0.3) facing -x, chip rack at Q(7, _, 3).
-- Wind-up shots: fast camera, FOV punches, aura, shake. Payoff shots: flat locked camera, still, quiet. Titles are drawn by the editor.
return function(D)
local sh, C = D.shots, D.C
local V3 = Vector3.new
local O = V3(4, 1.8, 205)
local function Q(x, y, z) return O + V3(x, y, z) end
local IN, OUT = 0.4, 0
local rad, sin, cos, floor = math.rad, math.sin, math.cos, math.floor
local store = workspace:FindFirstChild("QuikMart")
local P2 = workspace:FindFirstChild("Props2")

-- helpers ---------------------------------------------------------------------------------------
local fluoros = {}
for _, d in ipairs(store:GetDescendants()) do if d:IsA("SurfaceLight") and d.Parent.Name == "Fluoro" then table.insert(fluoros, d) end end
local function lights(b) for _, l in ipairs(fluoros) do l.Brightness = b end end
local doorL, doorR = store:FindFirstChild("DoorL"), store:FindFirstChild("DoorR")
local dlZ, drZ = doorL.CFrame, doorR.CFrame
local function doors(open) doorL.CFrame = dlZ * CFrame.new(0, 0, -3.9 * open); doorR.CFrame = drZ * CFrame.new(0, 0, 3.9 * open) end
local rack = store:FindFirstChild("ChipRack")
local rackPivot = rack:GetPivot()
local broom, buffer = P2.Broom, P2.Buffer
local AWAY = CFrame.new(0, -200, 0)
local function setup(interior)
	D.look("comedy")
	D.hide(workspace:FindFirstChild("Endorsed Models"))
	if interior then D.hide(workspace.City_Template:FindFirstChild("Vehicles")) end
	if interior == "closed" then D.hide(workspace.City_Template) end
	D.cc.Saturation = 0.28; D.cc.Contrast = 0.08; D.cc.TintColor = C(255, 250, 242)
	lights(1.4); doors(1); rack:PivotTo(rackPivot)
	broom:PivotTo(AWAY); buffer:PivotTo(AWAY)
end
local function aura(m, col, rate)
	local a = D.anchorAt(m.HumanoidRootPart.Position + V3(0, -0.5, 0), V3(3, 5, 3))
	local e = D.emitter(a, {Texture = D.TEX.spark, Color = D.CS(col), LightEmission = 1, Size = D.NS({D.NSK(0, 0.9), D.NSK(1, 0)}),
		Lifetime = NumberRange.new(0.5, 0.9), Rate = rate or 120, Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(25, 25),
		Acceleration = V3(0, 8, 0), ZOffset = 1})
	local f = D.emitter(a, {Texture = D.TEX.fire, Color = D.CS(col), LightEmission = 0.8, Size = D.NS({D.NSK(0, 2.2), D.NSK(1, 0.4)}),
		Transparency = D.NS({D.NSK(0, 0.4), D.NSK(1, 1)}), Lifetime = NumberRange.new(0.4, 0.7), Rate = (rate or 120) * 0.6, Speed = NumberRange.new(2, 5),
		Acceleration = V3(0, 10, 0)})
	local l = D.light(a, col, 16, 3)
	return a, e, f, l
end
local function snow(pos)
	local a = D.anchorAt(pos + V3(0, 7, 0), V3(10, 0.5, 10))
	return D.emitter(a, {Texture = D.TEX.spark, Color = D.CS(C(235, 248, 255)), LightEmission = 0.6, Size = D.NS({D.NSK(0, 0.35), D.NSK(1, 0.25)}),
		Lifetime = NumberRange.new(2.5, 3.5), Rate = 90, Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(60, 60),
		Acceleration = V3(0, -1.5, 0), RotSpeed = NumberRange.new(-90, 90)})
end
local function hand(m, side) return m[side == "L" and "LeftHand" or "RightHand"] end
local function hipH(m) local c = D.info(m); return c.footY * c.s end
-- tip a rig over about its feet (sideways, degrees); lift keeps a lying body on top of the floor
local function tipCF(m, deg, lift)
	local h = hipH(m)
	return CFrame.new(0, -h, 0) * CFrame.Angles(0, 0, rad(deg)) * CFrame.new(0, h, 0) + V3(0, (lift or 0) * deg / 90, 0)
end

local VPOS, HPOS = Q(3.0, IN, 0.3), Q(8.8, IN, 0.3)
local CROUCH = {lean = 50, rl = {-25, 50, 0}, ra = {-40, 10, 30}, la = {70, 5, 60}, head = {0, -35, 0}, cape = 10}
local function velPose(ve, extra)                       -- still frozen in the tiny step from Part 1
	local p = table.clone(CROUCH)
	p.ll = {65, 85, 0}
	for k, v in pairs(extra or {}) do p[k] = v end
	D.put(ve, VPOS + V3(0, -0.55, 0), -90, p)
end
local GUARD = {ra = {70, 10, 40}, la = {70, 10, 40}, rl = {-10, 15, 10}, ll = {10, 15, 10}, lean = 8, head = {0, 0, 0}, cape = -8}
local DOWNPOS = Q(11.4, IN, -0.2)   -- yaw 0 + the 90° tip lays him along -x: head ends near x 6, by Velocity's fist
local function havocDown(t, headUp)                     -- lying on his side by the chip rack, limbs flailing a little
	local hv = D.cast("Havoc")
	local fl = 12 * sin(t * 7)
	D.put(hv, DOWNPOS, 0, {ra = {60 + fl, 20, 40}, la = {30 - fl, 20, 60}, rl = {20 + fl, 10, 0}, ll = {-15 - fl, 10, 0}, head = {0, headUp or 0, 0}, cape = 30},
		tipCF(hv, 90, 0.7))
	return hv
end
local function cashierAt(pos, yaw, t, extra)
	local ca = D.cast("Cashier")
	local pose = D.idle(t, 3, extra or {la = {40, -15, 60}, ra = {10, 0, 20}})
	D.put(ca, pos, yaw, pose)
	D.face(ca, "bored")
	return ca
end

-- T01 · B01 · the face-off, both frozen mid-pose: slow push on the two-shot ---------------------------------
sh.T01 = function(k)
	setup(true)
	return function(t)
		local hv, ve = D.cast("Havoc"), D.cast("Velocity")
		velPose(ve); D.face(ve, "strain")
		D.put(hv, HPOS, 90, D.idle(t, 4, GUARD)); D.face(hv, "angry")
		D.camPath({p = {{0, Q(5.9, 5.4, -10.5)}, {k.dur, Q(5.9, 5.2, -9.4)}}, l = {{0, Q(5.9, 4.0, 0.3)}, {k.dur, Q(5.9, 4.0, 0.3)}}, f = {{0, 64}, {k.dur, 60}}}, t, 0.1, D.smooth)
	end
end

-- T02 · B02 · a shopper high-steps right over Velocity's leg; another cringes in the back ---------------------
sh.T02 = function(k)
	setup(true)
	return function(t)
		local hv, ve, s2, s1 = D.cast("Havoc"), D.cast("Velocity"), D.cast("Shopper2"), D.cast("Shopper1")
		velPose(ve); D.face(ve, "strain")
		D.put(hv, HPOS, 90, D.idle(t, 4, GUARD)); D.face(hv, "angry")
		local u = D.seg(t, 0, k.dur)
		local z = -5 + 11 * u
		local over = math.max(0, 1 - math.abs(z - 0.3) / 1.6)             -- lifts the knee high while passing the leg
		local pose = D.walk(t * 7, 1, {})
		pose.rl = {pose.rl[1] - 70 * over, pose.rl[2] + 60 * over, 0}
		D.put(s2, Q(2.0, IN, z), 180, pose); D.face(s2, "bored")
		D.put(s1, Q(11, IN, 7.5), 120, D.idle(t, 6, {ra = {140, -20, 100}, head = {0, -15, 0}})); D.face(s1, "nervous")
		D.camSet(Q(6.8, 4.4, -6.5), Q(3.8, 3.4, 0.6), 54)
	end
end

-- T03 · B03 · Havoc rolls his shoulder and neck, ominous -----------------------------------------------------
sh.T03 = function(k)
	setup(true)
	return function(t)
		local hv = D.cast("Havoc")
		local r = sin(t * 5)
		D.put(hv, HPOS, 90, {ra = {40 + 35 * r, 10, 30 + 20 * cos(t * 5)}, la = {20, 10, 40}, head = {12 * cos(t * 3), 5, 14 * sin(t * 3)}, lean = 6, cape = -10 + 6 * r})
		D.face(hv, "evil")
		D.camPath({p = {{0, Q(5.0, 3.6, -1.6)}, {k.dur, Q(5.4, 3.5, -1.2)}}, l = {{0, Q(8.0, 5.4, 0.3)}, {k.dur, Q(8.0, 5.6, 0.3)}}, f = {{0, 48}, {k.dur, 42}}, r = {{0, -6}, {k.dur, -10}}}, t, 0.15)
	end
end

-- T04 · B04 · "DOOMSDAY… METEOR… FIST!" arm windmills, red aura, red window, orbit, Dutch, shelves rattle -------
sh.T04 = function(k)
	setup(true)
	local hv = D.cast("Havoc")
	local a, e, f, l = aura(hv, C(255, 40, 20), 60)
	return function(t)
		local g = D.smooth(D.seg(t, 0, 1.4))
		e.Rate = 60 + 240 * g; f.Rate = 30 + 150 * g; l.Brightness = 2 + 5 * g
		D.put(hv, HPOS + V3(0, 0.1 * g * math.abs(sin(t * 30)), 0), 90,
			{ra = {(t * 1500) % 360, 0, 15}, la = {30, 25, 70}, rl = {-10, 20, 18}, ll = {-10, 20, 18}, lean = -4, head = {0, -10 * g, 0}, cape = 40 + 40 * g + 15 * sin(t * 15)})
		D.face(hv, "yell")
		D.shake = math.max(D.shake, 0.3 + 0.6 * g)
		D.cc.TintColor = C(255, 205 - 70 * g, 195 - 80 * g)
		local ang = rad(15 + 60 * D.ease(D.seg(t, 0, k.dur)))
		local pos = HPOS
		local cp = pos + V3(-cos(ang) * 7.2, 2.6, -sin(ang) * 7.2)
		D.camPath({p = {{0, cp}, {k.dur, cp}}, l = {{0, pos + V3(0, 3.4, 0)}, {k.dur, pos + V3(0, 3.4, 0)}}, f = {{0, 72 - 16 * g}, {k.dur, 72 - 16 * g}}, r = {{0, 14}, {k.dur, 14}}}, t, 0.3)
	end
end

-- T05 · B05 · PAYOFF: the punch whiffs a metre wide. Flat locked wide, no music ------------------------------------
sh.T05 = function(k)
	setup(true)
	return function(t)
		local hv, ve = D.cast("Havoc"), D.cast("Velocity")
		velPose(ve); D.face(ve, "strain")
		local p = D.out(D.seg(t, 0, 0.25))
		D.put(hv, HPOS + V3(-1.3 * p, 0, -0.2 * p), 90 + 32 * p, {ra = {90, 0, 0}, la = {20, 10, 40}, rl = {-30 * p, 10, 0}, ll = {35 * p, 10, 0}, lean = 22 * p, cape = -25 * p})
		D.face(hv, t < 0.6 and "yell" or "shock")
		D.camSet(Q(5.9, 5.3, -10.0), Q(5.9, 4.0, 0.3), 62)
	end
end

-- T06 · B06 · cape snags the chip rack: the rack spins him round and dumps him on the floor -------------------------
sh.T06 = function(k)
	setup(true)
	return function(t)
		local hv = D.cast("Havoc")
		local spin = D.smooth(D.seg(t, 0.1, 1.4))
		local fall = D.out(D.seg(t, 1.4, 1.75))
		rack:PivotTo(rackPivot * CFrame.Angles(0, rad(720 * spin), 0))
		local pos = Q(7.4, IN, 2.0):Lerp(DOWNPOS, fall)
		D.put(hv, pos, 90 + 630 * spin, {ra = {100, 20, 80}, la = {100, 20, 80}, rl = {-20, 30, 20}, ll = {20, 30, 20}, lean = -10, head = {0, 10, 0}, cape = 70},
			tipCF(hv, 90 * fall, 0.7))
		D.face(hv, "shock")
		if fall > 0.9 and t < 1.9 then D.shake = 0.7 end
		D.camSet(Q(1.6, 6.4, -5.5), Q(7.2, 3.0, 2.2), 56)
	end
end

-- T07 · B07 · Velocity's eyes narrow behind the goggles ----------------------------------------------------------
sh.T07 = function(k)
	setup(true)
	return function(t)
		local ve = D.cast("Velocity")
		velPose(ve, {head = {0, -5, 0}}); D.face(ve, t < 0.5 and "strain" or "stern")
		havocDown(t)
		local h = ve.Head.Position
		D.camPath({p = {{0, h + V3(5.0, 0.4, 1.0)}, {k.dur, h + V3(3.8, 0.3, 0.7)}}, l = {{0, h}, {k.dur, h}}, f = {{0, 34}, {k.dur, 28}}}, t, 0.08, D.smooth)
	end
end

-- T08 · B08 · "GLACIER… STRIKE!" ice aura, snow indoors, eye close-up, orbit, choir --------------------------------
sh.T08 = function(k)
	setup(true)
	local ve = D.cast("Velocity")
	local a, e, f, l = aura(ve, C(150, 220, 255), 60)
	snow(VPOS)
	return function(t)
		local g = D.smooth(D.seg(t, 0, 1.2))
		e.Rate = 60 + 220 * g; f.Rate = 30 + 120 * g; l.Brightness = 2 + 4 * g
		velPose(ve, {ra = {-50 - 20 * g, 10, 40}, la = {80, 10, 40}, head = {0, -10, 0}}); D.face(ve, "yell")
		havocDown(t)
		D.cc.TintColor = C(225 - 30 * g, 240, 255)
		D.shake = math.max(D.shake, 0.2 + 0.4 * g)
		local h = ve.Head.Position
		local ang = rad(-5 + 60 * D.ease(D.seg(t, 0.35, k.dur)))
		local orbit = VPOS + V3(sin(ang) * 6.5, 2.8, -cos(ang) * 6.5)
		local w = D.smooth(D.seg(t, 0.25, 0.6))
		local cp = (h + V3(3.4, 0.3, -1.0)):Lerp(orbit, w)
		local lk = h:Lerp(VPOS + V3(0, 3.0, 0), w)
		D.camPath({p = {{0, cp}, {k.dur, cp}}, l = {{0, lk}, {k.dur, lk}}, f = {{0, 30 + 34 * w - 10 * g}, {k.dur, 30 + 34 * w - 10 * g}}, r = {{0, -10 * w}, {k.dur, -10 * w}}}, t, 0.25)
	end
end

-- T09 · B09 · PAYOFF: the fist inches forward in laggy stutter frames, a buffering ring spins over it -------------------
local function fistStep(t) return math.min(1, floor(t * 3) / 12) end
local function velPunch(ve, u)
	velPose(ve, {ra = {25 + 60 * u, 0, 8}, la = {70, 5, 60}, head = {0, -5, 0}})
	D.face(ve, "strain")
end
sh.T09 = function(k)
	setup(true)
	return function(t)
		local ve = D.cast("Velocity")
		velPunch(ve, fistStep(t))
		havocDown(t)
		local cam = Q(5.8, 4.6, -8.0)
		local fp = hand(ve, "R").Position
		buffer:PivotTo(CFrame.lookAt(fp + V3(1.2, 2.8, -3.5), cam) * CFrame.Angles(0, 0, -t * 7))
		D.camSet(cam, Q(5.8, 3.0, 0.8), 58)
	end
end

-- T10 · B09 end · close-up: the fist, still a long way from Havoc's shoulder ------------------------------------------
sh.T10 = function(k)
	setup(true)
	return function(t)
		local ve = D.cast("Velocity")
		velPunch(ve, 0.7 + 0.02 * floor(t * 2))
		havocDown(t, 20)
		local fp = hand(ve, "R").Position
		D.camPath({p = {{0, Q(5.2, 2.4, -6.4)}, {k.dur, Q(5.2, 2.3, -5.6)}}, l = {{0, Q(5.0, 1.4, 0.2)}, {k.dur, Q(5.0, 1.4, 0.2)}}, f = {{0, 52}, {k.dur, 46}}}, t, 0.06)
	end
end

-- T11 · B11 · the cashier sweeps around the two "fighters" without looking up. High wide ------------------------------
sh.T11 = function(k)
	setup(true)
	return function(t)
		local ve = D.cast("Velocity")
		velPunch(ve, 0.75)
		havocDown(t)
		local mid = Q(5.9, IN, 0.9)
		local a = rad(-120 + 150 * D.seg(t, 0, k.dur))
		local pos = mid + V3(cos(a) * 4.6, 0, sin(a) * 3.2)
		local sw = sin(t * 6)
		local ca = cashierAt(pos, math.deg(a) + 180 + 90, t, {ra = {55 + 10 * sw, 30, 25}, la = {45 + 10 * sw, -10, 15}, lean = 18, head = {0, -25, 0}})
		local hp = (ca.RightHand.Position + ca.LeftHand.Position) / 2
		broom:PivotTo(CFrame.lookAt(hp, hp + V3(cos(a + 1.57), -2.2, sin(a + 1.57)) + V3(0, 0, 0)) * CFrame.Angles(rad(90), 0, 0) * CFrame.new(0, 0.8, 0) * CFrame.Angles(0, 0, rad(10 * sw)))
		D.camSet(Q(5.8, 14, -8.5), Q(5.8, 0.5, 0.8), 58)
	end
end

-- T12 · B12 · the ground shakes: cans rattle on the counter, one falls off ------------------------------------------------
sh.T12 = function(k)
	setup("closed")
	local c = D.prop("FizzCan", V3(0.8, 0.45, 0.45), CFrame.new(), C(230, 40, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
	return function(t)
		D.shake = 0.55 + 0.25 * sin(t * 3)
		local f = D.seg(t, 0.9, 1.35)
		local y = 3.98 - 3.6 * f * f
		local z = -12.25 + 0.9 * f
		c.CFrame = CFrame.new(Q(8.6 + 0.03 * sin(t * 40), y, z)) * CFrame.Angles(rad(200 * f), 0, rad(90 + 4 * sin(t * 33)))
		if f >= 1 then c.CFrame = CFrame.new(Q(8.6, IN + 0.22, -11.1)) * CFrame.Angles(rad(90), 0, 0) end
		lights(1.4 * (0.85 + 0.15 * sin(t * 25)))
		D.camSet(Q(7.0, 5.0, -8.6), Q(9.2, 3.7, -12.8), 50)
	end
end

-- T13 · B13 · both freeze and look at each other ----------------------------------------------------------------------
sh.T13 = function(k)
	setup(true)
	return function(t)
		local ve = D.cast("Velocity")
		local turn = D.smooth(D.seg(t, 0.3, 0.7))
		velPunch(ve, 0.75)
		velPose(ve, {ra = {70, 0, 8}, la = {70, 5, 60}, head = {35 * turn, -5, 0}})
		D.face(ve, "shock")
		local hv = havocDown(t * 0.2, 30 * turn)
		D.face(hv, "shock")
		D.shake = 0.15
		D.camSet(Q(5.9, 4.4, -8.5), Q(5.9, 3.0, 0.8), 60)
	end
end

-- T14 · B14 · a huge shadow sweeps across the store window --------------------------------------------------------------
sh.T14 = function(k)
	setup(true)
	local slab = D.prop("Shadow", V3(1, 40, 26), CFrame.new(), C(0, 0, 0))
	slab.Transparency = 0.25
	return function(t)
		local u = D.smooth(D.seg(t, 0.1, k.dur))
		slab.CFrame = CFrame.new(Q(-6, 12, -40 + 60 * u))
		lights(1.4 - 0.8 * math.max(0, 1 - math.abs(u - 0.5) * 3))
		havocDown(t, 25)
		D.cc.TintColor = C(255 - 60 * (1 - math.abs(u - 0.5) * 2), 250 - 60 * (1 - math.abs(u - 0.5) * 2), 242)
		D.camPath({p = {{0, Q(12, 5.2, -6)}, {k.dur, Q(11.4, 5.0, -5.4)}}, l = {{0, Q(0, 5.5, 1)}, {k.dur, Q(0, 5.5, 1)}}, f = {{0, 62}, {k.dur, 58}}}, t, 0.1)
	end
end

-- T15–T19 · General Gravity outside ------------------------------------------------------------------------------------
local GPOS = Q(-9, OUT, -2)
local ATTN = {ra = {0, 0, 4}, la = {0, 0, 4}, rl = {0, 0, 2}, ll = {0, 0, 2}, head = {0, 4, 0}, lean = -3}
sh.T15 = function(k)
	setup()
	return function(t)
		local gv = D.cast("Gravity")
		D.put(gv, GPOS, -90, ATTN); D.face(gv, "stern")
		D.shake = t < 0.3 and 0.6 or 0
		D.camPath({p = {{0, Q(-5.2, 1.0, -0.6)}, {k.dur, Q(-5.6, 0.9, -1.0)}}, l = {{0, Q(-9, 5.8, -2)}, {k.dur, Q(-9, 6.2, -2)}}, f = {{0, 62}, {k.dur, 56}}, r = {{0, 4}, {k.dur, 2}}}, t, 0.1, D.smooth)
	end
end

sh.T16 = function(k)
	setup()
	return function(t)
		local gv = D.cast("Gravity")
		local sal = D.out(D.seg(t, 0.15, 0.4))
		local tip = 90 * D.seg(t, 0.75, 1.35) ^ 2
		D.put(gv, GPOS, -90, {ra = {150 * sal, 25 * sal, 115 * sal}, la = {0, 0, 4}, rl = {0, 0, 2}, ll = {0, 0, 2}, head = {0, 4, 0}, lean = -3}, tipCF(gv, tip, 0.7))
		D.face(gv, tip < 80 and "yell" or "shock")
		if tip >= 89 and t < 1.6 then D.shake = 0.8 end
		local fol = D.smooth(D.seg(t, 0.8, 1.5))
		D.camSet(Q(-5.4, 1.2 + 1.6 * fol, -0.8), Q(-9, 5.0, -2):Lerp(gv.Head.Position, fol), 62)
	end
end

sh.T17 = function(k)
	setup()
	return function(t)
		local gv = D.cast("Gravity")
		local up = sin(math.min(1, D.seg(t, 0.2, 1.4)) * math.pi) * 35
		D.put(gv, GPOS, -90, {ra = {-20, 0, 30}, la = {20, 10, 60}, rl = {0, 0, 2}, ll = {0, 0, 2}, head = {0, 4, 0}}, tipCF(gv, 90 - up, 0.7))
		D.face(gv, up > 5 and "strain" or "pain")
		D.camSet(Q(-14, 3.0, -9), Q(-9, 1.0, -5.5), 46)
	end
end

sh.T18 = function(k)
	setup()
	return function(t)
		local gv = D.cast("Gravity")
		local z = -32 + 7 * t
		local pos = Q(-3.2, OUT, z)
		local h = hipH(gv)
		local roll = (7 * t) / 0.9
		D.put(gv, pos, 0, ATTN, CFrame.new(0, -h + 0.75, 0) * CFrame.Angles(0, 0, rad(90)) * CFrame.Angles(0, roll, 0))
		D.face(gv, "yell")
		D.camPath({p = {{0, pos + V3(-8, 8, 5)}, {k.dur, pos + V3(-8, 8, 5)}}, l = {{0, pos + V3(0, 0.5, 0)}, {k.dur, pos + V3(0, 0.5, 0)}}, f = {{0, 55}, {k.dur, 55}}}, t, 0.12)
	end
end

sh.T19 = function(k)
	setup()
	return function(t)
		local gv = D.cast("Gravity")
		local h = hipH(gv)
		D.put(gv, Q(-3.2, OUT, -9), 0, ATTN, CFrame.new(0, -h + 0.75, 0) * CFrame.Angles(0, 0, rad(90)) * CFrame.Angles(0, 2.2, 0))
		D.face(gv, "yell")
		D.cc.Saturation = -0.9; D.cc.TintColor = C(255, 225, 170); D.cc.Contrast = 0.15
		D.camSet(Q(-11, 6.5, -16), Q(-1, 2.5, -2), 52)
	end
end
end
