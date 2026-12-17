local m=game.ReplicatedStorage.Shots.C_truce
m.Source=[========[-- The Sub-Human League · Part 3 "The Ultimate Truce"
-- Same QUIK-MART frame: Q(x, y, z) = origin (4, 1.8, 205) + offset. +x = into the store, front wall x = 0, street at x < 0.
-- Floor inside y = 0.4, sidewalk y = 0, road y = -0.7 (kerb at x = -34). Grass planter x -12..-17, z -7..5 (top y 0.52).
-- Zebra crossing on the road at z = 30, walk sign at Q(-33, 8, 25.5). Yaw: 90 faces -x, -90 faces +x, 0 faces -z, 180 faces +z.
return function(D)
local sh, C = D.shots, D.C
local V3 = Vector3.new
local O = V3(4, 1.8, 205)
local function Q(x, y, z) return O + V3(x, y, z) end
local IN, OUT, ROAD = 0.4, 0, -0.7
local rad, sin, cos, floor, abs = math.rad, math.sin, math.cos, math.floor, math.abs
local store = workspace:FindFirstChild("QuikMart")
local P2, P3 = workspace:FindFirstChild("Props2"), workspace:FindFirstChild("Props3")
local street = store:FindFirstChild("Street3")
local AWAY = CFrame.new(0, -200, 0)

-- helpers ---------------------------------------------------------------------------------------------
local fluoros = {}
for _, d in ipairs(store:GetDescendants()) do if d:IsA("SurfaceLight") and d.Parent.Name == "Fluoro" then table.insert(fluoros, d) end end
local function lights(b) for _, l in ipairs(fluoros) do l.Brightness = b end end
local doorL, doorR = store:FindFirstChild("DoorL"), store:FindFirstChild("DoorR")
local dlZ, drZ = doorL.CFrame, doorR.CFrame
local function doors(open) doorL.CFrame = dlZ * CFrame.new(0, 0, -3.9 * open); doorR.CFrame = drZ * CFrame.new(0, 0, 3.9 * open) end
local rack = store:FindFirstChild("ChipRack")
local rackPivot = rack:GetPivot()
local function park(m) if m then m:PivotTo(AWAY) end end
local function signWalk(on) street.Walk.Transparency = on and 0 or 1; street.Hand.Transparency = on and 1 or 0 end
local function setup(where, look)
	D.look(look or "comedy")
	D.hide(workspace:FindFirstChild("Endorsed Models"))
	if where == "in" or where == "closed" then D.hide(workspace.City_Template:FindFirstChild("Vehicles")) end
	if where == "closed" then D.hide(workspace.City_Template) end
	if look == "sunset" then D.cc.Saturation = 0.3; D.cc.Contrast = 0.12; D.cc.TintColor = C(255, 214, 175)
	else D.cc.Saturation = 0.28; D.cc.Contrast = 0.08; D.cc.TintColor = C(255, 250, 242) end
	lights(1.4); doors(0); rack:PivotTo(rackPivot); signWalk(true)
	park(P2.Broom); park(P2.Buffer)
	for _, n in ipairs({"Basket", "Ticket1", "Ticket2", "Drink", "PoliceBar", "Car"}) do park(P3:FindFirstChild(n)) end
end
local function aura(pos, col, rate)
	local a = D.anchorAt(pos + V3(0, -0.5, 0), V3(3, 5, 3))
	local e = D.emitter(a, {Texture = D.TEX.spark, Color = D.CS(col), LightEmission = 1, Size = D.NS({D.NSK(0, 0.9), D.NSK(1, 0)}),
		Lifetime = NumberRange.new(0.5, 0.9), Rate = rate or 120, Speed = NumberRange.new(4, 9), SpreadAngle = Vector2.new(25, 25),
		Acceleration = V3(0, 8, 0), ZOffset = 1})
	local f = D.emitter(a, {Texture = D.TEX.fire, Color = D.CS(col), LightEmission = 0.8, Size = D.NS({D.NSK(0, 2.2), D.NSK(1, 0.4)}),
		Transparency = D.NS({D.NSK(0, 0.4), D.NSK(1, 1)}), Lifetime = NumberRange.new(0.4, 0.7), Rate = (rate or 120) * 0.6, Speed = NumberRange.new(2, 5),
		Acceleration = V3(0, 10, 0)})
	local l = D.light(a, col, 16, 3)
	return a, e, f, l
end
local function sweat(m)
	local a = D.anchorAt(m.Head.Position, V3(1.2, 1.2, 1.2))
	local e = D.emitter(a, {Texture = D.TEX.spark, Color = D.CS(C(170, 220, 255)), LightEmission = 0.3, Size = D.NS({D.NSK(0, 0.35), D.NSK(1, 0.15)}),
		Lifetime = NumberRange.new(0.4, 0.7), Rate = 40, Speed = NumberRange.new(5, 9), SpreadAngle = Vector2.new(70, 70), Acceleration = V3(0, -30, 0)})
	return a, e
end
local function hipH(m) local c = D.info(m); return c.footY * c.s end
local function tipCF(m, deg, lift)
	local h = hipH(m)
	return CFrame.new(0, -h, 0) * CFrame.Angles(0, 0, rad(deg)) * CFrame.new(0, h, 0) + V3(0, (lift or 0) * deg / 90, 0)
end
local function standScale(m) D.scale(m, 1) end

-- General Gravity lying along z (the doorway), rolling about his own long axis as he moves along x.
-- roll = angle about the body axis; UP = the roll angle that puts him on his back, face to the sky.
local UP = -math.pi / 2
local LIE = {ra = {0, 0, 4}, la = {0, 0, 4}, rl = {0, 0, 2}, ll = {0, 0, 2}, head = {0, 4, 0}, lean = -3}
local function gravLie(pos, roll, pose, lift)
	local gv = D.cast("Gravity")
	local h = hipH(gv)
	D.put(gv, pos + V3(0, lift or 0, 0), 90, pose or LIE, CFrame.new(0, -h + 0.75, 0) * CFrame.Angles(0, 0, rad(90)) * CFrame.Angles(0, roll, 0))
	return gv
end
local DOORX = -2.4                    -- where he rests against the glass
local GBACK = Q(DOORX - 0.6, OUT, 0)  -- after the bounce: on his back, just off the doors
local function turtle(t, amt)          -- limbs flail in the air
	amt = amt or 1
	local w, v = sin(t * 9), cos(t * 11)
	return {ra = {90 + 35 * w * amt, 20, 30 + 30 * v * amt}, la = {90 - 35 * v * amt, 20, 30 + 30 * w * amt},
		rl = {70 + 30 * v * amt, 30 + 20 * w * amt, 0}, ll = {70 - 30 * w * amt, 30 + 20 * v * amt, 0}, head = {20 * w * amt, 10, 0}, lean = 0}
end
-- the two heroes, outside, either end of him
local HV_OUT, VE_OUT = Q(-4.2, OUT, -5.6), Q(-7.2, OUT, -6.6)
local function heroIdle(t, m, pos, yaw, face, extra)
	D.put(m, pos, yaw, D.idle(t, m.Name == "Havoc" and 2 or 5, extra or {})); D.face(m, face or "neutral")
end
local function cashierAt(pos, yaw, t, extra)
	local ca = D.cast("Cashier")
	D.put(ca, pos, yaw, D.idle(t, 3, extra or {la = {40, -15, 60}, ra = {10, 0, 20}}))
	D.face(ca, "bored")
	return ca
end
local function holdIn(model, part, off) model:PivotTo(part.CFrame * (off or CFrame.new())) end

-- U01 · C01 · slow-mo: Gravity rolls into the glass doors, clunk --------------------------------------------------
sh.U01 = function(k)
	setup("out")
	return function(t)
		local u = D.smooth(D.seg(t, 0, k.dur - 0.4))
		local x = -10 + (DOORX + 10) * u
		gravLie(Q(x, OUT, 0), -(x + 10) / 0.9, LIE); D.face(D.cast("Gravity"), "yell")
		if t > k.dur - 0.45 and t < k.dur - 0.25 then D.shake = 0.6 end
		D.camPath({p = {{0, Q(-1.2, 1.1, -7.5)}, {k.dur, Q(-1.0, 1.0, -6.8)}}, l = {{0, Q(-5, 1.2, 0)}, {k.dur, Q(-2.6, 1.2, 0)}}, f = {{0, 58}, {k.dur, 52}}}, t, 0.1, D.smooth)
	end
end

-- U02 · C02 · …and bounces off: lands on his back, flailing like a turtle ------------------------------------------
sh.U02 = function(k)
	setup("out")
	return function(t)
		local b = D.out(D.seg(t, 0, 0.45))
		local hop = 1.3 * sin(math.min(1, t / 0.45) * math.pi)
		local x = DOORX - 0.6 * b
		local rollTo = D.smooth(D.seg(t, 0, 0.45))
		local startRoll = -(DOORX + 10) / 0.9
		local roll = startRoll + (UP - startRoll + math.pi * 2 * math.floor((startRoll - UP) / (math.pi * 2) + 0.5)) * rollTo
		local gv = gravLie(Q(x, OUT, 0), roll, turtle(t, D.seg(t, 0.35, 0.6)), hop)
		D.face(gv, t < 0.4 and "shock" or "fear")
		D.camSet(Q(-6.5, 3.2, -5.5), Q(-2.8, 0.8, 0), 54)
	end
end

-- U03 · C03 · epic low wide of the "disaster" --------------------------------------------------------------------
sh.U03 = function(k)
	setup("out")
	return function(t)
		local gv = gravLie(GBACK, UP, turtle(t, 0.5)); D.face(gv, "fear")
		D.camPath({p = {{0, Q(-10.5, 0.8, 10)}, {k.dur, Q(-9.5, 0.9, 9)}}, l = {{0, Q(-2.5, 2.6, 0)}, {k.dur, Q(-2.5, 3.0, 0)}}, f = {{0, 62}, {k.dur, 58}}, r = {{0, -8}, {k.dur, -6}}}, t, 0.1, D.smooth)
	end
end

-- U04 · C04 · a shopper with a basket stares at the blocked door and sighs -----------------------------------------
sh.U04 = function(k)
	setup("out")
	return function(t)
		local gv = gravLie(GBACK, UP, turtle(t, 0.4)); D.face(gv, "fear")
		local s1 = D.cast("Shopper1")
		local sigh = D.smooth(D.seg(t, 0.6, 1.3))
		D.put(s1, Q(-6.6, OUT, -3.8), -70, D.idle(t, 4, {la = {25, 5, 70}, ra = {6 - 4 * sigh, 4, 10}, lean = 4 + 10 * sigh, head = {0, -6 - 14 * sigh, 0}}))
		D.face(s1, sigh > 0.3 and "sad" or "bored")
		holdIn(P3.Basket, s1.LeftLowerArm, CFrame.new(0, -0.6, -0.4) * CFrame.Angles(rad(90), 0, 0))
		D.camSet(Q(-12.5, 5.4, 6.5), Q(-4.2, 1.8, -0.8), 58)
	end
end

-- U05 · C05 · inside: Havoc wriggles out from the rack; Velocity's punch finally finishes… on empty air -------------
local VPOS = Q(3.0, IN, 0.3)
local DOWNPOS = Q(11.4, IN, -0.2)
local CROUCH = {lean = 50, rl = {-25, 50, 0}, ra = {-40, 10, 30}, la = {70, 5, 60}, head = {0, -35, 0}, cape = 10, ll = {65, 85, 0}}
sh.U05 = function(k)
	setup("in")
	return function(t)
		local hv, ve = D.cast("Havoc"), D.cast("Velocity")
		-- Havoc: wriggle 0..1.6 s, slide out along +x, then stand
		local wr = D.seg(t, 0, 1.6)
		local up = D.smooth(D.seg(t, 1.6, 2.4))
		local fl = 25 * sin(t * 14) * (1 - up)
		local pos = DOWNPOS + V3(0.8 * wr, 0, 0)
		D.put(hv, pos, 0, {ra = {80 + fl, 20, 40}, la = {80 - fl, 20, 60}, rl = {20 + fl, 10, 0}, ll = {-20 - fl, 10, 0}, cape = 30 - 40 * up, lean = 20 * (1 - up)},
			tipCF(hv, 90 * (1 - up), 0.7))
		D.face(hv, "strain")
		-- Velocity: the fist completes in the last second, hits nothing, wobbles
		local u = 0.75 + 0.25 * D.seg(t, k.dur - 1.3, k.dur - 0.6)
		local wob = (t > k.dur - 0.6) and 6 * sin(t * 30) or 0
		local p = table.clone(CROUCH)
		p.ra = {25 + 60 * u + wob, 0, 8}; p.la = {70, 5, 60}; p.head = {0, -5, 0}
		D.put(ve, VPOS + V3(0, -0.55, 0), -90, p)
		D.face(ve, t > k.dur - 0.6 and "shock" or "strain")
		D.camSet(Q(6.8, 5.0, -10.0), Q(7.2, 2.6, 0.4), 68)
	end
end

-- U06 · C06 · the sworn enemies walk outside side by side in slow-mo… and share a silent nod -------------------------
sh.U06 = function(k)
	setup("out")
	return function(t)
		local gv = gravLie(GBACK, UP, turtle(t, 0.3)); D.face(gv, "fear")
		local hv, ve = D.cast("Havoc"), D.cast("Velocity")
		local wk = D.seg(t, 0, k.dur - 1.0)
		local z = 13 - 6.5 * D.smooth(wk)
		local ph = t * 3.2
		local stop = D.smooth(D.seg(t, k.dur - 1.1, k.dur - 0.8))
		local nod = sin(D.seg(t, k.dur - 0.8, k.dur - 0.2) * math.pi)
		local pw = (D.walk(ph, 0.8 * (1 - stop), {}))
		pw.head = {-25 * stop, 25 * nod, 0}; pw.cape = -10
		D.put(hv, Q(-6.6, OUT, z), 0, pw); D.face(hv, "stern")
		local pv = (D.walk(ph + 1.5, 0.8 * (1 - stop), {}))
		pv.head = {25 * stop, 25 * nod, 0}; pv.cape = -10
		D.put(ve, Q(-9.4, OUT, z), 0, pv); D.face(ve, "stern")
		D.camPath({p = {{0, Q(-8.0, 3.6, -2.0)}, {k.dur, Q(-8.0, 3.8, -1.0)}}, l = {{0, Q(-8.0, 3.8, 9)}, {k.dur, Q(-8.0, 4.2, 6.5)}}, f = {{0, 50}, {k.dur, 44}}}, t, 0.1, D.smooth)
	end
end

-- U07 · C07 · "…only mild teamwork": they each grab one of Gravity's arms ------------------------------------------
local ARMS = {ra = {175, -12, 0}, la = {0, 95, 0}, rl = {0, 0, 2}, ll = {0, 0, 2}, head = {0, 10, 0}, lean = 0}
-- each hero stands beyond one of Gravity's hands (outward from his body), leaning back and pulling
local function grabbers(t, strain)
	local gv = gravLie(GBACK, UP, ARMS); D.face(gv, "bored")
	local hv, ve = D.cast("Havoc"), D.cast("Velocity")
	local c = gv.HumanoidRootPart.Position
	local s = strain or 0
	local function grab(m, hp)
		local d = V3(hp.X - c.X, 0, hp.Z - c.Z)
		d = d.Magnitude > 0.1 and d.Unit or V3(-1, 0, 0)
		local pos = V3(hp.X, Q(0, OUT, 0).Y, hp.Z) + d * (2.5 + 0.25 * s)
		local yaw = math.deg(math.atan2(d.X, d.Z))      -- faces back toward the hand (-d)
		D.put(m, pos, yaw, {ra = {55 + 10 * s, 5, 10}, la = {55 + 10 * s, 5, 10}, rl = {-20 - 15 * s, 25, 4}, ll = {30, 10, 4}, lean = -10 - 15 * s, head = {0, -20, 0}, cape = 10 + 30 * s})
	end
	grab(hv, gv.LeftHand.Position); grab(ve, gv.RightHand.Position)
	return gv, hv, ve
end
sh.U07 = function(k)
	setup("out")
	return function(t)
		local g = D.smooth(D.seg(t, 0.2, 1.0))
		local gv, hv, ve = grabbers(t, 0)
		if g < 1 then   -- walk in from the ends
			D.put(hv, HV_OUT:Lerp(hv.HumanoidRootPart.Position - V3(0, hipH(hv), 0), g), -90 + 0, D.idle(t, 2, {})); D.face(hv, "stern")
			D.put(ve, VE_OUT:Lerp(ve.HumanoidRootPart.Position - V3(0, hipH(ve), 0), g), -90, D.idle(t, 5, {})); D.face(ve, "stern")
			if g > 0.9 then grabbers(t, 0) end
		end
		D.face(hv, "stern"); D.face(ve, "hero")
		D.camSet(Q(-13, 5.0, -6.5), Q(-4.8, 2.0, 2.6), 58)
	end
end

-- U08 · C08 + C08b · "COMBINED… ULTIMATE… TITAN… HEAVE!" red + blue auras, lightning, sweat, camera spin -------------
sh.U08 = function(k)
	setup("out")
	local gv, hv, ve = grabbers(0, 0)
	local _, e1, f1, l1 = aura(hv.HumanoidRootPart.Position, C(255, 40, 20), 60)
	local _, e2, f2, l2 = aura(ve.HumanoidRootPart.Position, C(60, 150, 255), 60)
	local _, s1 = sweat(hv); local _, s2 = sweat(ve)
	return function(t)
		local g = D.smooth(D.seg(t, 0, k.dur * 0.7))
		gv, hv, ve = grabbers(t, 0.6 + 0.4 * sin(t * 20))
		D.face(hv, "yell"); D.face(ve, "yell")
		for _, e in ipairs({e1, e2}) do e.Rate = 60 + 260 * g end
		for _, f in ipairs({f1, f2}) do f.Rate = 30 + 160 * g end
		l1.Brightness = 2 + 5 * g; l2.Brightness = 2 + 5 * g
		s1.Rate = 20 + 60 * g; s2.Rate = 20 + 60 * g
		local bolt = (floor(t * 6) % 4 == 0) and g > 0.3
		D.cc.Brightness = bolt and 0.12 or 0.02
		D.cc.TintColor = C(255, 225 - 40 * g, 235)
		D.shake = math.max(D.shake, 0.2 + 0.6 * g)
		local ang = rad(-120 + 220 * D.ease(D.seg(t, 0, k.dur)))
		local c = Q(-4.6, OUT, 2.5)
		local cp = c + V3(cos(ang) * 11.5, 3.2 + 1.5 * g, sin(ang) * 9.5)
		D.camPath({p = {{0, cp}, {k.dur, cp}}, l = {{0, c + V3(0, 1.8, 0)}, {k.dur, c + V3(0, 1.8, 0)}}, f = {{0, 66 - 14 * g}, {k.dur, 66 - 14 * g}}, r = {{0, 12 * g}, {k.dur, 12 * g}}}, t, 0.3)
	end
end

-- U09 · C09 · PAYOFF: flat locked wide, two titans straining, Gravity does not move one stud -----------------------
sh.U09 = function(k)
	setup("out")
	return function(t)
		local gv, hv, ve = grabbers(t, 0.85 + 0.15 * sin(t * 25))
		D.face(hv, "strain"); D.face(ve, "strain"); D.face(gv, "bored")
		D.camSet(Q(-12.5, 3.8, -7.5), Q(-4.8, 2.0, 2.6), 58)
	end
end

-- U10 · C10 · inside: the cashier, sipping a drink, completely fine ---------------------------------------------
sh.U10 = function(k)
	setup("closed")
	return function(t)
		local sip = 0.5 + 0.5 * sin(t * 2.2)
		local ca = cashierAt(Q(9.0, IN, -15.4), 180, t, {ra = {95 + 25 * sip, 10, 110 + 10 * sip}, la = {20, 0, 30}, head = {0, 5, 0}})
		holdIn(P3.Drink, ca.RightHand, CFrame.new(0, 0.1, -0.3))
		D.face(ca, sip > 0.6 and "happy" or "bored")
		D.camPath({p = {{0, Q(9.8, 5.6, -10.8)}, {k.dur, Q(9.7, 5.6, -11.5)}}, l = {{0, Q(8.4, 5.0, -15.4)}, {k.dur, Q(8.4, 5.0, -15.4)}}, f = {{0, 50}, {k.dur, 44}}}, t, 0.05, D.smooth)
	end
end

-- U11 · C11 · then a kid walks up (tiny, squeezes in between the door and Gravity) ------------------------------------
local KIDS = 0.55
local function kidAt(pos, yaw, pose) local kd = D.cast("Kid"); D.scale(kd, KIDS); D.put(kd, pos, yaw, pose); D.face(kd, "neutral"); return kd end
sh.U11 = function(k)
	setup("out")
	return function(t)
		local gv = gravLie(GBACK, UP, ARMS); D.face(gv, "bored")
		heroIdle(t, D.cast("Havoc"), HV_OUT, 160, "pain", {lean = 20, ra = {10, 10, 10}, la = {10, 10, 10}})
		heroIdle(t, D.cast("Velocity"), VE_OUT, 170, "pain", {lean = 20, ra = {10, 10, 10}, la = {10, 10, 10}})
		local u = D.seg(t, 0, k.dur)
		kidAt(Q(-0.9, OUT, 9 - 7.6 * u), 0, (D.walk(t * 9, 1, {})))
		D.camSet(Q(-9.5, 2.6, 7.5), Q(-1.6, 1.4, 2.0), 52)
	end
end

-- U12 · C12 · taps him once, and Gravity rolls off into the grass; the kid walks into the store ---------------------
sh.U12 = function(k)
	setup("out")
	return function(t)
		local tap = sin(D.seg(t, 0.2, 0.6) * math.pi)
		local r = D.smooth(D.seg(t, 0.6, 2.6))
		local x = GBACK.X - O.X - 11.8 * r
		local onGrass = D.smooth(D.seg(x, -11.0, -12.4)) * 0.52
		local gv = gravLie(Q(x, OUT, 0), UP - (x - (GBACK.X - O.X)) / 0.9, ARMS, onGrass); D.face(gv, r > 0 and r < 1 and "shock" or "bored")
		heroIdle(t, D.cast("Havoc"), HV_OUT, 160, r > 0.2 and "shock" or "pain", {lean = 10})
		heroIdle(t, D.cast("Velocity"), VE_OUT, 170, r > 0.2 and "shock" or "pain", {lean = 10})
		local walkIn = D.seg(t, 2.0, k.dur)
		doors(D.smooth(D.seg(t, 1.9, 2.4)))
		if walkIn <= 0 then
			kidAt(Q(-0.9, OUT, 1.4), 90, {ra = {80 * tap, 0, 0}, la = {5, 5, 10}})
		else
			kidAt(Q(-0.9 + 4 * walkIn, OUT, 1.4 - 1.2 * walkIn), -90, (D.walk(t * 9, 1, {})))
		end
		D.camSet(Q(-9.5, 7.0, 11.5), Q(-6.5, 0.8, 0), 58)
	end
end

-- U13 · C13 · Havoc and Velocity, stunned -------------------------------------------------------------------------
sh.U13 = function(k)
	setup("out")
	return function(t)
		gravLie(Q(-14.2, OUT, 0), UP, ARMS, 0.52)
		heroIdle(t, D.cast("Havoc"), Q(-3.8, OUT, -2.0), 90, "shock", {ra = {20, 20, 30}, la = {20, 20, 30}})
		heroIdle(t, D.cast("Velocity"), Q(-3.8, OUT, 2.0), 90, "shock", {ra = {20, 20, 30}, la = {20, 20, 30}})
		D.camPath({p = {{0, Q(-11, 4.8, 0)}, {k.dur, Q(-9.5, 4.8, 0)}}, l = {{0, Q(-3.8, 4.6, 0)}, {k.dur, Q(-3.8, 4.6, 0)}}, f = {{0, 48}, {k.dur, 42}}}, t, 0.05, D.smooth)
	end
end

-- U14 · C14 · red/blue lights; two cops walk past Gravity in the bushes and hand each of them a ticket ----------------
sh.U14 = function(k)
	setup("out")
	return function(t)
		P3.PoliceBar:PivotTo(CFrame.new(Q(-24, 5.0, -2)))
		local fl = floor(t * 5) % 2 == 0
		P3.PoliceBar.Red.PointLight.Enabled = fl; P3.PoliceBar.Blue.PointLight.Enabled = not fl
		D.cc.TintColor = fl and C(255, 215, 215) or C(215, 225, 255)
		gravLie(Q(-14.2, OUT, 0), UP, ARMS, 0.52)
		local hv, ve = D.cast("Havoc"), D.cast("Velocity")
		heroIdle(t, hv, Q(-3.8, OUT, -2.0), 90, "nervous", {ra = {0, 5, 5}, la = {0, 5, 5}})
		heroIdle(t, ve, Q(-3.8, OUT, 2.0), 90, "nervous", {ra = {0, 5, 5}, la = {0, 5, 5}})
		local w = D.smooth(D.seg(t, 0, 1.6))
		local give = D.smooth(D.seg(t, 1.7, 2.1))
		local got = t > 2.2
		for i, z in ipairs({-2.0, 2.0}) do
			local cp = D.cast("Cop" .. i)
			local x = -22 + (22 - 6.6) * w
			local pose = w < 1 and (D.walk(t * 6 + i, 1, {})) or {}
			pose.ra = {20 + 70 * give, 0, 10}
			D.put(cp, Q(x, OUT, z + (i == 1 and -6 or 6) * (1 - w)), -90, pose); D.face(cp, "stern")
			local tk = P3["Ticket" .. i]
			local hero = i == 1 and hv or ve
			if got then
				holdIn(tk, hero.RightHand, CFrame.new(0, -0.3, -0.45) * CFrame.Angles(rad(90), 0, 0))
				D.put(hero, Q(-3.8, OUT, z), 90, {ra = {70, 0, 20}, la = {0, 5, 5}, head = {0, -25, 0}}); D.face(hero, "sad")
			else
				holdIn(tk, cp.RightHand, CFrame.new(0, -0.3, -0.45) * CFrame.Angles(rad(90), 0, 0))
			end
		end
		D.camSet(Q(-5.2, 4.6, -10.5), Q(-5.4, 3.0, 0), 62)
	end
end

-- U15 · C15 · bruised, broke, out of breath: they limp away in opposite directions --------------------------------
sh.U15 = function(k)
	setup("out", "sunset")
	return function(t)
		gravLie(Q(-14.2, OUT, 0), UP, ARMS, 0.52)
		local u = D.seg(t, 0, k.dur)
		local ph = t * 5
		local limp = abs(sin(ph)) * 0.25
		local ph1 = (D.walk(ph, 0.7, {lean = 25, head = {0, -25, 0}, ra = {10, 10, 10}, la = {70, 20, 60}, cape = -5}))
		D.put(D.cast("Havoc"), Q(-5.0, OUT, -2.0 - 9 * u) + V3(0, -limp, 0), 0, ph1); D.face(D.cast("Havoc"), "pain")
		local ph2 = (D.walk(ph + 1, 0.7, {lean = 25, head = {0, -25, 0}, ra = {70, 20, 60}, la = {10, 10, 10}, cape = -5}))
		D.put(D.cast("Velocity"), Q(-5.0, OUT, 2.0 + 9 * u) + V3(0, -limp, 0), 180, ph2); D.face(D.cast("Velocity"), "pain")
		D.camSet(Q(-19, 4.4, 0), Q(-4, 2.6, 0), 62)
	end
end

-- U16 · C16 · sunset wide, music swells -----------------------------------------------------------------------------
sh.U16 = function(k)
	setup("out", "sunset")
	return function(t)
		gravLie(Q(-14.2, OUT, 0), UP, turtle(t, 0.3), 0.52)
		D.camPath({p = {{0, Q(-26, 9, -22)}, {k.dur, Q(-25, 11, -20)}}, l = {{0, Q(-10, 4, 8)}, {k.dur, Q(-10, 5, 8)}}, f = {{0, 66}, {k.dur, 62}}}, t, 0.05, D.smooth)
	end
end

-- U17 · C17 · "HYPER… SONIC… DASH!" Velocity at the crosswalk, sprint pose, blue aura, sonic-boom ring ----------------
local KERB = Q(-32.6, OUT, 30)
local SPRINT = {lean = 45, rl = {-40, 60, 0}, ll = {50, 20, 0}, ra = {-60, 10, 20}, la = {70, 10, 60}, head = {0, -30, 0}, cape = 40}
sh.U17 = function(k)
	setup("out", "sunset")
	local ring = D.prop("Boom", V3(0.2, 1, 1), CFrame.new(), C(200, 235, 255), Enum.Material.Neon, Enum.PartType.Cylinder)
	local _, e, f, l = aura(KERB + V3(0, 2, 0), C(60, 150, 255), 60)
	return function(t)
		local g = D.smooth(D.seg(t, 0, k.dur * 0.8))
		local ve = D.cast("Velocity")
		D.put(ve, KERB + V3(0, -0.3 * g, 0), 90, SPRINT); D.face(ve, "yell")
		e.Rate = 60 + 260 * g; f.Rate = 30 + 160 * g; l.Brightness = 2 + 5 * g
		local b = D.seg(t, k.dur - 0.7, k.dur)
		ring.Size = V3(0.2, 1 + 16 * b, 1 + 16 * b); ring.Transparency = 0.2 + 0.8 * b
		ring.CFrame = CFrame.new(KERB + V3(-1.5, 2.6, 0)) * CFrame.Angles(0, 0, 0)
		D.shake = math.max(D.shake, 0.2 + 0.6 * g)
		local ang = rad(-150 + 100 * D.ease(D.seg(t, 0, k.dur)))
		local cp = KERB + V3(cos(ang) * 7.5, 2.4, sin(ang) * 7.5)
		D.camPath({p = {{0, cp}, {k.dur, cp}}, l = {{0, KERB + V3(0, 3.0, 0)}, {k.dur, KERB + V3(0, 3.0, 0)}}, f = {{0, 70 - 16 * g}, {k.dur, 70 - 16 * g}}, r = {{0, -10 * g}, {k.dur, -10 * g}}}, t, 0.3)
	end
end

-- U18 · C18 · PAYOFF: he inches onto the crossing; the walk sign turns red; a car honks -------------------------------
sh.U18 = function(k)
	setup("out", "sunset")
	return function(t)
		local ve = D.cast("Velocity")
		local inch = math.min(1, floor(t * 3) / 6)
		local x = -32.6 - 2.0 * inch
		local y = x < -34 and ROAD or OUT
		D.put(ve, Q(x, y, 30), 90, SPRINT); D.face(ve, t > 1.4 and "shock" or "strain")
		signWalk(t < 0.9)
		local cz = 78 - 36 * D.out(D.seg(t, 0.5, 1.6))
		P3.Car:PivotTo(CFrame.new(Q(-41, 0.9, cz)))
		D.shake = (t > 1.6 and t < 1.9) and 0.3 or 0
		D.camSet(Q(-26.5, 4.2, 18.5), Q(-37, 1.8, 32), 60)
	end
end

-- U19 · C19 · end card: the three of them (Gravity still lying in the grass), "THE SUB-HUMAN LEAGUE" -------------------
sh.U19 = function(k)
	setup("out", "sunset")
	return function(t)
		gravLie(Q(-14.2, OUT, 0), UP, turtle(t, 0.3), 0.52); D.face(D.cast("Gravity"), "fear")
		D.put(D.cast("Havoc"), Q(-9.5, OUT, -3.2), 105, {ra = {20, 30, 60}, la = {20, 30, 60}, rl = {-8, 5, 12}, ll = {8, 5, 12}, lean = -4, cape = -20}); D.face(D.cast("Havoc"), "evil")
		D.put(D.cast("Velocity"), Q(-9.5, OUT, 3.2), 75, {ra = {0, 15, 30}, la = {170, 10, 0}, rl = {-8, 5, 12}, ll = {8, 5, 12}, lean = -4, cape = -20}); D.face(D.cast("Velocity"), "hero")
		D.camPath({p = {{0, Q(-20, 1.6, 0)}, {k.dur, Q(-19, 1.4, 0)}}, l = {{0, Q(-10, 4.4, 0)}, {k.dur, Q(-10, 4.6, 0)}}, f = {{0, 62}, {k.dur, 58}}}, t, 0.05, D.smooth)
	end
end
end
]========]
_G.reload()
return #m.Source