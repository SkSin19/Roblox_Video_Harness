-- The Seventh Room · Part 2 "The Guest" — shot module (loads after ShotsA/B/C; uses their helpers lazily)
-- World: colour rooms i=1..7 at x = rx(i) = (i-1)*28, z = -1500, floor y = D.F. Black room = 7, clock at (176, *, -1510.95).
-- Yaw: D.put yaw faces direction (-sin yaw, 0, -cos yaw); 180 faces +z (toward the usual camera side).
-- Head yaw + = character's left.
return function(D)
local sh, C, rx = D.shots, D.C, D.rx
local V = Vector3.new
local rad, sin, cos, abs, max, min = math.rad, math.sin, math.cos, math.abs, math.max, math.min
local F = D.F

local function yawTo(a, b) local d = b - a; return math.deg(math.atan2(-d.X, -d.Z)) end
local function fwd(yaw) return V(-sin(rad(yaw)), 0, -cos(rad(yaw))) end
local function right(yaw) return V(cos(rad(yaw)), 0, -sin(rad(yaw))) end

local FIG_BASE = {ra = {4, 4, 6}, la = {4, 4, 6}, head = {0, -6, 0}}
local function fig() local f = D.cast("Figure"); D.scale(f, 1.4); return f end
local function figWalk(f, a, b, t, spd) return D.walker(f, a, b, t, spd or 1.9, 1.7, FIG_BASE, 0.35) end

-- ballroom layout (room 1)
local R1 = rx(1)
local FIG0 = V(R1 + 2, F, -1506)          -- where the guest stands in the hook
local PR0 = V(R1 - 3.5, F, -1494.5)       -- prince's spot facing the guest

local function crowd(i, n, base, opts)
	opts = opts or {}
	opts.base = base
	return D.crowdList(i, n, opts)
end
local function clearAround(list, p, r, push)
	for _, c in ipairs(list) do
		local d = c.pos - V(p.X, c.pos.Y, p.Z)
		if d.Magnitude < r then c.pos = c.pos + (d.Magnitude > 0.1 and d.Unit or V(1, 0, 0)) * (push or r) end
	end
end

local function goblet()
	local cup = D.prop("Cup", V(0.5, 0.6, 0.5), CFrame.new(), C(225, 175, 60), Enum.Material.Metal)
	local wine = D.prop("Wine", V(0.42, 0.08, 0.42), CFrame.new(), C(110, 0, 10), Enum.Material.Glass)
	local stem = D.prop("Stem", V(0.15, 0.5, 0.15), CFrame.new(), C(225, 175, 60), Enum.Material.Metal)
	local g = {}
	function g.at(base)
		cup.CFrame = base * CFrame.new(0, 0.35, 0); wine.CFrame = base * CFrame.new(0, 0.62, 0); stem.CFrame = base * CFrame.new(0, -0.15, 0)
	end
	function g.hand(hand) g.at(hand.CFrame * CFrame.new(0, -0.15, -0.35)) end
	function g.hide() for _, p in ipairs({cup, wine, stem}) do p.Transparency = 1 end end
	return g
end

-- ===================== S01: ECU of the still mask, dancers sweep past =====================
local function hookScene()
	D.roomSetup(1, false)
	local list = crowd(1, 12, 0, {dz = -2})
	clearAround(list, FIG0, 4, 4)
	local near = {}
	for q = 1, 3 do near[q] = D.getExtra(40 + q) end
	local f = fig()
	return list, near, f
end
sh.S01 = function(k)
	local list, near, f = hookScene()
	local fh = FIG0 + V(0, 7.75, 0)
	return function(t)
		D.animCrowd(list, t)
		for q, m in ipairs(near) do
			local x = ((t * 0.9 + q * 0.7) % 2.1 - 1.05) * 6
			D.put(m, FIG0 + V(x, 0, 2.2 + (q % 2) * 0.9), 180 + t * 150 + q * 80, (D.dance(t * 1.3 + q, q, 0)))
			D.face(m, "happy")
		end
		D.put(f, FIG0, 180, D.idle(t * 0.2, 3, FIG_BASE))
		D.camPath({p = {{0, fh + V(0.4, 0, 7.6)}, {3, fh + V(0.2, 0, 5.6)}}, l = {{0, fh}, {3, fh}}, f = {{0, 30}, {3, 24}}}, t, 0.08, D.smooth)
	end
end
-- S02: pull out and crane up: he is a statue in a spinning room
sh.S02 = function(k)
	local list, near, f = hookScene()
	local fh = FIG0 + V(0, 7.75, 0)
	local d = k.dur or 3.4
	return function(t)
		D.animCrowd(list, t)
		for q, m in ipairs(near) do
			local x = ((t * 0.9 + q * 0.7) % 2.1 - 1.05) * 7
			D.put(m, FIG0 + V(x, 0, 3 + (q % 2) * 1.2), 180 + t * 150 + q * 80, (D.dance(t * 1.3 + q, q, 0)))
		end
		D.put(f, FIG0, 180, D.idle(t * 0.2, 3, FIG_BASE))
		D.camPath({p = {{0, fh + V(0.2, 0, 5.6)}, {d, fh + V(2.5, 3.0, 16)}}, l = {{0, fh}, {d, FIG0 + V(0, 4.5, 0)}}, f = {{0, 30}, {d, 50}}}, t, 0.1, D.ease)
	end
end
-- S03: low angle — he towers; a guest walks past and has to look up
sh.S03 = function(k)
	D.roomSetup(1, false)
	local list = crowd(1, 10, 0, {dz = -3})
	clearAround(list, FIG0, 5, 5)
	local f = fig()
	local g = D.getExtra(44)
	local c = FIG0
	return function(t)
		D.animCrowd(list, t, {speed = 0.7})
		D.put(f, FIG0, 180, D.idle(t * 0.2, 3, FIG_BASE))
		D.walker(g, FIG0 + V(-5, 0, 2.6), FIG0 + V(6, 0, 2.6), t, 2.6, 1.15, {head = {45, -28, 0}})
		D.face(g, "nervous")
		local a = rad(-18 + t * 6)
		D.camPath({p = {{0, c + V(sin(a) * 8, 1.0, cos(a) * 8)}, {3, c + V(sin(a + 0.3) * 7.5, 1.1, cos(a + 0.3) * 7.5)}}, l = {{0, c + V(0, 6.2, 0)}, {3, c + V(0, 6.6, 0)}}, f = {{0, 55}, {3, 52}}}, t, 0.1)
	end
