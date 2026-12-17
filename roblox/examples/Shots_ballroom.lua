return function(D)
local C, rx, sh = D.C, D.rx, D.shots
local V = Vector3.new
local rad, sin, cos, abs = math.rad, math.sin, math.cos, math.abs
local rooms = workspace.RoomSet.Rooms
local NAMES = {"Blue", "Purple", "Green", "Orange", "White", "Violet", "Black"}
local function roomModel(i) return rooms:FindFirstChild(i .. "_" .. NAMES[i]) end
local function roomSetup(i, lightAll)
	D.look("ball", NAMES[i])
	local r = roomModel(i)
	D.lightFlames(r, C(255, 185, 120), 16, 1.6)
	if lightAll then for j = 1, 7 do if j ~= i then D.lightFlames(roomModel(j), j == 7 and C(255, 60, 40) or C(255, 185, 120), 14, 1.2) end end end
	for _, d in ipairs(r:GetChildren()) do if d.Name == "Window" then D.light(d, D.roomTint[NAMES[i]], 18, 1.2) end end
	D.dust(V(rx(i), 8, -1500), Vector3.new(24, 12, 26), C(255, 230, 200), 10)
end
D.roomSetup = roomSetup
-- ===== crowds =====
local used = 0
local function crowd(i, n, opts)
	opts = opts or {}
	local rng = Random.new(opts.seed or i * 31)
	local list = {}
	local x0 = rx(i)
	for k = 1, n do
		used += 1
		local m = D.getExtra(opts.base and (opts.base + k) or used)
		local gx = ((k - 1) % 4) - 1.5
		local gz = math.floor((k - 1) / 4) - 1.5
		local pos = V(x0 + gx * 5 + rng:NextNumber(-1.2, 1.2) + (opts.dx or 0), D.F, -1500 + gz * 5.5 + rng:NextNumber(-1.2, 1.2) + (opts.dz or 0))
		table.insert(list, {m = m, pos = pos, seed = k * 1.7 + i, style = (k + i) % 5, yaw = 180 + rng:NextNumber(-60, 60)})
	end
	return list
end
D.crowdList = crowd
local function animCrowd(list, t, o)
	o = o or {}
	for _, c in ipairs(list) do
		local tt = t * (o.speed or 1)
		local frozen = o.freeze and t >= o.freeze and (not o.unfreeze or t < o.unfreeze)
		if o.freeze and t >= o.freeze then tt = o.unfreeze and t >= o.unfreeze and (t - (o.unfreeze - o.freeze)) * (o.speed or 1) or o.freeze * (o.speed or 1) end
		local pose, off, yawAdd = D.dance(tt + c.seed, c.seed, c.style)
		if o.stand then pose = D.idle(t, c.seed, {}) ; off = Vector3.zero; yawAdd = 0 end
		if frozen and o.look then
			local h = pose.head or {0, 0, 0}
			pose.head = {h[1] * 0.3 + (o.lookYaw or 0), -5, 0}
		end
		D.put(c.m, c.pos + off, c.yaw + yawAdd, pose)
		local face = o.face or "happy"
		if frozen then face = o.frozenFace or "shock" end
		if o.laugh and t > o.laugh then face = "laugh" end
		if c.face ~= face then D.face(c.m, face); c.face = face end
	end
end
D.animCrowd = animCrowd
local function reset() used = 0 end
-- goblet / prop helpers
local function goblet()
	local cup = D.prop("Cup", Vector3.new(0.5, 0.6, 0.5), CFrame.new(), C(225, 175, 60), Enum.Material.Metal)
	local wine = D.prop("Wine", Vector3.new(0.42, 0.08, 0.42), CFrame.new(), C(110, 0, 10), Enum.Material.Glass)
	local stem = D.prop("Stem", Vector3.new(0.15, 0.5, 0.15), CFrame.new(), C(225, 175, 60), Enum.Material.Metal)
	return function(hand)
		local base = hand.CFrame * CFrame.new(0, -0.15, -0.35)
		cup.CFrame = base * CFrame.new(0, 0.35, 0); wine.CFrame = base * CFrame.new(0, 0.62, 0); stem.CFrame = base * CFrame.new(0, -0.15, 0)
	end
