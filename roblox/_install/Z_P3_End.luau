-- install Z_P3_End -> ReplicatedStorage.Shots  (run with execute_luau, datamodel Edit)
local rs = game:GetService('ReplicatedStorage')
local f = rs:FindFirstChild('Shots') or Instance.new('Folder'); f.Name = 'Shots'; f.Parent = rs
local par = f
local m = par:FindFirstChild('Z_P3_End') or Instance.new('ModuleScript')
m.Name = 'Z_P3_End'
m.Source = [==[-- The Seventh Room · Part 3 "The Seventh Room" — shot module (loads after ShotsA/B/C + Z_P2_Guest)
-- Shot ids start with T. Black room = room 7, clock at (176, *, -1510.95). Gate at D.G (outside = +z). Street window at (6, 8, -14).
return function(D)
local sh, C, rx = D.shots, D.C, D.rx
local V = Vector3.new
local rad, sin, cos, abs, max, min, exp = math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.exp
local F = D.F

local function yawTo(a, b) local d = b - a; return math.deg(math.atan2(-d.X, -d.Z)) end
local function fwd(yaw) return V(-sin(rad(yaw)), 0, -cos(rad(yaw))) end
local function right(yaw) return V(cos(rad(yaw)), 0, -sin(rad(yaw))) end

-- ===================== cast helpers =====================
local FIG_BASE = {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -6, 0}}
local MASKN = {MaskBlood = true, EyeGlint = true, Tear = true}
local function isMask(p) return p:FindFirstAncestor("CorpseMask") ~= nil or MASKN[p.Name] == true end
local function fig()
	local f = D.cast("Figure"); D.scale(f, 1.4)
	local hd = f:FindFirstChild("Head")
	if hd then
		hd.Transparency = 0
		for _, d in ipairs(hd:GetChildren()) do if d:IsA("Decal") then d.Transparency = 0 end end
	end
	return f
end
local function maskList(f)
	local l = {}
	for _, d in ipairs(f:GetDescendants()) do if d:IsA("BasePart") and isMask(d) then table.insert(l, d) end end
	return l
end
local function hideHead(f)
	local hd = f.Head
	hd.Transparency = 1
	for _, d in ipairs(hd:GetChildren()) do if d:IsA("Decal") then d.Transparency = 1 end end
end
-- move the mask so the head frame is at H (call right after D.put)
local function placeMask(f, list, H)
	local hcf = f.Head.CFrame
	for _, p in ipairs(list) do p.CFrame = H * hcf:ToObjectSpace(p.CFrame) end
end

-- people falling (from the Part 1 collapse): u1 knees buckle, u2 topple forward
local function fallPose(m, foot, yaw, u1, u2, arms)
	local c = D.info(m)
	local root = CFrame.new(foot + V(0, 0.45 * u2, 0)) * CFrame.Angles(0, rad(yaw), 0) * CFrame.new(0, 0, -0.6 * u1) * CFrame.Angles(rad(-88 * u2), 0, 0)
		* CFrame.new(0, c.footY * c.s - 1.0 * u1 * (1 - u2), 0) * CFrame.new(0, 0, 0.45 * u2)
	local k = 60 * u1 * (1 - u2)
	D.pose(m, root, {rl = {k, 1.5 * k, 0}, ll = {k, 1.5 * k, 0}, ra = arms and arms[1] or {30 + 120 * u2, 20, 20}, la = arms and arms[2] or {20 + 60 * u2, 35, 10}, head = {25 * u2, -20 * u2, 0}, lean = 20 * u1})
end
local function fallT(t, t0) return D.inn(D.seg(t, t0, t0 + 0.32)), D.inn(D.seg(t, t0 + 0.22, t0 + 0.6)) end

-- ===================== props =====================
local function dagger()
	local blade = D.prop("Blade", V(0.08, 0.16, 1.3), CFrame.new(), C(205, 210, 220), Enum.Material.Metal)
	blade.Reflectance = 0.35
	local guard = D.prop("Guard", V(0.5, 0.1, 0.1), CFrame.new(), C(200, 160, 60), Enum.Material.Metal)
	local grip = D.prop("Grip", V(0.14, 0.14, 0.45), CFrame.new(), C(60, 30, 20), Enum.Material.Wood)
	local d = {blade = blade}
	function d.at(h) grip.CFrame = h; guard.CFrame = h * CFrame.new(0, 0, -0.27); blade.CFrame = h * CFrame.new(0, 0, -0.95) end
	function d.hand(hand, ang) d.at(hand.CFrame * CFrame.new(0, -0.25, 0) * CFrame.Angles(rad(ang or -90), 0, 0)) end
	return d
end
local function lyingDagger(pos, yaw)
	local d = dagger()
	d.at(CFrame.new(pos + V(0, 0.09, 0)) * CFrame.Angles(0, rad(yaw or 30), 0) * CFrame.Angles(0, 0, rad(90)))
	return d
end

-- ===================== the black room =====================
local ARCHX = rx(7) - 13.5
local FIGC = V(172.4, F, -1508.8)
local PRP = FIGC + (V(171.2, F, -1504.6) - FIGC).Unit * 6.8              -- the prince stops here, behind the stranger
local PYAW = yawTo(PRP, FIGC)                 -- prince faces him
local F0 = PYAW                               -- stranger faces the clock wall (back to the prince)
local F1 = yawTo(FIGC, PRP)                   -- after he turns around
local SVP = V(179.4, F - 1.05, -1509.6)
local KNEEL = {rl = {85, 85, 0}, ll = {-5, 95, 0}}
local ML = FIGC + V(2.4, 0, 2.2)              -- where the ripped mask lands
local MASK_FLOOR = CFrame.new(ML + V(0, -0.78, 0)) * CFrame.Angles(0, rad(-35), 0) * CFrame.Angles(rad(90), 0, 0)
local BODY = PRP + fwd(PYAW) * 3.0
local DAGP = PRP + fwd(PYAW) * 0.5 + right(PYAW) * 1.5           -- centre of the prince's body on the floor

local function blackScene()
	D.blackSetup()
	D.lightFlames(workspace.RoomSet.Rooms["6_Violet"], C(255, 185, 120), 14, 1.2)
end
local function servantPose(s, t, o)
	o = o or {}
	D.put(s, SVP, 135, D.idle(t * 0.6, 7, {rl = KNEEL.rl, ll = KNEEL.ll, lean = 10, head = {o.hy or 35, o.hp or 0, 0}, ra = o.ra or {40, 20, 90}, la = o.la or {60, 10, 80}}))
end
local function deadPrince(p) fallPose(p, PRP, PYAW, 1, 1); D.face(p, "dead") end
-- ring of guests that grab him (positions around FIGC, relative to his final facing)
local RING = {-120, -75, -40, 45, 80, 125, 180}
local function ringPos(q, r) local a = F1 + RING[q]; return FIGC + fwd(a) * (r or 2.3) end
local function guests(base, n)
	local g = {}
	for q = 1, n or #RING do g[q] = D.getExtra(base + q) end
	return g
end

-- T01: over the servant's shoulder: the prince walks in with the dagger
sh.T01 = function(k)
	blackScene()
	local s = D.cast("Servant")
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	local a = V(ARCHX + 2, F, -1501)
	local d = k.dur or 2.6
	return function(t)
		D.clock(0, 318, D.pend(t))
		servantPose(s, t, {hy = 40})
		D.face(s, "fear")
		D.put(f, FIGC, F0, FIG_BASE)
		local spd = (PRP - a).Magnitude / (d + 0.6)
		local pos = D.walker(p, a, PRP, t + 0.4, spd, 1.15, {ra = {30, 10, 30}})
		D.face(p, "angry")
		dg.hand(p.RightHand, -40)
		local hp = s.Head.Position
		local look = pos + V(0, 4.8, 0)
		local dir = (look - hp).Unit
		local cp = hp + V(-0.9, 0.5, 1.4)
		D.camPath({p = {{0, cp}, {d, cp + dir * 0.5}}, l = {{0, look}, {d, look}}, f = {{0, 46}, {d, 42}}}, t, 0.12, D.smooth)
	end
end
-- T02: ECU — the servant's eye at the edge of the clock
sh.T02 = function(k)
	blackScene()
	local s = D.cast("Servant")
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation + 0.3
	return function(t)
		D.clock(0, 318, D.pend(t))
		servantPose(s, t, {hy = 32, hp = -3})
		D.face(s, "fear")
		local hd = s.Head
		local eye = hd.Position + hd.CFrame.LookVector * 0.55 + hd.CFrame.RightVector * 0.18 + V(0, 0.12, 0)
		local cp = hd.Position + hd.CFrame.LookVector * 3.2 + hd.CFrame.RightVector * 0.4 + V(0, 0.1, 0)
		D.camPath({p = {{0, cp}, {2.2, cp + (eye - cp) * 0.2}}, l = {{0, eye}, {2.2, eye}}, f = {{0, 34}, {2.2, 30}}}, t, 0.15)
	end
end
-- T03: low angle — the prince raises the dagger behind the stranger's back
sh.T03 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	local sp = D.sparks(D.anchorAt(PRP + V(0, 7, 0)), C(255, 255, 255))
	local glint = false
	return function(t)
		D.clock(0, 318, D.pend(t))
		D.put(f, FIGC, F0, FIG_BASE)
		local u = D.ease(D.seg(t, 0.1, 0.8))
		D.put(p, PRP, PYAW, {ra = {30 + 145 * u, 10, 30 - 20 * u}, la = {15, 15, 25}, head = {0, -12 * u, 0}, lean = -6 * u})
		D.face(p, "angry")
		dg.hand(p.RightHand, -40 - 50 * u)
		if u > 0.97 and not glint then glint = true; sp.Parent.CFrame = dg.blade.CFrame * CFrame.new(0, 0, -0.4); sp:Emit(8) end
		local side = right(PYAW)
		local cp = PRP + side * 3.2 - fwd(PYAW) * 2.4 + V(0, 1.0, 0)
		D.camPath({p = {{0, cp}, {1.6, cp + V(0, 0.2, 0)}}, l = {{0, PRP + fwd(PYAW) * 1.6 + V(0, 6.2, 0)}, {1.6, PRP + fwd(PYAW) * 1.4 + V(0, 6.8, 0)}}, f = {{0, 44}, {1.6, 42}}}, t, 0.1)
	end
end
-- T04: behind the stranger's head as he slowly turns around (we never see the mask)
sh.T04 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	local d = k.dur or 2.2
	return function(t)
		local u = D.ease(D.seg(t, 0.25, d - 0.3))
		D.clock(0, 318, D.pend(t))
		local y = F0 + (((F1 - F0 + 540) % 360) - 180) * u
		D.put(f, FIGC, y, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -4, 0}})
		D.put(p, PRP, PYAW, {ra = {175, 10, 10}, la = {15, 15, 25}, head = {0, -12, 0}, lean = -6})
		D.face(p, u > 0.6 and "fear" or "angry")
		dg.hand(p.RightHand, -90)
		local cp = PRP - fwd(PYAW) * 2.6 + right(PYAW) * 1.5 + V(0, 7.4, 0)
		D.camPath({p = {{0, cp}, {d, cp + fwd(PYAW) * 0.5}}, l = {{0, FIGC + V(0, 6.4, 0)}, {d, FIGC + V(0, 7.0, 0)}}, f = {{0, 46}, {d, 40}}}, t, 0.04, D.smooth)
	end