end
-- S04: tilt up the grave clothes, hem to chest
sh.S04 = function(k)
	D.roomSetup(1, false)
	D.look("ball", "Blue")
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.15
	local f = fig()
	local d = k.dur or 2.2
	return function(t)
		D.put(f, FIG0, 180, D.idle(t * 0.25, 3, FIG_BASE))
		D.camPath({p = {{0, FIG0 + V(1.0, 1.2, 7.5)}, {d, FIG0 + V(0.6, 6.0, 8.0)}}, l = {{0, FIG0 + V(0, 1.0, 0)}, {d, FIG0 + V(0, 6.8, 0)}}, f = {{0, 42}, {d, 40}}}, t, 0.08, D.ease)
	end
end
-- S05: CU push into the corpse mask, it turns a little toward us
sh.S05 = function(k)
	D.roomSetup(1, false)
	local f = fig()
	local fh = FIG0 + V(0, 7.75, 0)
	return function(t)
		local u = D.ease(D.seg(t, 0.3, 1.8))
		D.put(f, FIG0, 180, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {14 - 22 * u, -4, 0}})
		D.camPath({p = {{0, fh + V(2.2, 0.1, 8.0)}, {2.6, fh + V(1.2, 0, 5.8)}}, l = {{0, fh}, {2.6, fh}}, f = {{0, 32}, {2.6, 26}}}, t, 0.06, D.smooth)
	end