end
-- ===== S09: the prince laughs, goblet high, crowd swirling =====
sh.S09 = function(k)
	reset(); roomSetup(1, false)
	local list = crowd(1, 12, {dz = -5})
	for _, c in ipairs(list) do if (c.pos - V(rx(1), D.F, -1499)).Magnitude < 3.5 then c.pos = c.pos + Vector3.new(0, 0, -4) end end
	local p = D.cast("Prince")
	local g = goblet()
	return function(t)
		animCrowd(list, t)
		local w = sin(t * 3)
		local laugh = D.smooth(D.seg(t, 0.5, 0.9))
		D.put(p, V(rx(1), D.F, -1499), 180 + 8 * w, {ra = {160, 10, 10}, la = {30, 20, 30}, head = {6 * w, -8 - 22 * laugh, 4 * w}, lean = -4 - 8 * laugh})
		D.face(p, laugh > 0.5 and "laugh" or "smug")
		g(p.RightHand)
		local a = rad(200 + t * 22)
		local c = V(rx(1), 0, -1499)
		D.camPath({p = {{0, c + Vector3.new(sin(rad(200)) * 7, 3.2, cos(rad(200)) * -7 + 0)}, {4, c + Vector3.new(sin(rad(240)) * 6, 3.6, cos(rad(240)) * -6)}}, l = {{0, c + Vector3.new(0, 5.5, 0)}, {4, c + Vector3.new(0, 5.8, 0)}}, f = {{0, 50}, {4, 46}}}, t, 0.15, D.smooth)
	end
end
-- S09b: crane up over a packed, dancing room
sh.S09b = function(k)
	reset(); roomSetup(4, false)
	local list = crowd(4, 16)
	return function(t)
		animCrowd(list, t)
		D.camPath({p = {{0, V(rx(4) - 2, 4, -1488)}, {3, V(rx(4) - 1, 13, -1489)}}, l = {{0, V(rx(4), 4, -1503)}, {3, V(rx(4), 1, -1503)}}, f = {{0, 55}, {3, 58}}}, t, 0.15, D.smooth)
	end
end
-- S13a: wine
sh.S13a = function(k)
	reset(); roomSetup(2, false)
	local list = crowd(2, 6, {dz = -3})
	local a, b = D.getExtra(30), D.getExtra(31)
	local g = goblet()
	local bottle = D.prop("Bottle", Vector3.new(0.45, 1.3, 0.45), CFrame.new(), C(20, 50, 30), Enum.Material.Glass)
	local neck = D.prop("Neck", Vector3.new(0.18, 0.5, 0.18), CFrame.new(), C(20, 50, 30), Enum.Material.Glass)
	local c = V(rx(2) + 2, D.F, -1492)
	local nxt = 0
	return function(t, dt)
		animCrowd(list, t, {speed = 0.8})
		D.put(a, c, 160, D.idle(t, 1, {ra = {75, -5, 50}, head = {0, 12, 0}}))
		D.put(b, c + Vector3.new(1.9, 0, -1.2), 230, D.idle(t, 2, {la = {95, 0, 50}, head = {0, 18, 0}}))
		g(a.RightHand)
		local bh = b.LeftHand.CFrame
		local bc = bh * CFrame.new(0, -0.2, -0.5) * CFrame.Angles(rad(-115), 0, 0)
		bottle.CFrame = bc; neck.CFrame = bc * CFrame.new(0, 0.85, 0)
		local mouth = (bc * CFrame.new(0, 1.1, 0)).Position
		if t > nxt then nxt = t + 0.02; D.spurt(mouth, Vector3.new(0, -1, 0) + (a.RightHand.Position - mouth).Unit * 0.4, 1, 3, 0.05, 0.1) end
		D.floorY = a.RightHand.Position.Y - 0.2
		D.camPath({p = {{0, a.RightHand.Position + Vector3.new(-2.4, 0.9, 2.2)}, {2, a.RightHand.Position + Vector3.new(-1.8, 1.0, 1.7)}}, l = {{0, a.RightHand.Position + Vector3.new(0.5, 0.7, -0.3)}, {2, a.RightHand.Position + Vector3.new(0.5, 0.6, -0.3)}}, f = {{0, 46}, {2, 40}}}, t, 0.12)
	end