end
-- T05: the prince's face, from the stranger's side: he screams; red light flares
sh.T05 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	local red = D.light(D.anchorAt(PRP + fwd(PYAW) * 1.5 + V(0, 6, 0)), C(255, 20, 10), 14, 0)
	local exp0 = game.Lighting.ExposureCompensation
	return function(t)
		D.clock(0, 318, 0)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -4, 0}})
		local u = D.out(D.seg(t, 0.05, 0.4))
		D.put(p, PRP, PYAW, {ra = {175 - 30 * u, 10, 10 + 30 * u}, la = {15 + 70 * u, 25, 60 * u}, head = {0, -12 - 10 * u, sin(t * 40) * 2 * u}, lean = -6 - 12 * u})
		D.face(p, u > 0.2 and "shock" or "fear")
		dg.hand(p.RightHand, -90)
		local fl = t > 0.15 and exp(-(t - 0.15) * 2.5) or 0
		red.Brightness = 6 * fl
		game.Lighting.ExposureCompensation = exp0 + 0.5 * fl
		local hp = p.Head.Position
		local toF = (FIGC - PRP).Unit
		local cp = hp + toF * 3.0 + right(PYAW) * 0.9 + V(0, 0.3, 0)
		D.camPath({p = {{0, cp}, {1.4, cp - toF * 0.8}}, l = {{0, hp}, {1.4, hp}}, f = {{0, 36}, {1.4, 32}}}, t, 0.3)
	end