end
-- S06: ECU of the red spatter; one drop runs down the mask
sh.S06 = function(k)
	D.roomSetup(1, false)
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.35
	local f = fig()
	local spot
	for _, d in ipairs(f:GetChildren()) do if d.Name == "MaskBlood" and (not spot or d.Size.Y > spot.Size.Y) then spot = d end end
	local drip = D.prop("Drip", V(0.12, 0.12, 0.12), CFrame.new(), C(120, 0, 6), Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	local trail = D.prop("DripTrail", V(0.07, 0.05, 0.03), CFrame.new(), C(110, 0, 4), Enum.Material.SmoothPlastic)
	return function(t)
		D.put(f, FIG0, 180, {ra = {4, 4, 6}, la = {4, 4, 6}, head = {-8, -4, 0}})
		local head = f.Head
		local p0 = spot and spot.Position or (head.Position + head.CFrame.LookVector * 0.7)
		local nrm = head.CFrame.LookVector
		local down = D.out(D.seg(t, 0.2, 2.2)) * 0.9
		local dp = p0 - head.CFrame.UpVector * down + nrm * 0.03
		drip.CFrame = CFrame.new(dp)
		trail.Size = V(0.06, max(0.05, down), 0.03)
		trail.CFrame = CFrame.lookAt(p0 - head.CFrame.UpVector * down / 2 + nrm * 0.02, p0 - head.CFrame.UpVector * down / 2 + nrm)
		local cam0 = p0 + nrm * 4.2 + head.CFrame.RightVector * 0.6 + V(0, 0.1, 0)
		D.camPath({p = {{0, cam0}, {2.4, cam0 + (p0 - cam0) * 0.25}}, l = {{0, p0 - V(0, 0.15, 0)}, {2.4, p0 - V(0, 0.4, 0)}}, f = {{0, 30}, {2.4, 26}}}, t, 0.04)
	end
end
-- S07: the music dies — everyone stops mid-step
sh.S07 = function(k)
	D.roomSetup(1, false)
	local list = crowd(1, 16, 0, {dz = -2})
	clearAround(list, FIG0, 4, 4)
	local f = fig()
	return function(t)
		D.animCrowd(list, t, {freeze = 0.12, look = true, lookYaw = 0})
		D.put(f, FIG0, 180, D.idle(t * 0.2, 3, FIG_BASE))
		D.camPath({p = {{0, V(R1 - 7, 9.5, -1486.6)}, {2.5, V(R1 - 6.5, 9.2, -1487.6)}}, l = {{0, FIG0 + V(-2, 3.5, 0)}, {2.5, FIG0 + V(-1.5, 3.8, 0)}}, f = {{0, 56}, {2.5, 52}}}, t, 0.04, D.smooth)
	end
end
-- S07L: same wide, but the dancers keep going (the band has seen him) and freeze 1.35 s before the end, on "died"
sh.S07L = function(k)
	D.roomSetup(1, false)
	local list = crowd(1, 16, 0, {dz = -2})
	clearAround(list, FIG0, 4, 4)
	local f = fig()
	local fz = max(0.12, (k.dur or 3) - 1.35)
	local d = k.dur or 3
	return function(t)
		D.animCrowd(list, t, {freeze = fz, look = true, lookYaw = 0})
		D.put(f, FIG0, 180, D.idle(t * 0.2, 3, FIG_BASE))
		D.camPath({p = {{0, V(R1 - 7, 9.5, -1486.6)}, {d, V(R1 - 6, 9.0, -1488.2)}}, l = {{0, FIG0 + V(-2, 3.5, 0)}, {d, FIG0 + V(-1.5, 3.9, 0)}}, f = {{0, 56}, {d, 50}}}, t, 0.04, D.smooth)
	end
end
-- S08 / S08b: a guest's goblet slips, falls and shatters
local GG = V(R1 - 6, F, -1498)
local function dropScene(k, tDrop)
	D.roomSetup(1, false)
	local list = crowd(1, 10, 0, {dz = -4})
	clearAround(list, GG, 3, 3)
	local g = D.cast("G3"); D.scale(g, 1)
	local gob = goblet()
	local st = {fall = false, y = 0, v = 0, spin = 0, hit = false, base = nil}
	local shards = {}
	local function shatter(pos)
		local rng = Random.new(3)
		for i = 1, 14 do
			local s = D.prop("Shard", V(rng:NextNumber(0.08, 0.2), 0.03, rng:NextNumber(0.08, 0.25)), CFrame.new(pos), C(235, 200, 120), Enum.Material.Glass)
			s.Transparency = 0.2
			local a = rng:NextNumber(0, math.pi * 2)
			table.insert(shards, {p = s, pos = pos, vel = V(cos(a) * rng:NextNumber(3, 8), rng:NextNumber(2, 6), sin(a) * rng:NextNumber(3, 8)), rot = rng:NextNumber(-12, 12)})
		end
		D.spurt(pos + V(0, 0.1, 0), V(0, 1, 0), 18, 7, 0.9, 0.12)
		D.splat(pos + V(0.2, 0.02, 0.1), 0.6, C(90, 0, 8))
		gob.hide()
	end
	return g, gob, st, shards, shatter, list
end
local function dropUpdate(g, gob, st, shards, shatter, list, t, dt, tDrop)
	D.animCrowd(list, t + 2, {freeze = 0, look = true})
	local release = t >= tDrop
	D.put(g, GG, 160, D.idle(t, 2, {ra = {75 - (release and 20 or 0), 10, 55}, head = {0, 14, 0}}))
	D.face(g, release and "shock" or "fear")
	if not st.fall then
		local base = g.RightHand.CFrame * CFrame.new(0, -0.15, -0.35)
		if release then st.fall = true; st.base = base; st.y = 0; st.v = 0 else gob.at(base) end
	end
	if st.fall and not st.hit then
		st.v = st.v - 50 * dt
		st.y = st.y + st.v * dt
		st.spin = st.spin + dt * 7
		local p = st.base.Position + V(0, st.y, 0)
		gob.at(CFrame.new(p) * CFrame.Angles(st.spin, 0, st.spin * 0.6))
		if p.Y <= F + 0.15 then st.hit = true; shatter(V(p.X, F + 0.05, p.Z)); D.shake = 0.35 end
	end
	for _, s in ipairs(shards) do
		if s.pos.Y > F + 0.03 then
			s.vel = s.vel + V(0, -50, 0) * dt
			s.pos = s.pos + s.vel * dt
			if s.pos.Y < F + 0.03 then s.pos = V(s.pos.X, F + 0.03, s.pos.Z) end
			s.p.CFrame = CFrame.new(s.pos) * CFrame.Angles(t * s.rot, t * s.rot * 0.5, 0)
		end
	end
	D.shake = D.shake * 0.9
end
sh.S08 = function(k)
	local g, gob, st, shards, shatter, list = dropScene(k, 0.55)
	return function(t, dt)
		dropUpdate(g, gob, st, shards, shatter, list, t, dt or 1 / 60, 0.55)
		local hp = (st.fall and st.base and st.base.Position or g.RightHand.Position)
		local follow = st.fall and (st.base.Position + V(0, st.y, 0)) or hp
		D.camPath({p = {{0, hp + V(2.0, 0.6, 2.4)}, {1.6, hp + V(1.8, -0.6, 2.4)}}, l = {{0, hp}, {1.6, follow:Lerp(hp, 0.3)}}, f = {{0, 40}, {1.6, 44}}}, t, 0.1)
	end
end
sh.S08b = function(k)
	local g, gob, st, shards, shatter, list = dropScene(k, 0)
	-- start the fall from just above the floor so it hits early in the shot
	return function(t, dt)
		if not st.fall then
			D.put(g, GG, 160, {ra = {55, 10, 55}})
			st.fall = true; st.base = g.RightHand.CFrame * CFrame.new(0, -0.15, -0.35); st.y = -2.6; st.v = -9
		end
		dropUpdate(g, gob, st, shards, shatter, list, t, dt or 1 / 60, 0)
		local fp = V(st.base.Position.X, F, st.base.Position.Z)
		D.camPath({p = {{0, fp + V(2.4, 0.55, 2.2)}, {1.4, fp + V(2.0, 0.65, 1.9)}}, l = {{0, fp + V(0, 0.3, 0)}, {1.4, fp + V(0, 0.25, 0)}}, f = {{0, 44}, {1.4, 40}}}, t, 0.12)
	end
end
-- S09: one by one, the guests turn toward him, and understand
sh.S09 = function(k)
	D.roomSetup(1, false)
	local gs = {}
	for q = 1, 4 do gs[q] = {m = D.getExtra(44 + q), pos = V(R1 - 6 + q * 2.8, F, -1497 + (q % 2) * 0.8)} end
	local back = crowd(1, 8, 0, {dz = -6})
	return function(t)
		D.animCrowd(back, t + 2, {freeze = 0, look = true})
		for q, g in ipairs(gs) do
			local u = D.ease(D.seg(t, 0.25 + q * 0.42, 0.65 + q * 0.42))
			D.put(g.m, g.pos, 150 + 40 * u, D.idle(t, q, {head = {70 * (1 - u), 4 * u, 0}, lean = -6 * u, ra = {30 * u, 10, 70 * u}}))
			local fc = u > 0.5 and "fear" or "happy"
			if g.face ~= fc then D.face(g.m, fc); g.face = fc end
		end
		D.camPath({p = {{0, V(R1 - 3, 5.0, -1490)}, {3, V(R1 + 4, 5.0, -1490.5)}}, l = {{0, V(R1 - 2.5, 4.6, -1497)}, {3, V(R1 + 4.5, 4.6, -1497)}}, f = {{0, 40}, {3, 40}}}, t, 0.1)
	end
end
-- S10 / S10b: the prince — pale, then purple with rage
local function princeScene()
	D.roomSetup(1, false)
	local p = D.cast("Prince")
	local yaw = yawTo(PR0, FIG0)
	local gob = goblet()
	local back = crowd(1, 6, 0, {dz = -8, dx = -6})
	return p, yaw, gob, back
end
local function faceCam(pos, yaw, dist, h, side) return pos + fwd(yaw) * dist + right(yaw) * (side or 0) + V(0, h, 0) end
sh.S10 = function(k)
	local p, yaw, gob, back = princeScene()
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.2
	return function(t)
		D.animCrowd(back, t + 2, {freeze = 0, look = true})
		local u = D.ease(D.seg(t, 0.4, 0.9))
		D.put(p, PR0, yaw, {ra = {150 - 40 * u, 10, 10}, la = {30, 20, 30}, head = {0, -8 + 10 * u, 0}, lean = -4 + 6 * u})
		D.face(p, u > 0.4 and "shock" or "smug")
		gob.hand(p.RightHand)
		local hpos = PR0 + V(0, 5.3, 0)
		D.camPath({p = {{0, faceCam(PR0, yaw, 3.4, 5.4, 1.0)}, {2, faceCam(PR0, yaw, 2.5, 5.4, 0.7)}}, l = {{0, hpos}, {2, hpos}}, f = {{0, 32}, {2, 27}}}, t, 0.08, D.smooth)
	end
end
sh.S10b = function(k)
	local p, yaw, gob, back = princeScene()
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation - 0.2
	local cc = game.Lighting:FindFirstChild("DirCC")
	local st = {fall = false}
	return function(t, dt)
		D.animCrowd(back, t + 2, {freeze = 0, look = true})
		local tr = sin(t * 38) * 2.5
		D.put(p, PR0, yaw, {ra = {100, 10, 10 + tr}, la = {35, 20, 40 - tr}, head = {tr * 0.6, 4, 0}, lean = 4})
		D.face(p, "angry")
		if not st.fall then gob.hand(p.RightHand) end
		if t > 0.7 and not st.fall then st.fall = true; gob.hide() end
		if cc then cc.TintColor = C(255, 205, 200):Lerp(C(255, 170, 170), D.seg(t, 0, 1.4)) end
		local hpos = PR0 + V(0, 5.3, 0)
		D.camPath({p = {{0, faceCam(PR0, yaw, 4.2, 5.4, -0.7)}, {1.8, faceCam(PR0, yaw, 3.6, 5.35, -0.6)}}, l = {{0, hpos}, {1.8, hpos}}, f = {{0, 34}, {1.8, 31}}, r = {{0, 6}, {1.8, 8}}}, t, 0.4)
	end
end
-- S11: "Who dares?" — arm snaps out, pointing at the guest (low angle)
sh.S11 = function(k)
	local p, yaw, gob, back = princeScene()
	local f = fig()
	local snap = k.snap or 0.2
	local hit = false
	return function(t)
		D.animCrowd(back, t + 2, {freeze = 0, look = true})
		D.put(f, FIG0, yawTo(FIG0, PR0), D.idle(t * 0.2, 3, FIG_BASE))
		local u = D.out(D.seg(t, snap, snap + 0.14))
		D.put(p, PR0, yaw, {ra = {35 + 55 * u, 5, 40 * (1 - u)}, la = {20, 15, 30}, head = {0, -3, 0}, lean = 6 * u})
		D.face(p, "angry")
		if u > 0.6 and not hit then hit = true; D.shake = 0.6 end
		D.shake = D.shake * 0.9
		local hpos = PR0 + V(0, 4.9, 0)
		D.camPath({p = {{0, faceCam(PR0, yaw, 4.2, 2.3, 1.8)}, {1.8, faceCam(PR0, yaw, 3.8, 2.4, 1.6)}}, l = {{0, hpos}, {1.8, hpos}}, f = {{0, 44}, {1.8, 40}}}, t, 0.12)
	end
end
-- S12: "Grab him!" — two guards step up, then falter
sh.S12 = function(k)
	local p, yaw, gob, back = princeScene()
	local g1, g2 = D.cast("G1"), D.cast("G2")
	local r = right(yaw)
	local a1, a2 = PR0 + r * 2.4 + fwd(yaw) * 0.6, PR0 - r * 2.4 + fwd(yaw) * 0.6
	return function(t)
		D.animCrowd(back, t + 2, {freeze = 0, look = true})
		local w = sin(t * 9)
		D.put(p, PR0, yaw, {ra = {95 + 25 * w, 20 + 30 * w, 20}, la = {60, -10, 40}, head = {-25, 0, 0}, lean = 5})
		D.face(p, "angry")
		local step = D.ease(D.seg(t, 0.4, 1.0)) - 0.6 * D.ease(D.seg(t, 1.3, 2.0))
		for q, gd in ipairs({{g1, a1, 1}, {g2, a2, -1}}) do
			local pos = gd[2] + fwd(yaw) * 1.8 * step
			D.put(gd[1], pos, yaw, D.idle(t, q, {head = {gd[3] * 10, -2, 0}, lean = -8 * D.seg(t, 1.2, 1.8), ra = {40, 10, 60}, la = {40, 10, 60}}))
			D.face(gd[1], t > 1.1 and "fear" or "nervous")
		end
		local mid = PR0 + fwd(yaw) * 1.0 + V(0, 4.4, 0)
		D.camPath({p = {{0, faceCam(PR0, yaw, 8.5, 5.0, 2.5)}, {2.4, faceCam(PR0, yaw, 7.2, 5.0, 2.0)}}, l = {{0, mid}, {2.4, mid}}, f = {{0, 50}, {2.4, 46}}}, t, 0.15)
	end
end
-- S13 / S13b: a thousand people — nobody moves
local function frozenScene()
	D.roomSetup(1, false)
	local list = crowd(1, 16, 0, {dz = -1})
	clearAround(list, FIG0, 3.5, 3.5)
	local list2 = crowd(2, 10, 20, {dx = -26})   -- spill into the archway side for a bigger crowd
	local f = fig()
	local p = D.cast("Prince")
	D.fog(V(R1, 1, -1500), V(30, 2, 30), C(80, 70, 90), 6, 0.12)
	return list, list2, f, p
end
sh.S13 = function(k)
	local list, list2, f, p = frozenScene()
	return function(t)
		D.animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "fear"})
		D.animCrowd(list2, 3, {freeze = 0, look = true, frozenFace = "fear"})
		D.put(f, FIG0, 180, FIG_BASE)
		D.put(p, PR0, yawTo(PR0, FIG0), {ra = {90, 5, 0}, la = {20, 15, 30}})
		D.camPath({p = {{0, V(R1 - 1, 17, -1486.6)}, {2.2, V(R1 - 1, 14.5, -1487.4)}}, l = {{0, V(R1, 0, -1501)}, {2.2, V(R1 + 0.5, 0.5, -1502)}}, f = {{0, 60}, {2.2, 58}}}, t, 0.04, D.smooth)
	end