end
-- S13b: music - a masked fiddler sawing away
sh.S13b = function(k)
	reset(); roomSetup(3, false)
	local list = crowd(3, 6, {dz = -4})
	local m = D.getExtra(32)
	local body = D.prop("Violin", Vector3.new(0.5, 0.18, 1.2), CFrame.new(), C(140, 60, 20), Enum.Material.Wood)
	local nk = D.prop("VNeck", Vector3.new(0.12, 0.12, 0.9), CFrame.new(), C(30, 20, 10), Enum.Material.Wood)
	local bow = D.prop("Bow", Vector3.new(0.06, 0.06, 2.2), CFrame.new(), C(200, 180, 150), Enum.Material.Wood)
	local c = V(rx(3), D.F, -1493)
	return function(t)
		animCrowd(list, t)
		local s = sin(t * 9)
		D.put(m, c, 200, {la = {90, 45, 100}, ra = {60 + 12 * s, 40 + 18 * s, 70}, head = {-25, 18, 20}, lean = 4 + 2 * s, side = 3 * s})
		D.face(m, "proud")
		local sh0 = m.UpperTorso.CFrame * CFrame.new(-0.7, 0.75, -0.55)
		local vcf = sh0 * CFrame.Angles(rad(15), rad(35), rad(-20))
		body.CFrame = vcf; nk.CFrame = vcf * CFrame.new(0, 0.05, -1.0)
		local rh = m.RightHand.Position
		bow.CFrame = CFrame.lookAt(rh, (vcf * CFrame.new(0, 0.2, 0)).Position) * CFrame.new(0, 0, -0.9) * CFrame.Angles(0, rad(70), 0)
		D.camPath({p = {{0, c + Vector3.new(2.6, 5.2, 3.6)}, {2, c + Vector3.new(1.6, 5.0, 3.2)}}, l = {{0, c + Vector3.new(-0.2, 4.6, 0)}, {2, c + Vector3.new(-0.3, 4.7, 0)}}, f = {{0, 48}, {2, 44}}}, t, 0.15)
	end
end
-- S13c: masks whirl past the lens
sh.S13c = function(k)
	reset(); roomSetup(6, false)
	local list = crowd(6, 12)
	local near = {}
	for q = 1, 4 do near[q] = D.getExtra(32 + q) end
	local c = V(rx(6), D.F, -1494)
	return function(t)
		animCrowd(list, t)
		for q, m in ipairs(near) do
			local ph = t * 1.1 + q * 0.55
			local x = ((ph % 2.2) - 1.1) * 7
			local pose = D.dance(t * 1.3 + q, q, 0)
			D.put(m, c + Vector3.new(x, 0, 2.2 + (q % 2) * 1.2), 180 + t * 160 + q * 90, pose)
			D.face(m, "happy")
		end
		D.camPath({p = {{0, c + Vector3.new(0, 4.6, 7)}, {2, c + Vector3.new(-0.8, 4.4, 6.6)}}, l = {{0, c + Vector3.new(0, 4.4, 0)}, {2, c + Vector3.new(-0.5, 4.3, 0)}}, f = {{0, 52}, {2, 50}}, r = {{0, -6}, {2, 4}}}, t, 0.2)
	end
end
-- ===== S14: "and seven rooms" - fly through every archway =====
local function allCrowds(nPer)
	local lists = {}
	for i = 1, 6 do lists[i] = crowd(i, nPer, {dz = (i % 2 == 0) and 3 or -3}) end
	return lists
