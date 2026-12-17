-- The Sub-Human League · Part 1 "The Heist of the Century"
-- QUIK-MART frame: Q(x, y, z) = origin (4, 1.8, 205) + offset. +x = into the store, front wall at x = 0 (faces the road, -x).
-- Floor inside: y = 0.4. Sidewalk outside: y = 0. Yaw: 90 faces -x (out of the store), -90 faces +x (in), 0 faces -z, 180 faces +z.
-- RULE OF THE SERIES: wind-up shots = fast camera, FOV punches, aura, shake. Payoff shots = flat locked camera, still, quiet.
return function(D)
local sh, C = D.shots, D.C
local V3 = Vector3.new
local O = V3(4, 1.8, 205)
local function Q(x, y, z) return O + V3(x, y, z) end
local IN, OUT = 0.4, 0
local rad, sin, cos, noise = math.rad, math.sin, math.cos, math.noise
local store = workspace:FindFirstChild("QuikMart")
local ROT = 90   -- GUI rotation so text reads upright after the portrait clip is rotated (flip to -90 if upside down)

-- helpers -------------------------------------------------------------------------------------
local fluoros = {}
for _, d in ipairs(store:GetDescendants()) do if d:IsA("SurfaceLight") and d.Parent.Name == "Fluoro" then table.insert(fluoros, d) end end
local function lights(on, flick)
	for i, l in ipairs(fluoros) do l.Brightness = on and (flick and (noise(os.clock() * 9, i) > -0.1 and 1.4 or 0.1) or 1.4) or 0.1 end
end
local doorL, doorR = store:FindFirstChild("DoorL"), store:FindFirstChild("DoorR")
local dlZ, drZ = doorL.CFrame, doorR.CFrame
local function doors(open)   -- 0 closed .. 1 open
	doorL.CFrame = dlZ * CFrame.new(0, 0, -3.9 * open)
	doorR.CFrame = drZ * CFrame.new(0, 0, 3.9 * open)
end
local rack = store:FindFirstChild("ChipRack")
local rackPivot = rack:GetPivot()
local function setup(interior)
	D.look("comedy")
	D.hide(workspace:FindFirstChild("Endorsed Models"))       -- far-away kit buildings: never in shot, costs fps
	if interior then D.hide(workspace.City_Template:FindFirstChild("Vehicles")) end
	if interior == "closed" then D.hide(workspace.City_Template) end   -- no window in frame: skip the city (fps)
	D.cc.Saturation = 0.28; D.cc.Contrast = 0.08; D.cc.TintColor = C(255, 250, 242)
	lights(true); doors(0); rack:PivotTo(rackPivot)
end
local function title(text, col, t, t0, stroke)
	if not D.STUDIO_TITLES then return {} end   -- title cards are drawn by the editor (plan.json "title"), inside the safe zone
	local g = D.gui:FindFirstChild("Title")
	if not g then
		g = Instance.new("TextLabel"); g.Name = "Title"; g.BackgroundTransparency = 1; g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5); g.Font = Enum.Font.GothamBlack; g.TextScaled = true; g.Rotation = ROT
		local s = Instance.new("UIStroke"); s.Thickness = 6; s.Parent = g
		g.Parent = D.gui
	end
	local k = D.seg(t, t0, t0 + 0.18)
	local sc = 1 + 1.6 * (1 - D.out(k))       -- slam in from big
	g.Size = UDim2.fromOffset(560 * sc, 150 * sc)
	g.Text = text; g.TextColor3 = col; g.UIStroke.Color = stroke or C(0, 0, 0)
	g.TextTransparency = t < t0 and 1 or 0; g.UIStroke.Transparency = g.TextTransparency
	return g
end
local function clearTitle() local g = D.gui:FindFirstChild("Title"); if g then g:Destroy() end end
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
local function hand(m, side) return m[side == "L" and "LeftHand" or "RightHand"] end
local function attach(p, m, side, off) p.CFrame = hand(m, side).CFrame * (off or CFrame.new(0, -0.45, 0)) end
local function cashierIdle(t, sip)
	local ca = D.cast("Cashier")
	local pose = D.idle(t, 3, {la = sip and {150, -25, 115} or {40, -15, 60}, ra = {10, 0, 20}, head = {0, sip and -12 or 4, 0}})
	D.put(ca, Q(6.5, IN, -17.2), 180, pose)
	D.face(ca, "bored")
	return ca