end
sh.S13b = function(k)
	local list, list2, f, p = frozenScene()
	return function(t)
		D.animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "fear"})
		D.animCrowd(list2, 3, {freeze = 0, look = true, frozenFace = "fear"})
		D.put(f, FIG0, 180, FIG_BASE)
		D.put(p, PR0, yawTo(PR0, FIG0), {ra = {90, 5, 0}, la = {20, 15, 30}})
		D.camPath({p = {{0, V(R1 + 1, 8.5, -1489)}, {2, V(R1 + 1.2, 7.8, -1491)}}, l = {{0, FIG0 + V(-1, 3.6, 0)}, {2, FIG0 + V(-1, 4.0, 0)}}, f = {{0, 50}, {2, 42}}}, t, 0.03, D.smooth)
	end
end
-- S14: the stranger starts walking — slow, heavy steps (tracking)
sh.S14 = function(k)
	local list, list2, f, p = frozenScene()
	local a, b = FIG0 + V(0, 0, 3), FIG0 + V(14, 0, 9)
	return function(t)
		D.animCrowd(list, 3, {freeze = 0, look = true, frozenFace = "fear"})
		local pos = figWalk(f, a, b, t, 1.7)
		local d = (b - a).Unit
		local side = V(-d.Z, 0, d.X)
		D.camPath({p = {{0, pos + d * 9 + side * 3 + V(0, 7.5, 0)}, {3, pos + d * 9 + side * 3 + V(0, 7.5, 0)}}, l = {{0, pos + V(0, 5.6, 0)}, {3, pos + V(0, 5.6, 0)}}, f = {{0, 44}, {3, 42}}}, t, 0.1)
	end