end
sh.S14 = function(k)
	reset()
	roomSetup(1, true)
	D.look("ball", "Purple")
	local lists = allCrowds(5)
	for i, l in ipairs(lists) do for _, c in ipairs(l) do c.pos = Vector3.new(c.pos.X, c.pos.Y, c.pos.Z + (c.pos.Z > -1500 and 3 or -3)) end end
	return function(t)
		for _, l in ipairs(lists) do animCrowd(l, t) end
		D.camPath({p = {{0, V(rx(1) - 9, 6, -1500)}, {k.dur or 2.4, V(rx(7) - 16, 6.2, -1500)}}, l = {{0, V(rx(7) + 4, 6, -1500)}, {k.dur or 2.4, V(rx(7) + 6, 5.5, -1500)}}, f = {{0, 60}, {k.dur or 2.4, 52}}}, t, 0.1, D.ease)
	end
end
-- ===== S15_i: one fast moving shot per colour =====
local CAMS = {
	function(c, t) return {p = {{0, c + Vector3.new(-6, 4, 8)}, {1, c + Vector3.new(-2, 4.5, 8)}}, l = {{0, c + Vector3.new(-2, 4, 0)}, {1, c + Vector3.new(2, 4, 0)}}, f = {{0, 50}, {1, 48}}} end,
	function(c, t) return {p = {{0, c + Vector3.new(3, 1.4, 7)}, {1, c + Vector3.new(1, 2, 6)}}, l = {{0, c + Vector3.new(0, 7, 0)}, {1, c + Vector3.new(0, 6, 0)}}, f = {{0, 55}, {1, 52}}, r = {{0, -10}, {1, -6}}} end,
	function(c, t) return {p = {{0, c + Vector3.new(0, 15, 4)}, {1, c + Vector3.new(1, 14, 3)}}, l = {{0, c + Vector3.new(0, 0, 0.5)}, {1, c + Vector3.new(0.5, 0, 0)}}, f = {{0, 60}, {1, 56}}, r = {{0, 0}, {1, 25}}} end,
	function(c, t) return {p = {{0, c + Vector3.new(5, 4.5, 7)}, {1, c + Vector3.new(4, 4.5, 7)}}, l = {{0, c + Vector3.new(7, 4, -2)}, {0.35, c + Vector3.new(-3, 4, 0)}, {1, c + Vector3.new(-4, 4, 0)}}, f = {{0, 50}, {1, 50}}} end,
	function(c, t) return {p = {{0, c + Vector3.new(0.5, 4.5, 10)}, {1, c + Vector3.new(0.3, 4.6, 6.5)}}, l = {{0, c + Vector3.new(0, 4.4, 0)}, {1, c + Vector3.new(0, 4.4, 0)}}, f = {{0, 52}, {1, 46}}} end,
	function(c, t) return {p = {{0, c + Vector3.new(-5, 6, 7)}, {1, c + Vector3.new(-3, 5, 8)}}, l = {{0, c + Vector3.new(0, 3, 0)}, {1, c + Vector3.new(1, 4, 0)}}, f = {{0, 52}, {1, 50}}, r = {{0, 12}, {1, 5}}} end,
}
for i = 1, 6 do
	sh["S15_" .. i] = function(k)
		reset(); roomSetup(i, false)
		local list = crowd(i, 12)
		local c = V(rx(i), 0, -1500)
		local d = k.dur or 0.8
		return function(t)
			animCrowd(list, t, {speed = 1.2})
			D.camPath(CAMS[i](c, t), t / (d + 0.3), 0.12, D.smooth)
		end
	end
end
-- ===== black room from the violet room =====
local function blackAndViolet()
	reset()
	roomSetup(6, false)
	D.blackSetup()
	D.look("ball", "Violet")
	D.lightFlames(roomModel(7), C(255, 60, 40), 18, 2)