end
-- T06: the dagger falls to the black floor
sh.T06 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local dg = dagger()
	local hit = DAGP
	local sp = D.sparks(D.anchorAt(hit + V(0, 0.15, 0)), C(255, 240, 220))
	local done = false
	local T0, Y0 = 0.05, 4.6
	return function(t)
		D.clock(0, 318, 0)
		D.put(p, PRP, PYAW, {ra = {120, 10, 40}, la = {80, 25, 60}, head = {0, -22, 0}, lean = -16})
		D.face(p, "shock")
		local tt = max(0, t - T0)
		local y = Y0 - 0.5 * 36 * tt * tt
		local cf
		if y > 0.09 then
			cf = CFrame.new(hit + V(0, y, 0)) * CFrame.Angles(rad(-90 + tt * 520), rad(20), 0)
		else
			if not done then done = true; sp:Emit(14); D.shake = 0.25 end
			local b = t - (T0 + math.sqrt(2 * Y0 / 36))
			cf = CFrame.new(hit + V(0.25 * D.out(b * 3), 0.09 + 0.25 * exp(-b * 8) * abs(sin(b * 22)), 0)) * CFrame.Angles(0, rad(20 + 30 * D.out(b * 3)), rad(90))
		end
		D.shake = D.shake * 0.9
		dg.at(cf)
		local cp = hit + V(1.7, 0.6, 1.1)
		D.camPath({p = {{0, cp}, {1.2, cp}}, l = {{0, hit + V(0, 0.9, 0)}, {1.2, hit + V(0, 0.2, 0)}}, f = {{0, 46}, {1.2, 42}}}, t, 0.05)
	end
end
-- T06b: the prince collapses at the stranger's feet
sh.T06b = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	lyingDagger(DAGP, 40)
	local dust = D.anchorAt(BODY + V(0, 0.4, 0), V(3, 0.3, 3))
	local de = D.emitter(dust, {Texture = D.TEX.smoke, Color = D.CS(C(90, 40, 40)), Size = D.NS({D.NSK(0, 0.8), D.NSK(1, 3)}), Transparency = D.NS({D.NSK(0, 0.5), D.NSK(1, 1)}),
		Lifetime = NumberRange.new(0.8, 1.4), Rate = 0, Speed = NumberRange.new(1, 3), SpreadAngle = Vector2.new(80, 20), Shape = Enum.ParticleEmitterShape.Box})
	local fell = false
	return function(t)
		D.clock(0, 318, 0)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 14, 0}})
		local u1, u2 = fallT(t, 0.1)
		fallPose(p, PRP, PYAW, u1, u2)
		D.face(p, u2 > 0.3 and "dead" or "shock")
		if u2 >= 1 and not fell then fell = true; D.shake = 0.7; de:Emit(25) end
		D.shake = D.shake * 0.9
		local side = right(PYAW)
		local cp = BODY - side * 7.0 + V(0, 3.2, 0)
		D.camPath({p = {{0, cp}, {1.4, cp}}, l = {{0, BODY + fwd(PYAW) * 0.8 + V(0, 2.8, 0)}, {1.4, BODY + fwd(PYAW) * 0.6 + V(0, 1.4, 0)}}, f = {{0, 50}, {1.4, 50}}}, t, 0.06)
	end
end
-- T07: overhead on the prince on the black floor, slow rotate
sh.T07 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	lyingDagger(DAGP, 40)
	D.pool(BODY + fwd(PYAW) * 1.0 + V(0, 0.03, 0), 0.01, 0, 0)
	return function(t)
		D.clock(0, 318, 0)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 14, 0}})
		deadPrince(p)
		D.pool(BODY + fwd(PYAW) * 1.0 + V(0, 0.03, 0), 1.6, t + 0.5, 1.2)
		local c = BODY - fwd(PYAW) * 0.2 + V(0, 0.5, 0)
		local side = right(PYAW)
		D.camPath({p = {{0, c - side * 3.2 - fwd(PYAW) * 2.0 + V(0, 6.5, 0)}, {2.4, c - side * 2.6 - fwd(PYAW) * 1.6 + V(0, 5.6, 0)}}, l = {{0, c}, {2.4, c}}, f = {{0, 50}, {2.4, 46}}}, t, 0.04, D.smooth)
	end
end
-- T08: the guests rush in from the violet room
sh.T08 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local gs = guests(200, 9)
	local runs = {}
	for q, m in ipairs(gs) do
		local tgt = q <= #RING and ringPos(q, 3.4) or (FIGC + V(-4 + q, 0, 6))
		runs[q] = {m = m, a = V(ARCHX - 3 - (q % 3) * 2.2, F, -1500.5 + ((q % 3) - 1) * 1.6), b = tgt, dl = q * 0.13}
	end
	return function(t)
		D.clock(0, 318, 0)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 14, 0}})
		deadPrince(p)
		for q, r in ipairs(runs) do
			D.walker(r.m, r.a, r.b, max(0, t - r.dl), 7.5, 1.7, {ra = {35, 10, 70}, la = {35, 10, 70}, lean = 10}, 1.3)
			if not r.f then D.face(r.m, "angry"); r.f = true end
		end
		D.camPath({p = {{0, V(173.5, 6.2, -1497.5)}, {2.6, V(173, 6.0, -1498.5)}}, l = {{0, V(ARCHX + 2, 4.8, -1500.5)}, {2.6, V(ARCHX + 8, 4.4, -1502)}}, f = {{0, 56}, {2.6, 54}}}, t, 0.2)
	end