end
-- S15: over the prince's shoulder — the stranger passes close enough to touch
sh.S15 = function(k)
	D.roomSetup(1, false)
	local back = crowd(1, 8, 0, {dz = -8})
	local f = fig()
	local p = D.cast("Prince")
	local P1 = V(R1 + 4, F, -1496)
	local a, b = V(R1 - 4, F, -1498), V(R1 + 13, F, -1498)
	return function(t)
		D.animCrowd(back, 3, {freeze = 0, look = true, frozenFace = "fear"})
		local pos = figWalk(f, a, b, t + 0.6, 1.9)
		local dx = pos.X - P1.X
		local near = math.clamp(1 - abs(dx) / 4, 0, 1)
		local hy = math.clamp(-dx * 14, -55, 55)
		D.put(p, P1, 0, {ra = {10, 15, 30 + 20 * near}, la = {10, 15, 30 + 20 * near}, head = {hy, 8 * near, sin(t * 30) * 2 * near}, lean = -10 * near, side = 4 * near})
		D.face(p, "fear")
		local sp = P1 + V(1.6, 6.2, 4.6)
		D.camPath({p = {{0, sp}, {3, sp + V(0.6, 0, 0.2)}}, l = {{0, pos:Lerp(P1, 0.4) + V(0, 4.6, 0)}, {3, pos:Lerp(P1, 0.4) + V(0, 4.6, 0)}}, f = {{0, 50}, {3, 48}}}, t, 0.2)
	end
end
-- S16_i / S19_i: he walks room to room; guests shrink back against the walls
local function walkRoom(i, camf, crowdBase)
	return function(k)
		D.roomSetup(i, false)
		local f = fig()
		local gs = {}
		for q = 1, 6 do
			local zz = (q % 2 == 0) and -1507.5 or -1492.5
			gs[q] = {m = D.getExtra(crowdBase + q), pos = V(rx(i) - 9 + q * 3, F, zz), yaw = zz < -1500 and 180 or 0}
		end
		local a, b = V(rx(i) - 9, F, -1500), V(rx(i) + 12, F, -1500)
		local d = k.dur or 1.0
		return function(t)
			for q, g in ipairs(gs) do
				D.put(g.m, g.pos, g.yaw, D.idle(t, q, {head = {0, 18, 0}, lean = -6, ra = {25, 20, 60}, la = {25, 20, 60}}))
				if not g.f then D.face(g.m, "fear"); g.f = true end
			end
			local pos = figWalk(f, a, b, t + (k.start or 3.5), 1.9)
			D.camPath(camf(rx(i), pos, t, d), t, 0.12)
		end
	end