end
sh.S16 = function(k)
	blackAndViolet()
	local list = crowd(6, 8, {dx = -3})
	for _, c in ipairs(list) do
		local dz = c.pos.Z + 1500
		if math.abs(dz) < 4.5 then c.pos = c.pos + Vector3.new(0, 0, dz >= 0 and 5 or -5) end
		c.yaw = 180 + (dz >= 0 and 30 or -150)
	end
	return function(t)
		animCrowd(list, t, {speed = 0.8})
		D.clock(0, 300, D.pend(t))
		D.camPath({p = {{0, V(rx(6) - 6, 6.2, -1500)}, {3, V(rx(6) + 7, 6, -1500)}}, l = {{0, V(rx(7) + 6, 6.5, -1504)}, {3, V(rx(7) + 6, 6.5, -1505)}}, f = {{0, 50}, {3, 44}}}, t, 0.08, D.smooth)
	end
end
-- S17: red windows, blood running down the glass
sh.S17 = function(k)
	D.blackSetup()
	local wx, wy, wz = rx(7), 10, -1515.62
	local streaks = {}
	local rng = Random.new(5)
	for i = 1, 11 do
		local x = wx + rng:NextNumber(-2.7, 2.7)
		local p = D.prop("Streak", Vector3.new(rng:NextNumber(0.18, 0.34), 0.1, 0.06), CFrame.new(x, wy + 5.8, wz), C(30, 0, 0), Enum.Material.SmoothPlastic)
		local bead = D.prop("Bead", Vector3.new(0.42, 0.42, 0.14), CFrame.new(x, wy + 5.8, wz), C(40, 0, 0), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
		table.insert(streaks, {p = p, b = bead, x = x, t0 = rng:NextNumber(0, 1.2), v = rng:NextNumber(1.6, 4)})
	end
	return function(t)
		for _, s in ipairs(streaks) do
			local L = math.clamp((t - s.t0) * s.v, 0, 11)
			s.p.Size = Vector3.new(s.p.Size.X, math.max(0.05, L), 0.06)
			s.p.CFrame = CFrame.new(s.x, wy + 5.8 - L / 2, wz)
			s.b.CFrame = CFrame.new(s.x, wy + 5.8 - L, wz + 0.02)
		end
		D.clock(0, 300, D.pend(t))
		D.camPath({p = {{0, V(wx + 2.5, 4, -1505)}, {3, V(wx + 1.8, 6.2, -1507.5)}}, l = {{0, V(wx, 5, -1515)}, {3, V(wx, 10.5, -1515)}}, f = {{0, 52}, {3, 46}}}, t, 0.1, D.smooth)
	end
end
-- S18: a guest dares the doorway, then backs away
local ARCHX = rx(7) - 13.5
sh.S18 = function(k)
	blackAndViolet()
	local g = D.cast("G3"); D.scale(g, 1)
	return function(t)
		D.clock(0, 300, D.pend(t))
		local u = D.ease(D.seg(t, 0, 0.9))
		local back = D.ease(D.seg(t, 1.2, 2.2))
		local x = ARCHX - 5 + 3.4 * u - 3.8 * back
		local ph = (t < 1.2) and t * 5 or -t * 5
		local pose, bob = D.walk(ph, (u < 1 and u > 0) and 0.6 or (back > 0 and back < 1 and 0.6 or 0), {head = {0, -6 + 12 * back, 0}, la = {40 * back, 10, 60 * back}, ra = {50 * back, 10, 70 * back}, lean = -10 * back})
		if u >= 1 and back <= 0 then pose = D.idle(t, 2, {head = {14 * sin(t * 4), 4, 0}}) end
		D.put(g, V(x, D.F + bob, -1500.5), -90, pose)
		D.face(g, back > 0 and "fear" or "nervous")
		D.camPath({p = {{0, V(rx(7) + 6, 4.2, -1497)}, {3, V(rx(7) + 4, 4.4, -1498)}}, l = {{0, V(ARCHX, 5, -1500.5)}, {3, V(ARCHX, 5, -1500.5)}}, f = {{0, 46}, {3, 40}}}, t, 0.12)
	end
end
-- S19: only the servant walks in, candle in hand
sh.S19 = function(k)
	blackAndViolet()
	local s = D.cast("Servant")
	local g = D.cast("G3")
	local candle = D.prop("Candle", Vector3.new(0.25, 0.7, 0.25), CFrame.new(), C(240, 230, 200), Enum.Material.SmoothPlastic)
	local wick = D.prop("Wick", Vector3.new(0.15, 0.2, 0.15), CFrame.new(), C(255, 200, 120), Enum.Material.Neon)
	D.flame(wick, 0.35); local L = D.light(wick, C(255, 180, 110), 12, 2.5)
	table.insert(D.flames, {l = L, b = 2.5, seed = 3, p = wick})
	return function(t)
		D.clock(0, 300, D.pend(t))
		D.put(g, V(ARCHX - 5.5, D.F, -1497), -60, D.idle(t, 4, {head = {20, 0, 0}, la = {30, 10, 60}, ra = {30, 10, 60}}))
		D.face(g, "fear")
		local pos = D.walker(s, V(ARCHX - 6, D.F, -1500.5), V(rx(7) + 2, D.F, -1500.5), t, 3.4, 1.15, {la = {70, 10, 60}, head = {0, -4, 0}})
		D.face(s, "stern")
		local hc = s.LeftHand.CFrame * CFrame.new(0, -0.1, -0.3)
		candle.CFrame = CFrame.new(hc.Position + Vector3.new(0, 0.3, 0)); wick.CFrame = CFrame.new(hc.Position + Vector3.new(0, 0.75, 0))
		D.camPath({p = {{0, V(rx(7) + 6.5, 3.4, -1498)}, {3, V(rx(7) + 7, 3.8, -1497)}}, l = {{0, V(ARCHX + 1, 5, -1500.5)}, {3, pos + Vector3.new(0, 4.5, 0)}}, f = {{0, 50}, {3, 46}}}, t, 0.15)
	end
end
-- S20: tilt up the clock
sh.S20 = function(k)
	D.blackSetup()
	return function(t)
		D.clock(0, 300 + t * 6, D.pend(t))
		D.camPath({p = {{0, Vector3.new(178.5, 1.6, -1501.5)}, {3, Vector3.new(177.5, 2.2, -1502.5)}}, l = {{0, Vector3.new(176, 3, -1511)}, {3, Vector3.new(176, 13.5, -1511)}}, f = {{0, 55}, {3, 52}}}, t, 0.1, D.ease)
	end
end
-- S21: the hour strikes
sh.S21 = function(k)
	D.blackSetup()
	local hit = false
	local strike = k.strike or 0.35
	return function(t)
		local m = 354 + 6 * D.out(D.seg(t, strike, strike + 0.08))
		D.clock(k.hour or 330, m, D.pend(t))
		if t > strike and not hit then hit = true; D.shake = 0.6; if D.K.Glow then D.K.Glow.Color = C(255, 240, 200) end end
		D.shake = D.shake * 0.9
		D.camPath({p = {{0, Vector3.new(177.2, 12.2, -1505.6)}, {2, Vector3.new(176.6, 12.4, -1506.6)}}, l = {{0, Vector3.new(176, 12.5, -1511)}, {2, Vector3.new(176, 12.5, -1511)}}, f = {{0, 48}, {2, 44}}}, t, 0.1)
	end
end
-- S21b: music stops - everyone freezes mid-dance
sh.S21b = function(k)
	reset(); roomSetup(4, false)
	local list = crowd(4, 16, {dz = -5})
	local fz = k.freeze or 0.25
	return function(t)
		animCrowd(list, t, {freeze = fz, look = true, lookYaw = 0})
		D.camPath({p = {{0, V(rx(4) - 7, 5.4, -1487.2)}, {4, V(rx(4) + 4, 5.0, -1487.6)}}, l = {{0, V(rx(4) - 2, 4.2, -1502)}, {4, V(rx(4) + 6, 4.2, -1503)}}, f = {{0, 52}, {4, 50}}}, t, 0.04, D.smooth)
	end
end
-- S22: then they laugh and dance again
sh.S22 = function(k)
	reset(); roomSetup(3, false)
	local list = crowd(3, 16, {dz = -5})
	return function(t)
		animCrowd(list, t, {freeze = 0, unfreeze = 0.35, laugh = 0.2})
		local c = V(rx(3), 0, -1500)
		D.camPath({p = {{0, c + Vector3.new(-7, 4.2, 12.6)}, {3, c + Vector3.new(2, 6.2, 12.8)}}, l = {{0, c + Vector3.new(0, 4.2, 0)}, {3, c + Vector3.new(2, 3.6, 0)}}, f = {{0, 52}, {3, 50}}}, t, 0.18, D.smooth)
	end
end
-- ===== counting =====
local function scroll(parent)
	local sc = D.prop("Scroll", Vector3.new(1.3, 1.7, 0.06), CFrame.new(), C(226, 212, 176), Enum.Material.SmoothPlastic)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.CanvasSize = Vector2.new(260, 340); sg.LightInfluence = 1; sg.Parent = sc
	local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1, 1); tl.BackgroundTransparency = 1; tl.Font = Enum.Font.Fondamento; tl.TextColor3 = C(50, 25, 15); tl.TextScaled = true; tl.Text = ""; tl.Parent = sg
	return sc, tl