end
local function grabRing(gs, t, reach, skip)
	for q, m in ipairs(gs) do
		if q ~= skip then
			local pos = ringPos(q)
			local w = sin(t * 9 + q) * 6 * reach
			D.put(m, pos, yawTo(pos, FIGC), {ra = {90 * reach + w, 12, 20}, la = {85 * reach - w, 12, 20}, lean = 12 * reach, head = {0, -8, 0}})
			D.face(m, "angry")
		end
	end
end
-- T09: hands grab his robe from every side
sh.T09 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local gs = guests(200, #RING)
	return function(t)
		D.clock(0, 318, 0)
		local reach = D.out(D.seg(t, 0.0, 0.45))
		local jig = CFrame.new(sin(t * 23) * 0.05 * reach, 0, cos(t * 19) * 0.05 * reach)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 10, 0}}, jig)
		deadPrince(p)
		grabRing(gs, t, reach)
		local c = FIGC + V(0, 4.4, 0)
		local cp = c + fwd(F1 + 4) * 5.4 + V(0, 0.8, 0)
		D.camPath({p = {{0, cp}, {k.dur or 1.6, cp - fwd(F1 + 4) * 0.8}}, l = {{0, c}, {k.dur or 1.6, c}}, f = {{0, 50}, {k.dur or 1.6, 46}}}, t, 0.35)
	end
end
-- T09b: one guest rips the mask off; it flies to the floor
sh.T09b = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local gs = guests(200, #RING)
	local ml = maskList(f)
	local RIP, TL = 0.55, 0.6
	local H0
	local landed = false
	return function(t)
		D.clock(0, 318, 0)
		D.put(f, FIGC, F1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 10, 0}}, CFrame.new(sin(t * 23) * 0.05, 0, 0))
		deadPrince(p)
		grabRing(gs, t + 2, 1, 4)
		local g = gs[4]
		local gp = ringPos(4)
		local u = D.ease(D.seg(t, 0.0, RIP))
		local yank = D.out(D.seg(t, RIP, RIP + 0.25))
		D.put(g, gp, yawTo(gp, FIGC), {ra = {90 + 80 * u - 40 * yank, 12, 20 - 10 * u}, la = {85, 12, 20}, lean = 12 - 22 * yank, head = {0, -24 * u, 0}})
		D.face(g, "angry")
		if t >= RIP then
			hideHead(f)
			if not H0 then H0 = f.Head.CFrame end
			local v = D.seg(t, RIP, RIP + TL)
			local cf = H0:Lerp(MASK_FLOOR, D.inn(v)) + V(0, 2.2 * sin(math.pi * v), 0)
			if v < 1 then cf = cf * CFrame.Angles(0, 0, rad(300 * v)) end
			if v >= 1 and not landed then landed = true; D.shake = 0.3 end
			placeMask(f, ml, cf)
		end
		D.shake = D.shake * 0.9
		local head = FIGC + V(0, 7.6, 0)
		local wu = D.ease(D.seg(t, 0.0, 0.3))
		local c = (FIGC + V(0, 4.6, 0)):Lerp(head, wu)
		if t > RIP + 0.2 then c = c:Lerp(ML + V(0, 0.4, 0), D.ease(D.seg(t, RIP + 0.2, RIP + TL + 0.1)) * 0.55) end
		local cp = FIGC + fwd(F1 - 8) * 6.5 + V(0, 6.2, 0)
		D.camPath({p = {{0, cp}, {2, cp}}, l = {{0, c}, {2, c}}, f = {{0, 50}, {2, 50}}}, t, 0.25)
	end
end
-- shared state after the rip: head gone, mask on the floor
local function ripped(f, ml, yaw, pose, extra)
	D.put(f, FIGC, yaw or F1, pose or {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, 10, 0}}, extra)
	hideHead(f)
	placeMask(f, ml, MASK_FLOOR)
end
local STARED = {}
local function staring(gs, t)
	for q, m in ipairs(gs) do
		local pos = ringPos(q, 2.9)
		D.put(m, pos, yawTo(pos, FIGC), D.idle(t * 0.3, q, {ra = {35, 15, 40}, la = {30, 15, 40}, lean = -8, head = {0, -22, 0}}))
		if not STARED[m] then STARED[m] = true; D.face(m, "shock") end
	end