end
local function can(m)
	local c = D.prop("FizzCan", V3(0.8, 0.45, 0.45), CFrame.new(), C(230, 40, 60), Enum.Material.Metal, Enum.PartType.Cylinder)
	return function() attach(c, m, "L", CFrame.new(0, -0.3, -0.25) * CFrame.Angles(0, 0, rad(90))) end
end
local function wind(m, amt, t) return 35 * amt + 18 * amt * sin(t * 13) end

local POWER = {rl = {-10, 25, 22}, ll = {-10, 25, 22}, ra = {40, 35, 110}, la = {40, 35, 110}, lean = 12}
local HERO = {ra = {15, 40, 115}, la = {15, 40, 115}, head = {0, -12, 0}, lean = -6, rl = {0, 0, 8}, ll = {0, 0, 8}}

-- S01 · A01 · epic drone over the city ----------------------------------------------------------
sh.S01 = function(k)
	setup(); clearTitle()
	return function(t)
		D.camPath({p = {{0, V3(-170, 140, 420)}, {k.dur, V3(-130, 95, 300)}}, l = {{0, V3(380, 20, 190)}, {k.dur, V3(320, 25, 200)}},
			f = {{0, 60}, {k.dur, 52}}, r = {{0, -4}, {k.dur, 2}}}, t, 0.1, D.smooth)
	end
end

-- S02 · A02 · hero flare… a cat on a fence yawns ---------------------------------------------------
sh.S02 = function(k)
	setup(); clearTitle()
	local base = Q(-3.5, 0, -27)
	for i = -3, 3 do D.prop("Picket", V3(0.3, 3.2, 0.6), CFrame.new(base + V3(0, 1.6, i * 0.9)), C(250, 250, 245)) end
	D.prop("Rail", V3(0.25, 0.3, 6.6), CFrame.new(base + V3(0, 2.6, 0)), C(250, 250, 245))
	local cat = {}
	local CO = C(240, 150, 60)
	cat.body = D.prop("CatBody", V3(1.6, 0.9, 0.9), CFrame.new(base + V3(0, 3.65, 0)), CO)
	cat.head = D.prop("CatHead", V3(0.8, 0.75, 0.8), CFrame.new(), CO)
	cat.earL = D.prop("Ear", V3(0.2, 0.3, 0.25), CFrame.new(), CO)
	cat.earR = D.prop("Ear", V3(0.2, 0.3, 0.25), CFrame.new(), CO)
	cat.tail = D.prop("Tail", V3(0.18, 1.3, 0.18), CFrame.new(), CO)
	cat.mouth = D.prop("Mouth", V3(0.05, 0.05, 0.3), CFrame.new(), C(120, 30, 40))
	cat.eyeL = D.prop("Eye", V3(0.05, 0.12, 0.12), CFrame.new(), C(20, 20, 20))
	cat.eyeR = D.prop("Eye", V3(0.05, 0.12, 0.12), CFrame.new(), C(20, 20, 20))
	return function(t)
		local y = D.smooth(D.seg(t, 1.0, 1.6)) * (1 - D.smooth(D.seg(t, 2.3, 2.7)))   -- yawn
		local hc = CFrame.new(base + V3(-0.95, 4.1, 0)) * CFrame.Angles(0, 0, rad(-18 * y))
		cat.head.CFrame = hc
		cat.earL.CFrame = hc * CFrame.new(0.1, 0.45, -0.25); cat.earR.CFrame = hc * CFrame.new(0.1, 0.45, 0.25)
		cat.mouth.CFrame = hc * CFrame.new(-0.41, -0.2, 0); cat.mouth.Size = V3(0.05, 0.05 + 0.3 * y, 0.3)
		cat.eyeL.CFrame = hc * CFrame.new(-0.41, 0.12, -0.18); cat.eyeR.CFrame = hc * CFrame.new(-0.41, 0.12, 0.18)
		cat.eyeL.Size = V3(0.05, 0.12 * (1 - 0.85 * y), 0.12); cat.eyeR.Size = cat.eyeL.Size
		cat.tail.CFrame = CFrame.new(base + V3(0.9, 3.9, 0)) * CFrame.Angles(rad(20 * sin(t * 3)), 0, rad(-30)) * CFrame.new(0, 0.5, 0)
		D.camPath({p = {{0, base + V3(-7, 5.5, -5)}, {k.dur, base + V3(-4.2, 4.6, -2.2)}}, l = {{0, base + V3(0, 3.8, 0)}, {k.dur, base + V3(-0.6, 4, 0)}},
			f = {{0, 40}, {k.dur, 30}}, r = {{0, 10}, {k.dur, 6}}}, t, 0.12, D.smooth)
	end