end
-- S23: guests stream past; the servant counts them on his scroll
sh.S23 = function(k)
	reset(); roomSetup(1, false)
	local s = D.cast("Servant")
	local sc, tl = scroll()
	local walkers = {}
	for q = 1, 7 do walkers[q] = D.getExtra(q) end
	local c = V(rx(1) - 6, D.F, -1496)
	local n0 = k.from or 952
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.7
	return function(t)
		for q, m in ipairs(walkers) do
			local tt = (t + q * 0.55) % 3.85
			D.walker(m, c + Vector3.new(-6, 0, -3.2 + (q % 2) * 1.2), c + Vector3.new(16, 0, -3.2 + (q % 2) * 1.2), tt, 4.2, 1.15)
		end
		local tick = sin(t * 7)
		D.put(s, c + Vector3.new(1, 0, 1.2), 200, {la = {75, 5, 70}, ra = {55 + 10 * tick, -10, 80}, head = {-15 + 25 * sin(t * 1.6), 14, 0}})
		local hc = s.UpperTorso.CFrame * CFrame.new(-0.1, -0.6, -1.6) * CFrame.Angles(rad(-60), 0, 0)
		sc.CFrame = hc * CFrame.Angles(0, 0, math.pi)
		local n = math.min(1000, n0 + math.floor(t * (k.rate or 14)))
		tl.Text = "GUESTS\n" .. n
		D.camPath({p = {{0, c + Vector3.new(4.2, 5.2, 5.6)}, {3, c + Vector3.new(3.4, 5.0, 4.9)}}, l = {{0, c + Vector3.new(0, 3.6, -1.5)}, {3, c + Vector3.new(0.3, 3.4, -1)}}, f = {{0, 55}, {3, 50}}}, t, 0.12)
	end