end
-- T10: everyone frozen; the camera pushes toward the empty hood
sh.T10 = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local gs = guests(200, #RING)
	local ml = maskList(f)
	local d = k.dur or 1.8
	table.clear(STARED)
	return function(t)
		D.clock(0, 318, 0)
		ripped(f, ml)
		deadPrince(p)
		staring(gs, t)
		local head = FIGC + V(0, 7.6, 0)
		local dir = fwd(F1 + 2)
		D.camPath({p = {{0, head + dir * 7.0 + V(0, 1.6, 0)}, {d, head + dir * 5.0 + V(0, 2.0, 0)}}, l = {{0, head - V(0, 2.2, 0)}, {d, head - V(0, 1.8, 0)}}, f = {{0, 40}, {d, 32}}}, t, 0.06, D.smooth)
	end
end
-- empty-robe collapse: a copy of the robe sinks into a flat heap (the real rig is parked away)
local function makeHeap(f)
	local cl = f:Clone()
	cl.Name = "Heap"; cl.Parent = D.props
	D.pose(f, CFrame.new(2000, -400, 0), {})
	local items = {}
	for _, p in ipairs(cl:GetDescendants()) do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Name ~= "Head" and not isMask(p) then
			local cf, s = p.CFrame, p.Size
			local ups = {abs(cf.RightVector.Y), abs(cf.UpVector.Y), abs(cf.LookVector.Y)}
			local ax = ups[1] > ups[2] and (ups[1] > ups[3] and 1 or 3) or (ups[2] > ups[3] and 2 or 3)
			local h = cf.Position.Y - F
			local off = V(cf.Position.X - FIGC.X, 0, cf.Position.Z - FIGC.Z)
			table.insert(items, {p = p, cf = cf, s = s, ax = ax, h = h, off = off, t0 = (1 - h / 11) * 0.22})
		end
	end
	local heap = {}
	function heap.set(t)
		for _, it in ipairs(items) do
			local u = D.inn(D.seg(t, it.t0, it.t0 + 0.42))
			local k = 1 - 0.82 * u
			local s = it.s
			it.p.Size = V(it.ax == 1 and s.X * k or s.X, it.ax == 2 and s.Y * k or s.Y, it.ax == 3 and s.Z * k or s.Z)
			local y = F + 0.12 + it.h * 0.045
			local pos = it.cf.Position
			local tgt = V(FIGC.X, 0, FIGC.Z) + it.off * 1.45 + V(0, y, 0)
			it.p.CFrame = it.cf.Rotation + pos:Lerp(tgt, u)
		end
	end
	return heap
end
local function heapScene(withGuests)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local ml = maskList(f)
	ripped(f, ml)
	local heap = makeHeap(f)
	return p, heap, withGuests and guests(200, #RING) or nil
end
-- T10b: "nothing." — the robe folds down into an empty heap
sh.T10b = function(k)
	local p, heap, gs = heapScene(true)
	local dust = D.anchorAt(FIGC + V(0, 0.5, 0), V(3, 0.4, 3))
	local de = D.emitter(dust, {Texture = D.TEX.smoke, Color = D.CS(C(120, 90, 80)), Size = D.NS({D.NSK(0, 1), D.NSK(1, 3.5)}), Transparency = D.NS({D.NSK(0, 0.45), D.NSK(1, 1)}),
		Lifetime = NumberRange.new(1, 1.8), Rate = 0, Speed = NumberRange.new(1.5, 3.5), SpreadAngle = Vector2.new(85, 20), Shape = Enum.ParticleEmitterShape.Box})
	local puffed = false
	local T0 = 0.15
	return function(t)
		D.clock(0, 318, 0)
		deadPrince(p)
		for q, m in ipairs(gs) do
			local pos = ringPos(q, 2.9)
			local back = D.out(D.seg(t, T0 + 0.3, T0 + 0.9))
			D.put(m, pos - fwd(yawTo(pos, FIGC)) * 0.6 * back, yawTo(pos, FIGC), {ra = {35 + 40 * back, 15, 60}, la = {30 + 40 * back, 15, 60}, lean = -8 - 10 * back, head = {0, -10 + 30 * D.seg(t, T0, T0 + 0.6), 0}})
			D.face(m, "shock")
		end
		heap.set(max(0, t - T0))
		if t > T0 + 0.35 and not puffed then puffed = true; de:Emit(30); D.shake = 0.35 end
		D.shake = D.shake * 0.9
		local c = FIGC + V(0, 3.2, 0)
		local cp = FIGC + fwd(F1 - 4) * 8.0 + V(0, 8.0, 0)
		D.camPath({p = {{0, cp}, {1.6, cp}}, l = {{0, c + V(0, 1.0, 0)}, {1.6, c - V(0, 2.4, 0)}}, f = {{0, 46}, {1.6, 46}}}, t, 0.05, D.smooth)
	end
end
-- T11: overhead — the empty heap of grave clothes, the mask beside it
sh.T11 = function(k)
	local p, heap = heapScene(false)
	heap.set(5)
	local d = k.dur or 2.6
	return function(t)
		D.clock(0, 318, 0)
		deadPrince(p)
		local c = FIGC:Lerp(ML, 0.4) + V(0, F, 0)
		D.camPath({p = {{0, c + V(0.6, 10.5, 1.0)}, {d, c + V(0.5, 8.5, 0.8)}}, l = {{0, c}, {d, c}}, f = {{0, 48}, {d, 46}}}, t, 0.04, D.smooth)
	end
end
-- T12: ECU of the mask on the floor
sh.T12 = function(k)
	local p, heap = heapScene(false)
	heap.set(5)
	local d = k.dur or 1.8
	return function(t)
		D.clock(0, 318, 0)
		local m = ML + V(0, 0.15, 0)
		D.camPath({p = {{0, m + V(1.8, 3.0, -0.6)}, {d, m + V(1.5, 2.6, -0.5)}}, l = {{0, m}, {d, m}}, f = {{0, 40}, {d, 36}}}, t, 0.05, D.smooth)
	end
end
-- T12b: "He was the Red Death." — crane up from the mask to the clock, red windows flare
sh.T12b = function(k)
	local p, heap = heapScene(false)
	heap.set(5)
	local wins = {}
	for _, l in ipairs(workspace.RoomSet.Rooms["7_Black"]:GetDescendants()) do if l:IsA("PointLight") and l.Name == "DirLight" then table.insert(wins, {l = l, b = l.Brightness}) end end
	local exp0 = game.Lighting.ExposureCompensation
	local d = k.dur or 2.0
	return function(t)
		D.clock(0, 318, 0)
		deadPrince(p)
		local fl = D.seg(t, 0.9, 1.1) * exp(-max(0, t - 1.1) * 1.6)
		for _, w in ipairs(wins) do w.l.Brightness = w.b * (1 + 2.5 * fl) end
		game.Lighting.ExposureCompensation = exp0 + 0.4 * fl
		local m = ML + V(0, 0.2, 0)
		local clk = V(176, 11.5, -1510.6)
		D.camPath({p = {{0, m + V(1.4, 2.6, 1.6)}, {d, V(174.5, 9.5, -1499)}}, l = {{0, m}, {d * 0.7, clk:Lerp(m, 0.3)}, {d, clk}}, f = {{0, 40}, {d, 46}}}, t, 0.05, D.ease)
	end
end
-- T13: a guest looks at his gloved hand: red spreads across it. Others cough behind him.
sh.T13 = function(k)
	local p, heap = heapScene(false)
	heap.set(5)
	local g = D.getExtra(203)
	local GP = V(169.6, F, -1503.2)
	local GY = yawTo(GP, V(173, F, -1497))
	local back = {D.getExtra(201), D.getExtra(205)}
	local rng = Random.new(7)
	local spots = {}
	local parts = {"RightHand", "RightHand", "RightHand", "RightLowerArm", "RightLowerArm"}
	for i = 1, 16 do
		local part = g:FindFirstChild(parts[(i - 1) % #parts + 1])
		if part then
			local s = D.prop("Bleed", V(0.02, 0.02, 0.02), part.CFrame, C(90, 0, 4), Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
			local face = rng:NextInteger(1, 3)
			table.insert(spots, {p = s, part = part, face = face, off = V(rng:NextNumber(-0.35, 0.35), rng:NextNumber(-0.35, 0.35), 0), t0 = rng:NextNumber(0.1, 1.4), r = rng:NextNumber(0.08, 0.16)})
		end
	end
	local coughs = {0.5, 1.3, 2.0}
	local done = {}
	local d = k.dur or 2.6
	return function(t)
		D.clock(0, 318, 0)
		deadPrince(p)
		D.put(g, GP, GY, D.idle(t, 3, {ra = {95, 25, 85}, la = {20, 10, 20}, head = {-22, 28, 0}, lean = 6}))
		D.face(g, t > 1.4 and "fear" or "nervous")
		for _, s in ipairs(spots) do
			local u = D.out(D.seg(t, s.t0, s.t0 + 0.7))
			local r = max(0.02, s.r * u)
			local pc = s.part.CFrame
			local sz = s.part.Size
			local cf
			if s.face == 1 then cf = pc * CFrame.new(s.off.X * sz.X, s.off.Y * sz.Y, -sz.Z / 2 - 0.01) * CFrame.Angles(0, rad(90), 0)
			elseif s.face == 2 then cf = pc * CFrame.new(sz.X / 2 + 0.01, s.off.Y * sz.Y, s.off.X * sz.Z)
			else cf = pc * CFrame.new(s.off.X * sz.X, s.off.Y * sz.Y, sz.Z / 2 + 0.01) * CFrame.Angles(0, rad(90), 0) end
			s.p.Size = V(0.04, r * 2, r * 2); s.p.CFrame = cf
			if u > 0.9 and math.random() < 0.01 then D.spurt(cf.Position, V(0, -1, 0), 1, 1.2, 0.1, 0.09) end
		end
		for i, m in ipairs(back) do
			local bp = GP + V(-2.6 + i * 1.2, 0, -3.5 - i)
			local c = 0
			for j, ct in ipairs(coughs) do
				local u = t - ct - i * 0.3
				if u > 0 and u < 0.35 then c = max(c, sin(u / 0.35 * math.pi)) end
				if u > 0.05 and not done[i * 10 + j] then
					done[i * 10 + j] = true
					local hd = m.Head
					D.spurt(hd.Position + hd.CFrame.LookVector * 0.6 - V(0, 0.25, 0), hd.CFrame.LookVector + V(0, -0.6, 0), 8, 4, 0.35, 0.09)
				end
			end
			D.put(m, bp, yawTo(bp, GP + V(4, 0, 6)), {lean = 15 + 20 * c, head = {0, 15 + 12 * c, 0}, ra = {110, -25, 120}, la = {50, 10, 60}})
			D.face(m, c > 0.3 and "pain" or "fear")
		end
		local hand = g.RightHand.Position
		local face = g.Head.Position
		local rk = D.ease(D.seg(t, d * 0.55, d * 0.85))
		local look = hand:Lerp(face, rk)
		local cp = GP + fwd(GY) * 4.0 + right(GY) * 1.2 + V(0, 4.6, 0)
		D.camPath({p = {{0, cp}, {d, cp + V(0, 0.4, 0)}}, l = {{0, look}, {d, look}}, f = {{0, 36}, {d, 38}}}, t, 0.12)
	end
end
-- ===================== the colour rooms =====================
local function roomFall(i, spots, camf)
	return function(k)
		D.roomSetup(i, false)
		local ms = {}
		for q, s in ipairs(spots) do ms[q] = {m = D.getExtra(220 + i * 5 + q), pos = V(rx(i) + s[1], F, -1500 + s[2]), yaw = s[3], t0 = s[4]} end
		local d = k.dur or 0.9
		return function(t)
			for _, s in ipairs(ms) do
				local u1, u2 = fallT(t, s.t0)
				fallPose(s.m, s.pos, s.yaw, u1, u2)
				D.face(s.m, u2 > 0.4 and "dead" or "pain")
				if u2 >= 1 and not s.hit then s.hit = true; D.shake = 0.3 end
			end
			D.shake = D.shake * 0.9
			D.camPath(camf(rx(i), d), t, 0.12)
		end
	end
end
sh.T14_6 = roomFall(6, {{0, 0, 200, 0.05}}, function(x, d)
	return {p = {{0, V(x + 5, 5.2, -1493)}, {d, V(x + 4.6, 5.2, -1493.4)}}, l = {{0, V(x, 2.6, -1500.5)}, {d, V(x, 2.2, -1500.5)}}, f = {{0, 50}, {d, 50}}} end)
sh.T14_5 = roomFall(5, {{-2.5, 1, 150, 0.0}, {2.2, -1.5, 230, 0.18}}, function(x, d)
	return {p = {{0, V(x - 7, 7.5, -1492)}, {d, V(x - 6.5, 7.3, -1492.5)}}, l = {{0, V(x, 2.0, -1500)}, {d, V(x, 1.8, -1500)}}, f = {{0, 52}, {d, 52}}} end)
sh.T14_4 = roomFall(4, {{-3.5, 0, 120, 0.0}, {0.5, 2.5, 180, 0.12}, {3.5, -2, 250, 0.24}}, function(x, d)
	return {p = {{0, V(x + 1, 11, -1490)}, {d, V(x + 1, 10.5, -1490.5)}}, l = {{0, V(x, 1.5, -1500)}, {d, V(x, 1.2, -1500)}}, f = {{0, 54}, {d, 54}}} end)
-- bodies lying in rooms 4-6 (for the wide and the empty-room shots)
local function bodies()
	local list = {{6, 0, 0, 200}, {5, -2.5, 1, 150}, {5, 2.2, -1.5, 230}, {4, -3.5, 0, 120}, {4, 0.5, 2.5, 180}, {4, 3.5, -2, 250}}
	for q, b in ipairs(list) do
		local m = D.getExtra(260 + q)
		fallPose(m, V(rx(b[1]) + b[2], F, -1500 + b[3]), b[4], 1, 1)
		D.face(m, "dead")
	end
end
-- T14b: high wide down the line of rooms: nobody standing
sh.T14b = function(k)
	D.roomSetup(6, true)
	D.fog(V(rx(5), 0.6, -1500), V(80, 1, 20), C(150, 120, 140), 12, 0.18)
	local d = k.dur or 2.2
	return function(t)
		bodies()
		D.camPath({p = {{0, V(rx(6) + 11, 7.8, -1500.5)}, {d, V(rx(6) + 10, 7.4, -1500.5)}}, l = {{0, V(rx(4) + 2, 0.8, -1500.5)}, {d, V(rx(4), 0.6, -1500.5)}}, f = {{0, 56}, {d, 54}}}, t, 0.04, D.smooth)
	end
end
-- T15: the empty blue ballroom: a fallen chair, a dropped violin, a still body
sh.T15 = function(k)
	D.roomSetup(1, false)
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.3
	local x = rx(1)
	local base = V(x - 3, F, -1503)
	-- toppled chair (lying on its back)
	local ccf = CFrame.new(base + V(0, 0.9, 0)) * CFrame.Angles(0, rad(25), 0) * CFrame.Angles(rad(-90), 0, 0)
	local WOOD = C(95, 55, 30)
	D.prop("Seat", V(1.8, 0.25, 1.8), ccf, WOOD, Enum.Material.Wood)
	D.prop("Back", V(1.8, 2.2, 0.25), ccf * CFrame.new(0, 1.2, 0.8), WOOD, Enum.Material.Wood)
	for _, o in ipairs({{-0.75, -0.75}, {0.75, -0.75}, {-0.75, 0.75}, {0.75, 0.75}}) do D.prop("Leg", V(0.22, 1.6, 0.22), ccf * CFrame.new(o[1], -0.9, o[2]), WOOD, Enum.Material.Wood) end
	-- violin + bow on the floor
	local vcf = CFrame.new(V(x + 1.5, F + 0.12, -1499.5)) * CFrame.Angles(0, rad(-30), 0)
	D.prop("ViolinBody", V(0.9, 0.22, 1.5), vcf, C(130, 60, 20), Enum.Material.Wood)
	D.prop("ViolinNeck", V(0.18, 0.14, 1.0), vcf * CFrame.new(0, 0.05, -1.2), C(30, 20, 15), Enum.Material.Wood)
	D.prop("Bow", V(0.06, 0.06, 2.4), CFrame.new(V(x + 2.6, F + 0.05, -1498.8)) * CFrame.Angles(0, rad(20), 0), C(60, 35, 20), Enum.Material.Wood)
	local m = D.getExtra(271)
	local d = k.dur or 3.2
	return function(t)
		fallPose(m, V(x + 4, F, -1503), 160, 1, 1)
		D.face(m, "dead")
		D.camPath({p = {{0, V(x - 8, 1.8, -1494)}, {d, V(x - 2, 1.8, -1494)}}, l = {{0, V(x - 1.5, 0.8, -1501)}, {d, V(x + 3, 0.8, -1501)}}, f = {{0, 50}, {d, 50}}}, t, 0.05, D.smooth)
	end
end
-- T16: down the line of rooms, the lights go out room by room; only the black room glows
sh.T16 = function(k)
	D.roomSetup(1, true)
	local rooms = workspace.RoomSet.Rooms
	local NAMES = {"1_Blue", "2_Purple", "3_Green", "4_Orange", "5_White", "6_Violet"}
	local groups = {}
	for j, n in ipairs(NAMES) do
		local r = rooms:FindFirstChild(n)
		local g = {}
		if r then for _, d in ipairs(r:GetDescendants()) do if d:IsA("BasePart") and (d.Name:find("Flame") or d.Name:find("Fire")) then table.insert(g, d) end end end
		groups[j] = {parts = g, t = 0.15 + (j - 1) * 0.33, out = false}
	end
	local exp0 = game.Lighting.ExposureCompensation
	local n = 0
	return function(t)
		for _, g in ipairs(groups) do
			if not g.out and t >= g.t then
				g.out = true; n += 1
				for _, p in ipairs(g.parts) do
					local smoke = D.emitter(D.anchorAt(p.Position), {Texture = D.TEX.smoke, Color = D.CS(C(160, 160, 160)), Size = D.NS({D.NSK(0, 0.2), D.NSK(1, 1.4)}),
						Transparency = D.NS({D.NSK(0, 0.4), D.NSK(1, 1)}), Lifetime = NumberRange.new(1.2, 2), Rate = 0, Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(10, 10)})
					smoke:Emit(6)
					D.hide(p)
				end
			end
		end
		game.Lighting.ExposureCompensation = exp0 - 0.16 * n
		local A = 0.6 - 0.1 * n
		game.Lighting.Ambient = C(30 * max(0, A), 30 * max(0, A), 40 * max(0, A))
		game.Lighting.OutdoorAmbient = game.Lighting.Ambient
		D.camPath({p = {{0, V(rx(1) - 11, 5.2, -1500.5)}, {2.6, V(rx(1) - 10.5, 5.2, -1500.5)}}, l = {{0, V(rx(7), 5, -1500.5)}, {2.6, V(rx(7), 5, -1500.5)}}, f = {{0, 30}, {2.6, 30}}}, t, 0.03)
	end
end
-- T17 / T17b: the pendulum slows... and stops
sh.T17 = function(k)
	blackScene()
	local ph = 0
	local d = k.dur or 1.6
	return function(t, dt)
		local s = 1 - 0.55 * D.seg(t, 0, d)
		ph += (dt or 0) * math.pi * s
		D.clock(0, 318, 14 * s * sin(ph))
		D.camPath({p = {{0, V(177.3, 6.4, -1505.8)}, {d, V(177.0, 6.4, -1506.4)}}, l = {{0, V(176, 6.2, -1510.9)}, {d, V(176, 6.2, -1510.9)}}, f = {{0, 44}, {d, 42}}}, t, 0.08)
	end
end
sh.T17b = function(k)
	blackScene()
	local d = k.dur or 1.6
	return function(t)
		local u = D.out(D.seg(t, 0, 0.35))
		D.clock(0, 318, 5 * (1 - u) * cos(t * 2))
		local c = V(176, 12.5, -1510.65)
		D.camPath({p = {{0, c + V(0.5, -0.3, 4.6)}, {d, c + V(0.5, -0.3, 4.4)}}, l = {{0, c}, {d, c}}, f = {{0, 40}, {d, 40}}}, t, 0.0)
	end
end
-- ===================== dawn at the gate =====================
D.looks.dawn = {Brightness = 1.3, Ambient = C(70, 76, 92), Outdoor = C(110, 116, 135), exp = 0.35, atmo = {0.42, C(165, 172, 190), C(90, 96, 112), 1.4}, sat = -0.25, con = 0.12, tint = C(222, 230, 245), clock = 6.4}
local G = D.G
local function dawnSetup()
	D.look("dawn")
	D.hideRooms()
	D.fog(G + V(0, 1, 40), V(60, 1, 70), C(175, 180, 195), 10, 0.2)
	workspace.RoomSet.Gate.Doors:PivotTo(workspace.RoomSet.Gate.Doors:GetPivot())
end
-- T18: the servant climbs down the outside of the welded gate and drops to the road
sh.T18 = function(k)
	dawnSetup()
	local s = D.cast("Servant")
	local d = k.dur or 2.4
	local Z = G.Z + 1.4
	return function(t)
		local u = D.seg(t, 0, 1.5)
		local drop = D.inn(D.seg(t, 1.5, 1.85))
		local land = D.out(D.seg(t, 1.85, 2.3))
		local y = 0.7 + (5.5 - 4.0 * u) * (1 - drop)
		local ph = t * 7
		local pose
		if drop < 1 then
			pose = {ra = {165 + 10 * sin(ph), 15, 20}, la = {165 - 10 * sin(ph), 15, 20}, rl = {40 + 25 * sin(ph), 60 + 25 * sin(ph), 0}, ll = {40 - 25 * sin(ph), 60 - 25 * sin(ph), 0}, head = {0, -10, 0}}
		else
			local c = 1 - land * 0.6
			pose = {ra = {40 * c, 20, 20}, la = {40 * c, 20, 20}, rl = {60 * c, 90 * c, 0}, ll = {60 * c, 90 * c, 0}, lean = 25 * c, head = {0, -10, 0}}
			y = 0.7 - 0.9 * c
		end
		D.put(s, V(G.X + 1.5, y, Z), 0, pose)
		D.face(s, "fear")
		D.camPath({p = {{0, G + V(6, 2.0, 17)}, {d, G + V(5.4, 2.2, 16)}}, l = {{0, G + V(0.5, 4.5, 0)}, {d, G + V(1, 2.6, 0)}}, f = {{0, 48}, {d, 48}}}, t, 0.12)
	end
end
-- T19: he walks away down the road, stops, and looks back at the castle
sh.T19 = function(k)
	dawnSetup()
	local s = D.cast("Servant")
	local d = k.dur or 3.4
	local a, b = G + V(1.5, 0.7, 4), G + V(1.5, 0.7, 11)
	return function(t)
		local pos, moving = D.walker(s, a, b, t, 2.6, 1.15, {head = {0, 10, 0}})
		if not moving then
			local u = D.ease(D.seg(t, 2.9, 3.9))
			D.put(s, b, 180 + 40 * u, D.idle(t, 2, {head = {75 * u, -4 * u, 0}, turn = 20 * u}))
		end
		D.face(s, "sad")
		D.camPath({p = {{0, G + V(3.8, 5.0, 24)}, {d, G + V(3.4, 4.6, 21)}}, l = {{0, G + V(0.5, 4.6, 0)}, {d, b + V(0, 3.4, -4)}}, f = {{0, 46}, {d, 44}}}, t, 0.08, D.smooth)
	end
end
-- ===================== a dark house window (the street) =====================
local WIN = V(6, 8, -14)
local function windowSet(withShape)
	for _, d in ipairs(workspace.Street:GetDescendants()) do if d.Name == "Window" and (d.Position - V(6, 8, -14)).Magnitude < 1.5 then WIN = d.Position end end
	D.only({"Street"})
	D.look("night")
	game.Lighting.ExposureCompensation = 0.4
	local zf = WIN.Z + 0.32
	D.prop("WinDark", V(4.2, 3.7, 0.02), CFrame.new(V(WIN.X, WIN.Y, zf)), C(58, 64, 92), Enum.Material.SmoothPlastic)
	if withShape then
		local SH = C(2, 2, 3)
		D.prop("ShapeBody", V(2.0, 1.9, 0.02), CFrame.new(V(WIN.X + 0.5, WIN.Y - 1.0, zf + 0.01)), SH, Enum.Material.SmoothPlastic)
		D.prop("ShapeHead", V(0.02, 1.2, 1.2), CFrame.new(V(WIN.X + 0.5, WIN.Y + 0.55, zf + 0.01)) * CFrame.Angles(0, rad(90), 0), SH, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
		D.prop("ShapeHood", V(1.5, 1.2, 0.02), CFrame.new(V(WIN.X + 0.5, WIN.Y + 0.45, zf + 0.012)), SH, Enum.Material.SmoothPlastic)
		for _, x in ipairs({-0.2, 0.2}) do
			local e = D.prop("ShapeEye", V(0.07, 0.07, 0.02), CFrame.new(V(WIN.X + 0.5 + x, WIN.Y + 0.6, zf + 0.02)), C(255, 30, 20), Enum.Material.Neon)
			e.Transparency = 0.35
		end
	end
	local gl = D.prop("WinGlass", V(4.2, 3.7, 0.02), CFrame.new(V(WIN.X, WIN.Y, zf + 0.04)), C(120, 135, 170), Enum.Material.Glass)
	gl.Transparency = 0.55; gl.Reflectance = 0.25
end
sh.T20 = function(k)
	windowSet(false)
	local d = k.dur or 2.4
	return function(t)
		D.camPath({p = {{0, WIN + V(0.8, -2.4, 18)}, {d, WIN + V(0.5, -1.6, 12)}}, l = {{0, WIN}, {d, WIN}}, f = {{0, 40}, {d, 32}}}, t, 0.05, D.smooth)
	end
end
sh.T20b = function(k)
	windowSet(true)
	local d = k.dur or 1.4
	return function(t)
		D.camPath({p = {{0, WIN + V(0.5, -1.6, 12)}, {d, WIN + V(0.45, -1.5, 11.6)}}, l = {{0, WIN}, {d, WIN}}, f = {{0, 32}, {d, 31}}}, t, 0.03)
	end
end
end
]==]
m.Parent = par
return 'Z_P3_End installed: ' .. #m.Source .. ' chars'