end

-- S03 · A03 · record scratch: Havoc shoves the PULL door --------------------------------------------
sh.S03 = function(k)
	setup(); clearTitle()
	local hv = D.cast("Havoc")
	return function(t)
		local push = 0.5 + 0.5 * sin(t * 9)
		D.put(hv, Q(-1.45 + 0.05 * push, OUT, 13.2), -90, {ra = {88, 8, 10}, la = {88, 8, 10}, lean = 18 + 6 * push, rl = {-25, 10, 0}, ll = {25, 15, 0}, head = {0, 5, 0}, cape = -14 - 6 * push})
		D.face(hv, "strain")
		D.camPath({p = {{0, Q(-5.5, 4.6, 7.2)}, {k.dur, Q(-5.3, 4.6, 7.4)}}, l = {{0, Q(-0.6, 4.4, 13)}, {k.dur, Q(-0.6, 4.4, 13)}}, f = {{0, 50}, {k.dur, 50}}}, t, 0.05)
	end
end

-- S04 · A04 · LORD HAVOC: thunder, 3 crash zooms, title ----------------------------------------------
sh.S04 = function(k)
	setup(); clearTitle()
	local hv = D.cast("Havoc")
	local tgt = Q(-1.8, OUT, 13.2)
	return function(t)
		D.put(hv, tgt, 90, D.idle(t, 2, {ra = {60, -30, 100}, la = {60, -30, 100}, head = {0, -8, 0}, lean = -5, cape = wind(hv, 1, t), rl = {0, 0, 10}, ll = {0, 0, 10}}))
		D.face(hv, "evil")
		local st = t < 0.7 and 1 or t < 1.4 and 2 or 3
		if st ~= (hv:GetAttribute("_st") or 0) then hv:SetAttribute("_st", st); D.shake = 0.9 end
		local head = tgt + V3(0, 4.9, 0)
		local cams = {{V3(-9, 3.5, 0), 48}, {V3(-5, 4.7, 0), 26}, {V3(-3.2, 4.95, 0), 12}}
		local c = cams[st]
		D.camSet(head + c[1] + V3(0, 0, 0.3 * sin(t * 30) * D.shake), head + V3(0, st == 3 and 0.1 or -1.2 * (3 - st) * 0.5, 0), c[2])
		D.shake = D.shake * 0.85
		D.cc.TintColor = st == 3 and C(255, 170, 170) or C(255, 215, 210)
		title("LORD HAVOC", C(230, 30, 40), t, 0.75)
	end
end

-- S05 · A05 · Anti-Strength: straining to lift a napkin ------------------------------------------------
sh.S05 = function(k)
	setup("closed"); clearTitle()
	local hv = D.cast("Havoc")
	local nap = store:FindFirstChild("Napkin")
	local napCF = nap.CFrame
	local fake = D.prop("Napkin2", V3(0.7, 0.03, 0.7), napCF, C(252, 252, 252), Enum.Material.Fabric)
	nap.Transparency = 1
	return function(t)
		local lift = D.smooth(D.seg(t, 0.6, k.dur)) * 0.35 + 0.04 * sin(t * 40)
		D.put(hv, Q(9.6, IN, -11.0), 0, {ra = {34 + lift * 25, 4, 8 + 30 * sin(t * 50) * 0.05}, la = {20, 15, 60}, lean = 14, side = 3 * sin(t * 35), head = {0, 18, 0}, cape = 6})
		D.face(hv, "strain")
		fake.CFrame = CFrame.new(hand(hv, "R").Position + V3(0, -0.55, 0)) * CFrame.Angles(rad(4 * sin(t * 30)), 0, 0)
		D.camPath({p = {{0, Q(13.4, 5.2, -14.4)}, {k.dur, Q(12.6, 5.0, -13.9)}}, l = {{0, Q(9.6, 4.0, -11.4)}, {k.dur, Q(9.6, 4.2, -11.3)}}, f = {{0, 46}, {k.dur, 38}}}, t, 0.25)
		if t >= k.dur then nap.Transparency = 0 end
	end