end
-- S23b: close on the scroll: 1000
sh.S23b = function(k)
	local up = sh.S23({from = 997, rate = 4})
	return function(t)
		up(t)
		local s = D.cast("Servant")
		local sc = D.props:FindFirstChild("Scroll")
		local p = sc.Position
		local nrm = sc.CFrame:VectorToWorldSpace(Vector3.new(0, 0, 1))
		D.camPath({p = {{0, p + nrm * 1.9}, {2, p + nrm * 1.45}}, l = {{0, p}, {2, p}}, f = {{0, 50}, {2, 46}}}, t, 0.04)
	end
end
-- S24: midnight - both hands climb to twelve
sh.S24 = function(k)
	D.blackSetup()
	return function(t)
		local u = D.ease(D.seg(t, 0, 1.6))
		D.clock(352 + 8 * u, 330 + 30 * u, D.pend(t))
		D.camPath({p = {{0, Vector3.new(175, 12.8, -1506)}, {2, Vector3.new(175.8, 12.6, -1507.4)}}, l = {{0, Vector3.new(176, 12.5, -1511)}, {2, Vector3.new(176, 12.5, -1511)}}, f = {{0, 50}, {2, 42}}}, t, 0.08, D.smooth)
	end
end
-- S24b: the chimes - frozen crowd, counted one by one (servant's POV over his shoulder)
local function countScene(k)
	reset(); roomSetup(6, false)
	local list = crowd(6, 14, {dz = -2})
	local s = D.cast("Servant")
	local f = D.cast("Figure"); D.scale(f, 1.4)
	local fpos = V(rx(6) + 7.5, D.F, -1508)
	local sp = V(rx(6) - 9, D.F, -1490)
	return list, s, f, fpos, sp
end
sh.S24b = function(k)
	local list, s, f, fpos, sp = countScene(k)
	local dur = k.dur or 3.8
	return function(t)
		animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "neutral"})
		D.put(f, fpos, 205, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -6, 0}})
		local u = D.seg(t, 0, dur)
		local aim = V(rx(6) - 8, 4, -1500):Lerp(V(rx(6) + 4, 4, -1506), u)
		local yaw = math.deg(math.atan2(-(aim.X - sp.X), -(aim.Z - sp.Z)))
		local beat = (t % 0.31) / 0.31
		D.put(s, sp, yaw, {ra = {88, 0, 4 - 10 * (1 - beat)}, head = {0, 6, 0}, turn = 0})
		local eye = sp + Vector3.new(0, 5.4, 0) + (CFrame.Angles(0, rad(yaw), 0) * Vector3.new(-1.9, 0, 2.6))
		D.camPath({p = {{0, eye}, {dur, eye}}, l = {{0, aim}, {dur, aim}}, f = {{0, 48}, {dur, 46}}}, t, 0.08)
		local cf = CFrame.lookAt(eye, aim)
		workspace.CurrentCamera.CFrame = cf * CFrame.Angles(0, 0, rad(90))
	end