end
local RC = {
	function(x, pos, t, d) return {p = {{0, V(x - 4, 9.5, -1488)}, {d, V(x + 1, 9.5, -1488)}}, l = {{0, pos + V(0, 4.8, 0)}, {d, pos + V(0, 4.8, 0)}}, f = {{0, 50}, {d, 48}}} end,
	function(x, pos, t, d) return {p = {{0, pos + V(6, 1.2, 6)}, {d, pos + V(5, 1.3, 5.5)}}, l = {{0, pos + V(0, 6, 0)}, {d, pos + V(0, 6, 0)}}, f = {{0, 52}, {d, 50}}, r = {{0, -8}, {d, -5}}} end,
	function(x, pos, t, d) return {p = {{0, V(x + 9, 13, -1490)}, {d, V(x + 8, 12.5, -1491)}}, l = {{0, pos + V(0, 2, 0)}, {d, pos + V(0, 2, 0)}}, f = {{0, 50}, {d, 48}}} end,
	function(x, pos, t, d) return {p = {{0, pos + V(7, 5.5, 2)}, {d, pos + V(6.5, 5.5, 3)}}, l = {{0, pos + V(0, 5, 0)}, {d, pos + V(0, 5, 0)}}, f = {{0, 46}, {d, 44}}} end,
	function(x, pos, t, d) return {p = {{0, V(x + 2, 10.5, -1487)}, {d, V(x + 2, 10.2, -1488)}}, l = {{0, pos + V(0, 5, 0)}, {d, pos + V(0, 5, 0)}}, f = {{0, 48}, {d, 44}}} end,
	function(x, pos, t, d) return {p = {{0, pos + V(-6, 6.5, 6)}, {d, pos + V(-5, 6, 6.5)}}, l = {{0, pos + V(0, 5, 0)}, {d, pos + V(0, 5, 0)}}, f = {{0, 48}, {d, 46}}, r = {{0, 8}, {d, 5}}} end,
}
for i = 1, 3 do sh["S16_" .. i] = walkRoom(i, RC[i], 50 + i * 6) end
for i = 4, 6 do sh["S19_" .. i] = walkRoom(i, RC[i], 50 + i * 6) end
-- S17: green room — each candle dies as he passes
sh.S17 = function(k)
	D.roomSetup(3, false)
	local f = fig()
	local x0 = rx(3)
	local cands = {}
	for q = 1, 4 do
		local cx = x0 - 4.6 + q * 1.8
		local base = V(cx, F, -1503.2)
		D.prop("CandleStand", V(0.3, 3.4, 0.3), CFrame.new(base + V(0, 1.7, 0)), C(150, 115, 50), Enum.Material.Metal)
		D.prop("Candle", V(0.3, 0.8, 0.3), CFrame.new(base + V(0, 3.8, 0)), C(240, 232, 205), Enum.Material.SmoothPlastic)
		local wick = D.prop("Wick", V(0.14, 0.22, 0.14), CFrame.new(base + V(0, 4.32, 0)), C(255, 200, 120), Enum.Material.Neon)
		local e = D.flame(wick, 0.45)
		local L = D.light(wick, C(255, 180, 110), 10, 2.4)
		local entry = {l = L, b = 2.4, seed = q * 9, p = wick}
		table.insert(D.flames, entry)
		local smoke = D.emitter(wick, {Texture = D.TEX.smoke, Color = D.CS(C(170, 170, 170)), Size = D.NS({D.NSK(0, 0.2), D.NSK(1, 1.4)}),
			Transparency = D.NS({D.NSK(0, 0.4), D.NSK(1, 1)}), Lifetime = NumberRange.new(1.2, 2), Rate = 0, Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(10, 10)})
		cands[q] = {x = cx, wick = wick, e = e, L = L, entry = entry, smoke = smoke, out = false}
	end
	local a, b = V(x0 - 6, F, -1500.5), V(x0 + 12, F, -1500.5)
	local exp0 = game.Lighting.ExposureCompensation
	local nOut = 0
	return function(t)
		local pos = figWalk(f, a, b, t + 0.8, 2.4)
		for _, c in ipairs(cands) do
			if not c.out and pos.X > c.x - 0.3 then
				c.out = true; nOut += 1
				c.entry.b = 0; c.L.Enabled = false
				if c.e then c.e.Enabled = false end
				c.wick.Color = C(30, 25, 20); c.wick.Material = Enum.Material.SmoothPlastic
				c.smoke:Emit(10)
			end
		end
		game.Lighting.ExposureCompensation = exp0 - 0.12 * nOut
		D.camPath({p = {{0, V(x0 + 6, 5.5, -1492)}, {3, V(x0 + 10, 5.5, -1492.5)}}, l = {{0, pos + V(0, 4.6, -1.5)}, {3, pos + V(0, 4.6, -1.5)}}, f = {{0, 50}, {3, 48}}}, t, 0.1)
	end
end
-- S18 / S18b: orange room — his robe brushes a guest; she starts to cough blood
local G5P = V(rx(4) + 1, F, -1502.2)
sh.S18 = function(k)
	D.roomSetup(4, false)
	local f = fig()
	local g = D.cast("G5"); D.scale(g, 1)
	local a, b = V(rx(4) - 8, F, -1500.2), V(rx(4) + 10, F, -1500.2)
	return function(t)
		local pos = figWalk(f, a, b, t + 0.5, 1.9)
		local dx = pos.X - G5P.X
		local near = math.clamp(1 - abs(dx) / 3.5, 0, 1)
		D.put(g, G5P, 180, D.idle(t, 5, {head = {math.clamp(dx * 12, -50, 50), 10 * near, 0}, lean = -14 * near, ra = {70 * near + 20, 25, 80}, la = {50 * near + 20, 25, 80}}))
		D.face(g, "fear")
		D.camPath({p = {{0, G5P + V(4.2, 5, 6.2)}, {2.6, G5P + V(3.2, 4.8, 5.2)}}, l = {{0, G5P + V(-0.5, 4.3, 0)}, {2.6, G5P + V(0, 4.3, 0)}}, f = {{0, 44}, {2.6, 40}}}, t, 0.12)
	end