end

-- S06 · A06 · wide inside the store: Havoc points at the register ------------------------------------------
sh.S06 = function(k)
	setup(); clearTitle()
	local hv = D.cast("Havoc")
	store.Napkin.Transparency = 0
	local sip = nil
	return function(t)
		local p = D.smooth(D.seg(t, 0.1, 0.5))
		D.put(hv, Q(5.5, IN, -7.5), 10, {ra = {90 * p, 0, 0}, la = {30, -30, 100}, lean = -4, head = {-8, 0, 0}, cape = 14 + 4 * sin(t * 2)})
		D.face(hv, "evil")
		local ca = cashierIdle(t, true)
		sip = sip or can(ca); sip()
		D.camPath({p = {{0, Q(10.8, 8.6, -0.5)}, {k.dur, Q(10.4, 8.3, -1.2)}}, l = {{0, Q(5, 3.4, -12)}, {k.dur, Q(5, 3.4, -12)}}, f = {{0, 56}, {k.dur, 52}}}, t, 0.12)
	end
end

-- S07 · A07 · "FORBIDDEN TECHNIQUE… HUNDRED-TON GRIP!" wind-up -------------------------------------------
sh.S07 = function(k)
	setup(); clearTitle()
	local hv = D.cast("Havoc")
	local pos = Q(4.3, IN, -9.3)
	local a, e, f, l = aura(hv, C(255, 30, 30), 40)
	local cracks = {}
	for i = 1, 9 do
		local ang = i / 9 * math.pi * 2
		cracks[i] = D.prop("Crack", V3(0.12, 0.05, 0), CFrame.new(pos + V3(0, 0.03, 0)) * CFrame.Angles(0, ang, 0), C(25, 20, 20))
	end
	D.dust(pos + V3(0, 0.5, 0), V3(6, 1, 6), C(200, 190, 180), 30)
	return function(t)
		local g = D.smooth(D.seg(t, 0, 1.6))
		e.Rate = 40 + 260 * g; f.Rate = 20 + 160 * g; l.Brightness = 2 + 4 * g + 2 * math.abs(sin(t * 20))
		for i, c in ipairs(cracks) do
			local L = 4.5 * D.out(D.seg(t, 0.4 + i * 0.05, 1.2 + i * 0.05))
			c.Size = V3(0.12 + 0.05 * (i % 3), 0.05, L)
			c.CFrame = CFrame.new(pos + V3(0, 0.03, 0)) * CFrame.Angles(0, i / 9 * math.pi * 2, 0) * CFrame.new(0, 0, -L / 2)
		end
		local shake = 2 * sin(t * 47) * g
		D.put(hv, pos + V3(0, 0.15 * g * math.abs(sin(t * 30)), 0), -90,
			{rl = {-10, 25, 25}, ll = {-10, 25, 25}, ra = {55 + 25 * g + shake, 45 - 30 * g, 120 - 40 * g}, la = {55 + 25 * g - shake, 45 - 30 * g, 120 - 40 * g},
			 lean = 15 - 20 * g, head = {0, -18 * g, shake}, cape = 40 + 45 * g + 15 * sin(t * 17), capeSide = 12 * sin(t * 11)})
		D.face(hv, "yell")
		lights(true, g > 0.3)
		D.shake = math.max(D.shake, 0.35 + 0.6 * g)
		local ang = rad(76 + 48 * D.ease(D.seg(t, 0, k.dur)))
		local r = 9.2 - 1.2 * g
		D.camPath({p = {{0, pos + V3(math.sin(ang) * r, 2.6, -math.cos(ang) * r)}, {k.dur, pos + V3(math.sin(ang) * r, 2.6, -math.cos(ang) * r)}},
			l = {{0, pos + V3(0, 3.2, 0)}, {k.dur, pos + V3(0, 3.2, 0)}}, f = {{0, 72 - 14 * g}, {k.dur, 72 - 14 * g}}, r = {{0, 14 * sin(t * 2)}, {k.dur, 14 * sin(t * 2)}}}, t, 0.3)
		D.cc.TintColor = C(255, 200 - 50 * g, 200 - 50 * g)
	end