end
-- S25: the count lands on someone who is not on the list
sh.S25 = function(k)
	local list, s, f, fpos, sp = countScene(k)
	return function(t)
		animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "neutral"})
		D.put(f, fpos, 205, D.idle(t * 0.3, 1, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -6, 0}}))
		D.put(s, sp, 200, {ra = {88, 0, 4}, head = {0, 6, 0}})
		local fh = fpos + Vector3.new(0, 7.0, 0)
		D.camPath({p = {{0, fpos + Vector3.new(-8, 6.4, 13)}, {3, fpos + Vector3.new(-4.5, 7.2, 8)}}, l = {{0, fh}, {3, fh + Vector3.new(0, 0.5, 0)}}, f = {{0, 46}, {3, 38}}}, t, 0.06, D.ease)
	end
end
-- S25b: it turns its head to us
sh.S25b = function(k)
	local list, s, f, fpos, sp = countScene(k)
	local snap = k.snap or 0.3
	local glows = {}
	for _, d in ipairs(f:GetDescendants()) do if d.Name == "EyeGlint" then table.insert(glows, d); D.light(d, C(255, 20, 10), 4, 0) end end
	return function(t)
		animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "fear"})
		local u = D.out(D.seg(t, snap, snap + 0.12))
		D.put(f, fpos, 205, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {40 - 70 * u, -6 + 4 * u, 6 * u}})
		for _, g in ipairs(glows) do local l = g:FindFirstChild("DirLight"); if l then l.Brightness = 3 * u end; g.Size = Vector3.new(1, 1, 1) * (0.13 + 0.05 * u) end
		if u > 0.5 and D.shake < 0.01 and t < snap + 0.3 then D.shake = 0.7 end
		D.shake = D.shake * 0.9
		local fh = fpos + Vector3.new(0, 7.6, 0)
		local cam0 = fpos + Vector3.new(-3.4, 7.7, 5.6)
		D.camPath({p = {{0, cam0}, {snap, cam0 + Vector3.new(0.4, 0, -0.6)}, {snap + 0.2, cam0 + Vector3.new(0.9, 0, -1.6)}, {3, cam0 + Vector3.new(1.1, 0, -1.9)}}, l = {{0, fh}, {3, fh}}, f = {{0, 34}, {snap + 0.2, 28}, {3, 26}}}, t, 0.04)
	end
end
end