end
sh.S18b = function(k)
	D.roomSetup(4, false)
	local g = D.cast("G5"); D.scale(g, 1)
	local coughs = {0.15, 0.6, 1.05, 1.4}
	local done = {}
	return function(t)
		local c = 0
		for i, ct in ipairs(coughs) do
			local u = t - ct
			if u > 0 and u < 0.35 then c = max(c, sin(u / 0.35 * math.pi)) end
			if u > 0.05 and not done[i] then
				done[i] = true
				local hd = g.Head
				local mouth = hd.Position + hd.CFrame.LookVector * 0.6 - V(0, 0.25, 0)
				D.spurt(mouth, hd.CFrame.LookVector + V(0, -0.6, 0), 10 + i * 2, 5, 0.35, 0.1)
				D.shake = 0.25
			end
		end
		D.shake = D.shake * 0.88
		D.floorY = F
		D.put(g, G5P, 180, {lean = 18 + 22 * c, head = {0, 15 + 12 * c, 0}, ra = {115, -25, 120}, la = {60, 10, 70}, rl = {10, 15, 0}, ll = {0, 10, 0}})
		D.face(g, c > 0.3 and "pain" or "fear")
		local hp = g.Head.Position
		D.camPath({p = {{0, hp + V(1.6, -0.4, 3.3)}, {1.8, hp + V(1.2, -0.5, 2.8)}}, l = {{0, hp + V(0, -0.6, 0)}, {1.8, hp + V(0, -0.7, 0)}}, f = {{0, 40}, {1.8, 38}}}, t, 0.5)
	end
end
-- S19b: close on the mask, walking — he never hurries
sh.S19b = function(k)
	D.roomSetup(6, false)
	local f = fig()
	local a, b = V(rx(6) - 8, F, -1500), V(rx(6) + 10, F, -1500)
	return function(t)
		local pos = figWalk(f, a, b, t + 1, 1.7)
		local fh = pos + V(0, 7.75, 0)
		D.camPath({p = {{0, fh + V(4.6, -0.6, 5.4)}, {2, fh + V(4.6, -0.6, 5.4)}}, l = {{0, fh}, {2, fh}}, f = {{0, 32}, {2, 30}}}, t, 0.06)
	end
end
-- S19c: violet room — guests pressed to the walls, eyes on the floor
sh.S19c = function(k)
	D.roomSetup(6, false)
	local gs = {}
	for q = 1, 8 do gs[q] = {m = D.getExtra(90 + q), pos = V(rx(6) - 10 + q * 2.4, F, -1508 + (q % 2) * 0.5)} end
	return function(t)
		for q, g in ipairs(gs) do
			D.put(g.m, g.pos, 180, D.idle(t, q, {head = {0, 26, 0}, lean = 4, ra = {10, 5, 20}, la = {10, 5, 20}}))
			if not g.f then D.face(g.m, "fear"); g.f = true end
		end
		D.camPath({p = {{0, V(rx(6) - 7, 4.8, -1499)}, {2.4, V(rx(6) + 3, 4.6, -1499.5)}}, l = {{0, V(rx(6) - 5, 4.0, -1508)}, {2.4, V(rx(6) + 5, 4.0, -1508)}}, f = {{0, 46}, {2.4, 46}}}, t, 0.08)
	end
end
-- ===================== the black room =====================
local ARCHX = rx(7) - 13.5
local CLK = V(176, F, -1510.95)
local FIGC = V(172.4, F, -1508.8)          -- where he stops, beside the clock
local SVP = V(179.4, F - 1.05, -1509.6)    -- servant kneeling behind the clock's east side
local KNEEL = {rl = {85, 85, 0}, ll = {-5, 95, 0}, lean = 6}
local function blackScene()
	D.blackSetup()
	D.lightFlames(workspace.RoomSet.Rooms["6_Violet"], C(255, 185, 120), 14, 1.2)
end
-- S20: he steps through the doorway into the red light
sh.S20 = function(k)
	blackScene()
	local f = fig()
	local a, b = V(ARCHX - 6, F, -1500.5), V(ARCHX + 6, F, -1500.5)
	return function(t)
		D.clock(0, 300, D.pend(t))
		local pos = figWalk(f, a, b, t, 2.3)
		D.camPath({p = {{0, V(rx(7) + 6, 4.6, -1497)}, {2.4, V(rx(7) + 4.5, 4.8, -1497.5)}}, l = {{0, V(ARCHX, 5.5, -1500.5)}, {2.4, pos + V(0, 5.5, 0)}}, f = {{0, 48}, {2.4, 44}}}, t, 0.1)
	end
end
-- S20b / S22 / S23: the servant behind the clock
local function servantPose(s, t, o)
	o = o or {}
	local base = {rl = KNEEL.rl, ll = KNEEL.ll, lean = 10, head = {o.hy or 35, o.hp or 0, 0}, ra = o.ra or {40, 20, 90}, la = o.la or {60, 10, 80}}
	D.put(s, SVP, 135, D.idle(t * 0.6, 7, base))
end
local function eyeCam(s, dist, side)
	local hd = s.Head
	local eye = hd.Position + hd.CFrame.LookVector * 0.55 + hd.CFrame.RightVector * 0.18 + V(0, 0.12, 0)
	return hd.Position + hd.CFrame.LookVector * dist + hd.CFrame.RightVector * (side or 0.3) + V(0, 0.1, 0), eye
end
sh.S20b = function(k)
	blackScene()
	local s = D.cast("Servant")
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation + 0.3
	return function(t)
		D.clock(0, 300, D.pend(t))
		servantPose(s, t, {hy = 30 + 8 * D.ease(D.seg(t, 0.2, 0.7))})
		D.face(s, "fear")
		local cp, eye = eyeCam(s, 3.0, 0.4)
		D.camPath({p = {{0, cp}, {1.4, cp + (eye - cp) * 0.2}}, l = {{0, eye}, {1.4, eye}}, f = {{0, 34}, {1.4, 30}}}, t, 0.08)
	end
end
-- S20c: he stops beside the clock and is still; the pendulum keeps swinging
sh.S20c = function(k)
	blackScene()
	local f = fig()
	local a = V(rx(7) - 4, F, -1502)
	return function(t)
		D.clock(0, 300, D.pend(t))
		local pos, moving = figWalk(f, a, FIGC, t + 1.2, 2.0)
		if not moving then
			local u = D.ease(D.seg(t, 1.3, 2.2))
			D.put(f, FIGC, D.lerp(yawTo(a, FIGC), 180, u), FIG_BASE)
		end
		D.camPath({p = {{0, V(170, 5.6, -1497)}, {2.6, V(171.2, 5.8, -1499.5)}}, l = {{0, V(174, 6.5, -1509.5)}, {2.6, V(174, 7, -1509.5)}}, f = {{0, 46}, {2.6, 40}}}, t, 0.06, D.smooth)
	end