end

-- S08 · A08 · payoff: trembling fingers creep onto ONE dollar (flat, quiet) ------------------------------------
sh.S08 = function(k)
	setup("closed"); clearTitle()
	local hv = D.cast("Havoc")
	return function(t)
		local reach = D.smooth(D.seg(t, 0, k.dur))
		local tr = 3 * sin(t * 45)
		D.put(hv, Q(3.9, IN, -11.0), 0, {ra = {40 + 22 * reach + tr, 3, 10}, la = {20, 10, 30}, lean = 10 + 8 * reach, head = {0, 22, 0}, cape = 6})
		D.face(hv, "strain")
		D.camSet(Q(3.2, 4.5, -16.2), Q(3.9, 4.1, -12.4), 50)
	end
end

-- S09 · cashier: blank stare, long slurp (flat medium) -----------------------------------------------------------
sh.S09 = function(k)
	setup("closed"); clearTitle()
	local sip
	return function(t)
		local ca = cashierIdle(t, t > 0.3)
		sip = sip or can(ca); sip()
		D.camSet(Q(6.3, 5.3, -11.6), Q(6.5, 5.6, -17.2), 34)
	end
end

-- S10 · A08 end · triumph: the dollar held high, god light ------------------------------------------------------
sh.S10 = function(k)
	setup("closed"); clearTitle()
	local hv = D.cast("Havoc")
	local bill = D.prop("Bill", V3(0.6, 0.04, 1.2), CFrame.new(), C(120, 175, 110))
	local beam = D.prop("GodRay", V3(3, 14, 3), CFrame.new(Q(4, 9, -9.5)), C(255, 250, 220), Enum.Material.Neon)
	beam.Transparency = 0.93
	local l = D.light(beam, C(255, 245, 210), 14, 1.6)
	return function(t)
		local up = D.out(D.seg(t, 0, 0.45))
		D.put(hv, Q(4, IN, -9.5), 160, {ra = {90 + 85 * up, 10, 0}, la = {30, 20, 40}, lean = -10 * up, head = {0, -25 * up, 0}, cape = 25 + 10 * sin(t * 5)})
		D.face(hv, "proud")
		attach(bill, hv, "R", CFrame.new(0, -0.5, 0) * CFrame.Angles(0, 0, rad(90)))
		D.camPath({p = {{0, Q(5.2, 1.6, -5.4)}, {k.dur, Q(5.0, 1.4, -5.0)}}, l = {{0, Q(4, 6, -9.5)}, {k.dur, Q(4, 7.2, -9.5)}}, f = {{0, 50}, {k.dur, 46}}}, t, 0.1)
	end
end

-- S11 · A10 · CRACK: snaps to 90°, frozen (same angle, hold) -------------------------------------------------------
sh.S11 = function(k)
	setup("closed"); clearTitle()
	local hv = D.cast("Havoc")
	local bill = D.prop("Bill", V3(0.6, 0.04, 1.2), CFrame.new(), C(120, 175, 110))
	local hit = false
	return function(t)
		local b = D.out(D.seg(t, 0.45, 0.6))
		if t > 0.45 and not hit then hit = true; D.shake = 0.7 end
		D.put(hv, Q(4, IN, -9.5), 160, {ra = {175 - 120 * b, 10, 0}, la = {30 - 20 * b, 20, 40}, lean = -10 + 88 * b, head = {0, -25 + 10 * b, 0}, cape = 25 - 30 * b})
		D.face(hv, b > 0.5 and "pain" or "proud")
		attach(bill, hv, "R", CFrame.new(0, -0.5, 0) * CFrame.Angles(0, 0, rad(90)))
		D.camSet(Q(5.1, 1.5, -5.2), Q(4, 4.5, -9.5), 52)
	end
end

-- S12 · A11 · "Mwa-ha-ha… ow." bent-over shuffle to the exit ----------------------------------------------------------
sh.S12 = function(k)
	setup(); clearTitle()
	local hv = D.cast("Havoc")
	local bill = D.prop("Bill", V3(0.6, 0.04, 1.2), CFrame.new(), C(120, 175, 110))
	local a, b = Q(5, IN, -8), Q(3, IN, -2.5)
	return function(t)
		local u = D.seg(t, 0, k.dur)
		local pos = a:Lerp(b, u)
		local pose = D.walk(t * 9, 0.35, {lean = 62, ra = {-10, 5, 20}, la = {-10, 5, 20}, head = {0, -45, 0}, cape = -25})
		D.put(hv, pos, 160 + 30 * u, pose)
		D.face(hv, t < 1.9 and "laugh" or "pain")
		attach(bill, hv, "R", CFrame.new(0, -0.5, 0))
		D.camPath({p = {{0, Q(9.0, 4.4, 1.2)}, {k.dur, Q(8.6, 4.3, 1.6)}}, l = {{0, Q(4.8, 4.0, -7.2)}, {k.dur, Q(3.3, 4.0, -3.2)}}, f = {{0, 50}, {k.dur, 50}}}, t, 0.1)
	end
end

-- S13 · A12 · the automatic doors slide open, lightning on a sunny day ---------------------------------------------------
sh.S13 = function(k)
	setup(); clearTitle()
	local ve = D.cast("Velocity")
	local flash = D.prop("Flash", V3(1, 60, 80), CFrame.new(Q(-40, 20, 0)), C(255, 255, 255), Enum.Material.Neon)
	flash.Transparency = 1
	return function(t)
		doors(D.smooth(D.seg(t, 0.2, 1.1)))
		local f = (t > 0.9 and t < 1.0) or (t > 1.15 and t < 1.25)
		flash.Transparency = f and 0 or 1
		D.cc.Brightness = f and 0.25 or 0.02
		D.put(ve, Q(-2.8, OUT, -2), -90, {ra = HERO.ra, la = HERO.la, head = {0, -10, 0}, cape = wind(ve, 1, t), rl = HERO.rl, ll = HERO.ll})
		D.face(ve, "hero")
		D.camPath({p = {{0, Q(11, 4.6, -1)}, {k.dur, Q(9.5, 4.4, -1.2)}}, l = {{0, Q(-1, 4.8, -1.6)}, {k.dur, Q(-1, 4.8, -1.8)}}, f = {{0, 50}, {k.dur, 46}}}, t, 0.1)
	end
end

-- S14 · A13 · hero silhouette in the doorway, cape blowing indoors, sparkle, VELOCITY title -----------------------------------
sh.S14 = function(k)
	setup(); clearTitle()
	doors(1)
	local ve = D.cast("Velocity")
	local sp = D.anchorAt(Q(-1.6, 5.2, -2), V3(2, 4, 2))
	D.emitter(sp, {Texture = D.TEX.spark, Color = D.CS(C(255, 255, 200)), LightEmission = 1, Size = D.NS({D.NSK(0, 0.6), D.NSK(0.5, 1.1), D.NSK(1, 0)}),
		Lifetime = NumberRange.new(0.4, 0.8), Rate = 35, Speed = NumberRange.new(0.5, 1.5), SpreadAngle = Vector2.new(180, 180)})
	D.light(sp, C(255, 240, 180), 14, 2.5)
	return function(t)
		doors(1)
		D.put(ve, Q(-1.6, OUT, -2), -90, {ra = HERO.ra, la = HERO.la, head = {4 * sin(t * 2), -14, 0}, lean = -8, cape = 50 + 25 * sin(t * 11), capeSide = 10 * sin(t * 7), rl = HERO.rl, ll = HERO.ll})
		D.face(ve, "hero")
		D.camPath({p = {{0, Q(6, 2.2, -2.6)}, {k.dur, Q(3.2, 2.6, -2.2)}}, l = {{0, Q(-1.6, 5, -2)}, {k.dur, Q(-1.6, 5.3, -2)}}, f = {{0, 48}, {k.dur, 40}}, r = {{0, -8}, {k.dur, -4}}}, t, 0.12, D.smooth)
		title("VELOCITY", C(255, 225, 30), t, 1.0, C(20, 60, 180))
	end
end