end
-- S21: the prince draws a dagger (violet room, by the black doorway)
local PRD = V(ARCHX - 5, F, -1500.5)
local function dagger()
	local blade = D.prop("Blade", V(0.08, 0.16, 1.3), CFrame.new(), C(205, 210, 220), Enum.Material.Metal)
	blade.Reflectance = 0.35
	local guard = D.prop("Guard", V(0.5, 0.1, 0.1), CFrame.new(), C(200, 160, 60), Enum.Material.Metal)
	local grip = D.prop("Grip", V(0.14, 0.14, 0.45), CFrame.new(), C(60, 30, 20), Enum.Material.Wood)
	return function(hand, ang)
		local h = hand.CFrame * CFrame.new(0, -0.25, 0) * CFrame.Angles(rad(ang or -90), 0, 0)
		grip.CFrame = h; guard.CFrame = h * CFrame.new(0, 0, -0.27); blade.CFrame = h * CFrame.new(0, 0, -0.95)
		return blade
	end
end
sh.S21 = function(k)
	blackScene()
	D.look("ball", "Violet")
	local p = D.cast("Prince")
	local dg = dagger()
	local sp = D.sparks(D.anchorAt(PRD + V(0, 5, 0)), C(255, 255, 255))
	local glint = false
	return function(t)
		D.clock(0, 300, D.pend(t))
		local u = D.ease(D.seg(t, 0.15, 0.6))
		D.put(p, PRD, -90, {ra = {-15 + 100 * u, 10 + 10 * (1 - u), 60 * (1 - u) + 10}, la = {20, 15, 30}, head = {-10 + 10 * u, 6 - 10 * u, 0}, lean = 4})
		D.face(p, "angry")
		local blade = dg(p.RightHand, -90 + 80 * (1 - u))
		if u > 0.95 and not glint then glint = true; sp.Parent.CFrame = blade.CFrame * CFrame.new(0, 0, -0.5); sp:Emit(6) end
		local hp = p.RightHand.Position
		D.setDOF(5, 0.4, 0.6, 3)
		D.camPath({p = {{0, hp + V(-1.6, 0.6, 3.0)}, {1.8, hp + V(-1.2, 0.8, 2.4)}}, l = {{0, hp + V(0.4, 0.2, 0)}, {1.8, hp + V(0.6, 0.4, 0)}}, f = {{0, 40}, {1.8, 36}}}, t, 0.1)
	end
end
-- S21b: he follows the guest into the red light (from behind)
sh.S21b = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	return function(t)
		D.clock(0, 300, D.pend(t))
		D.put(f, FIGC, 180, FIG_BASE)
		local pos = D.walker(p, PRD, PRD + V(10, 0, 0), t, 2.4, 1.15, {ra = {75, 10, 20}})
		D.face(p, "angry")
		dg(p.RightHand, -10)
		D.camPath({p = {{0, pos + V(-4.5, 5.6, 1.6)}, {2, pos + V(-4.5, 5.6, 1.6)}}, l = {{0, pos + V(2, 4.8, -0.5)}, {2, pos + V(2, 4.8, -0.5)}}, f = {{0, 48}, {2, 48}}}, t, 0.15)
	end
end
-- S21c: extreme wide — the prince small in the doorway, death by the clock. Alone.
sh.S21c = function(k)
	blackScene()
	local p = D.cast("Prince")
	local f = fig()
	local dg = dagger()
	return function(t)
		D.clock(0, 300, D.pend(t))
		D.put(f, FIGC, 180, FIG_BASE)
		D.put(p, V(ARCHX + 1.5, F, -1500.5), yawTo(V(ARCHX + 1.5, F, -1500.5), FIGC), D.idle(t, 2, {ra = {70, 10, 20}}))
		dg(p.RightHand, -10)
		D.camPath({p = {{0, V(rx(7) + 10, 10, -1488)}, {1.8, V(rx(7) + 9.6, 10, -1488.5)}}, l = {{0, V(rx(7) - 3, 3.5, -1504)}, {1.8, V(rx(7) - 3, 3.5, -1504)}}, f = {{0, 60}, {1.8, 58}}}, t, 0.03)
	end
end
-- S22: the servant crouched behind the clock, hands over his mouth
sh.S22 = function(k)
	blackScene()
	local s = D.cast("Servant")
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation + 0.3
	return function(t)
		D.clock(0, 300, D.pend(t))
		servantPose(s, t, {hy = 10, hp = 6, ra = {125, -30, 135}, la = {120, -25, 130}})
		D.face(s, "fear")
		local hp = s.Head.Position
		local cp = hp + s.Head.CFrame.LookVector * 3.2 + s.Head.CFrame.RightVector * 1.0 + V(0, -0.4, 0)
		D.camPath({p = {{0, cp}, {2.2, cp + V(0, 0.1, 0)}}, l = {{0, hp - V(0, 0.6, 0)}, {2.2, hp - V(0, 0.5, 0)}}, f = {{0, 44}, {2.2, 40}}}, t, 0.3)
	end
end
-- S23: his eye goes wide — "I saw everything."
sh.S23 = function(k)
	blackScene()
	local s = D.cast("Servant")
	game.Lighting.ExposureCompensation = game.Lighting.ExposureCompensation + 0.3
	return function(t)
		D.clock(0, 300, D.pend(t))
		servantPose(s, t, {hy = 20, hp = -4})
		D.face(s, t > 0.4 and "shock" or "fear")
		local cp, eye = eyeCam(s, 3.4, 0.3)
		D.camPath({p = {{0, cp}, {1.6, cp + (eye - cp) * 0.4}}, l = {{0, eye}, {1.6, eye}}, f = {{0, 30}, {1.6, 24}}}, t, 0.05, D.inn)
	end
end
end