-- S14b · Havoc's horrified face, 3 crash zooms ---------------------------------------------------------------------------
sh.S14b = function(k)
	setup(); clearTitle(); doors(1)
	local hv = D.cast("Havoc")
	local pos = Q(6.5, IN, -3)
	return function(t)
		D.put(hv, pos, 90, {lean = 25, ra = {-10, 5, 20}, la = {60, 10, 120}, head = {0, 25, 0}, cape = -15})
		D.face(hv, "shock")
		local st = t < 0.35 and 1 or t < 0.7 and 2 or 3
		if st ~= (hv:GetAttribute("_st2") or 0) then hv:SetAttribute("_st2", st); D.shake = 0.8 end
		local head = hv.Head.Position
		local d = ({5.5, 3.9, 2.9})[st]
		D.camSet(head + V3(-d, 0.1, 0.15), head, ({45, 30, 20})[st], ({0, 6, -8})[st])
		D.shake = D.shake * 0.8
	end
end

-- S15 · A14 · "HYPER… SONIC… DASH!" wind-up: sprinter crouch, speed lines, shake ------------------------------------------
sh.S15 = function(k)
	setup(); clearTitle(); doors(1)
	local ve = D.cast("Velocity")
	local pos = Q(-0.6, OUT, -2)
	local a, e, f, l = aura(ve, C(60, 160, 255), 80)
	local lines = {}
	for i = 1, 14 do lines[i] = D.prop("Speed", V3(5, 0.08, 0.08), CFrame.new(), C(200, 235, 255), Enum.Material.Neon) end
	return function(t)
		local g = D.smooth(D.seg(t, 0, 1.0))
		e.Rate = 80 + 250 * g; l.Brightness = 2 + 4 * g
		for i, ln in ipairs(lines) do
			local ph = (t * 3 + i * 0.37) % 1
			local yy, zz = 1 + (i * 1.7) % 6, -5.5 + (i * 2.3) % 7
			ln.CFrame = CFrame.new(pos + V3(14 - 20 * ph, yy, zz))
			ln.Transparency = 1 - g * 0.8
		end
		D.put(ve, pos + V3(0, -0.6 * g, 0), -90, {lean = 10 + 40 * g, rl = {-25 * g, 50 * g, 0}, ll = {70 * g, 95 * g, 0}, ra = {-40 * g, 10, 30}, la = {70 * g, 5, 60 * g},
			head = {0, -35 * g, 0}, cape = 40 + 30 * g + 15 * sin(t * 15)})
		D.face(ve, "yell")
		D.shake = math.max(D.shake, 0.5 * g)
		D.camPath({p = {{0, pos + V3(6, 0.8, 3.5)}, {k.dur, pos + V3(4, 0.6, 2.2)}}, l = {{0, pos + V3(0, 2.6, 0)}, {k.dur, pos + V3(0, 2.4, 0)}}, f = {{0, 60}, {k.dur, 34}}, r = {{0, 18}, {k.dur, -10}}}, t, 0.2, D.ease)
	end
end

-- S16 · A15 · payoff: ONE foot lifts in super slow motion; a shopper strolls past (flat, locked) ----------------------------
local CROUCH = {lean = 50, rl = {-25, 50, 0}, ra = {-40, 10, 30}, la = {70, 5, 60}, head = {0, -35, 0}, cape = 10}
local function velStep(ve, u)   -- u: 0..1 of a tiny step
	local p = table.clone(CROUCH)
	p.ll = {70 - 20 * u, 95 - 40 * u, 0}
	D.put(ve, Q(-0.6, OUT, -2) + V3(0, -0.6 + 0.12 * u, 0), -90, p)
end
sh.S16 = function(k)
	setup(); clearTitle(); doors(1)
	local ve, s1 = D.cast("Velocity"), D.cast("Shopper1")
	return function(t)
		velStep(ve, 0.25 * D.seg(t, 0, k.dur))
		D.face(ve, "strain")
		local u = D.seg(t, 0.2, k.dur)
		local a, b = Q(-6, OUT, 2.2), Q(9, IN, 4.2)
		local pos = a:Lerp(b, u)
		local pose = D.walk(t * 7, 1, {})
		D.put(s1, pos + V3(0, (pos.X > O.X and IN or 0), 0), -90 + 8, pose)
		D.face(s1, "neutral")
		D.camSet(Q(5.5, 5, -10.5), Q(0.5, 3.2, 0), 50)
	end
end

-- S17 · macro: the foot hovering over the tiles ---------------------------------------------------------------------------
sh.S17 = function(k)
	setup(); clearTitle(); doors(1)
	local ve = D.cast("Velocity")
	return function(t)
		velStep(ve, 0.25 + 0.03 * D.seg(t, 0, k.dur))
		D.face(ve, "strain")
		D.camPath({p = {{0, Q(2.6, 0.9, -3.6)}, {k.dur, Q(2.4, 0.9, -3.4)}}, l = {{0, Q(-0.2, 1.1, -1.5)}, {k.dur, Q(-0.2, 1.1, -1.5)}}, f = {{0, 34}, {k.dur, 32}}}, t, 0.05)
	end
end

-- S18 · A17 "Havoc is trapped." · cowering against the shelf, Dutch angle --------------------------------------------------
sh.S18 = function(k)
	setup(); clearTitle(); doors(1)
	local hv = D.cast("Havoc")
	return function(t)
		D.put(hv, Q(10.6 + 0.3 * D.out(D.seg(t, 0, 0.4)), IN, -2.6), 90, D.idle(t * 3, 4, {lean = 30, ra = {-10, 5, 20}, la = {100, 10, 120}, head = {0, 15, 0}, cape = -20}))
		D.face(hv, "fear")
		D.camPath({p = {{0, Q(5.5, 5.5, -5.5)}, {k.dur, Q(6.4, 5.3, -5)}}, l = {{0, Q(10.6, 4.3, -2.6)}, {k.dur, Q(10.6, 4.3, -2.6)}}, f = {{0, 40}, {k.dur, 34}}, r = {{0, 14}, {k.dur, 16}}}, t, 0.25)
	end
end

-- S19 · "Unless he just…" · slow pull-back to a wide that reveals the huge gap beside Velocity -------------------------------
local function wideState(t, look)
	local hv, ve = D.cast("Havoc"), D.cast("Velocity")
	velStep(ve, 0.3)
	D.face(ve, "strain")
	D.put(hv, Q(10.9, IN, -2.6), 90, D.idle(t, 4, {lean = 30, ra = {-10, 5, 20}, la = {100, 10, 120}, head = {look or 0, 15, 0}, cape = -20}))
	D.face(hv, look and look ~= 0 and "nervous" or "fear")
end
sh.S19 = function(k)
	setup(); clearTitle(); doors(1)
	return function(t)
		wideState(t, 0)
		D.camPath({p = {{0, Q(8.5, 5, -4)}, {k.dur, Q(20, 9.5, -12)}}, l = {{0, Q(10.5, 4.3, -2.6)}, {k.dur, Q(3, 3, 0.5)}}, f = {{0, 34}, {k.dur, 50}}}, t, 0.08, D.smooth)
	end
end

-- S20 · "…walks around him." · hold the wide; Havoc glances at the gap -----------------------------------------------------
sh.S20 = function(k)
	setup(); clearTitle(); doors(1)
	return function(t)
		local look = 35 * D.smooth(D.seg(t, 0.2, 0.7)) - 35 * D.smooth(D.seg(t, 1.0, 1.3)) + 35 * D.smooth(D.seg(t, 1.4, 1.6))
		wideState(t, look)
		D.camSet(Q(20, 9.5, -12), Q(3, 3, 0.5), 50)
	end
end

-- S21 · A19 · freeze frame, sepia, TO BE CONTINUED → ------------------------------------------------------------------
sh.S21 = function(k)
	setup(); clearTitle(); doors(1)
	local ve, s1 = D.cast("Velocity"), D.cast("Shopper1")
	return function(t)
		velStep(ve, 0.25)
		D.face(ve, "strain")
		D.put(s1, Q(-1.2, OUT, 2.3), -82, (D.walk(1.3, 1, {})))
		D.cc.Saturation = -0.9; D.cc.TintColor = C(255, 225, 170); D.cc.Contrast = 0.15
		D.camSet(Q(5.5, 5, -10.5), Q(0.5, 3.2, 0), 50)
		local g = title("TO BE CONTINUED  →", C(255, 245, 220), t, 0.15, C(60, 40, 20))
		g.Font = Enum.Font.Garamond
	end
end
end
