-- install SetKit -> ServerStorage  (run with execute_luau, datamodel Edit)
local par = game:GetService('ServerStorage')
local m = par:FindFirstChild('SetKit') or Instance.new('ModuleScript')
m.Name = 'SetKit'
m.Source = [==[--[[ Roblox_Harness SetKit (Edit mode). ModuleScript in ServerStorage as "SetKit".
Fast, clean building blocks for locations. Every builder returns a Model under workspace.<setName>.
Keep each location far from the others (>= 300 studs apart) so they never show in each other's backgrounds,
and give every location a short name: the Director can hide all others with D.only({"Street"}).

  local S = require(game.ServerStorage.SetKit)
  local set = S.set("Street", Vector3.new(600, 0, -600))      -- origin of this location
  S.floor(set, Vector3.new(0, 0, 0), Vector3.new(80, 1, 80), S.C(70, 70, 75), Enum.Material.Cobblestone)
  S.room(set, Vector3.new(0, 0, 0), Vector3.new(28, 14, 30), {wall = S.C(40, 40, 120), floor = S.C(30, 30, 30), floorMat = Enum.Material.Marble,
         ceiling = true, doors = {{side = "W", width = 6, height = 9}}, windows = {{side = "N", width = 8, height = 6, y = 5, glow = S.C(80, 140, 255)}}})
  S.lamp(set, Vector3.new(14, 0, 32), S.C(255, 190, 120))
  S.house(set, Vector3.new(-20, 0, 20), Vector3.new(16, 10, 12), S.C(150, 150, 140))
All positions are relative to the set's origin. Parts named *Flame / *Fire get real light + flicker from D.lightFlames.
]]
local S = {}
local C = Color3.fromRGB
S.C = C

function S.set(name, origin)
	local m = workspace:FindFirstChild(name)
	if not m then m = Instance.new("Model"); m.Name = name; m.Parent = workspace end
	m:SetAttribute("Origin", origin or Vector3.zero)
	return m
end
local function O(set) return set:GetAttribute("Origin") or Vector3.zero end

function S.part(set, name, size, cf, col, mat, opts)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.Size = size
	p.CFrame = CFrame.new(O(set)) * cf
	p.Color = col or C(160, 160, 160); p.Material = mat or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if opts then for k, v in pairs(opts) do p[k] = v end end
	p.Parent = set
	return p
end

function S.floor(set, pos, size, col, mat)
	return S.part(set, "Floor", size, CFrame.new(pos - Vector3.new(0, size.Y / 2, 0)), col, mat)
end

-- box room with optional ceiling, door gaps and glowing windows; sides N(-z) S(+z) E(+x) W(-x)
function S.room(set, pos, size, o)
	o = o or {}
	local m = Instance.new("Model"); m.Name = o.name or "Room"; m.Parent = set
	local function P(n, sz, cf, col, mat, op)
		local p = S.part(set, n, sz, cf, col, mat, op); p.Parent = m; return p
	end
	local W, Hh, L = size.X, size.Y, size.Z
	local t = o.thick or 1
	P("Floor", Vector3.new(W, 1, L), CFrame.new(pos + Vector3.new(0, -0.5, 0)), o.floor or C(40, 40, 40), o.floorMat or Enum.Material.Marble)
	if o.ceiling ~= false then P("Ceiling", Vector3.new(W, 1, L), CFrame.new(pos + Vector3.new(0, Hh + 0.5, 0)), o.ceil or C(50, 35, 25), Enum.Material.Wood) end
	local doors, wins = {}, {}
	for _, d in ipairs(o.doors or {}) do doors[d.side] = d end
	for _, w in ipairs(o.windows or {}) do wins[w.side] = w end
	local sides = {
		N = {c = Vector3.new(0, 0, -L / 2), len = W, axis = "x"}, S = {c = Vector3.new(0, 0, L / 2), len = W, axis = "x"},
		E = {c = Vector3.new(W / 2, 0, 0), len = L, axis = "z"}, Wst = {c = Vector3.new(-W / 2, 0, 0), len = L, axis = "z"},
	}
	sides.W = sides.Wst; sides.Wst = nil
	for name, sd in pairs(sides) do
		local function seg(a, b, y0, y1)   -- wall piece from a..b along the side, heights y0..y1
			if b - a < 0.05 or y1 - y0 < 0.05 then return end
			local mid = (a + b) / 2
			local off = sd.axis == "x" and Vector3.new(mid, 0, 0) or Vector3.new(0, 0, mid)
			local sz = sd.axis == "x" and Vector3.new(b - a, y1 - y0, t) or Vector3.new(t, y1 - y0, b - a)
			P("Wall" .. name, sz, CFrame.new(pos + sd.c + off + Vector3.new(0, (y0 + y1) / 2, 0)), o.wall or C(120, 110, 100), o.wallMat or Enum.Material.Plaster)
		end
		local d, w = doors[name], wins[name]
		local half = sd.len / 2
		if d then
			local dc, dw, dh = d.at or 0, d.width or 6, d.height or 9
			seg(-half, dc - dw / 2, 0, Hh); seg(dc + dw / 2, half, 0, Hh); seg(dc - dw / 2, dc + dw / 2, dh, Hh)
		elseif w then
			local wc, ww, wh, wy = w.at or 0, w.width or 6, w.height or 5, w.y or 4
			seg(-half, wc - ww / 2, 0, Hh); seg(wc + ww / 2, half, 0, Hh)
			seg(wc - ww / 2, wc + ww / 2, 0, wy); seg(wc - ww / 2, wc + ww / 2, wy + wh, Hh)
			local off = sd.axis == "x" and Vector3.new(wc, 0, 0) or Vector3.new(0, 0, wc)
			local sz = sd.axis == "x" and Vector3.new(ww, wh, 0.3) or Vector3.new(0.3, wh, ww)
			P("Window" .. name, sz, CFrame.new(pos + sd.c + off + Vector3.new(0, wy + wh / 2, 0)), w.glow or C(255, 230, 180), Enum.Material.Neon,
				{Transparency = w.glass and 0.3 or 0})
		else
			seg(-half, half, 0, Hh)
		end
	end
	return m
end

function S.lamp(set, pos, col, height)
	local h = height or 10
	S.part(set, "LampPost", Vector3.new(0.4, h, 0.4), CFrame.new(pos + Vector3.new(0, h / 2, 0)), C(25, 25, 25), Enum.Material.Metal)
	local f = S.part(set, "LampFlame", Vector3.new(0.6, 0.8, 0.6), CFrame.new(pos + Vector3.new(0, h + 0.4, 0)), col or C(255, 190, 120), Enum.Material.Neon)
	return f
end

function S.torch(set, pos, col)
	S.part(set, "TorchStick", Vector3.new(0.25, 1.6, 0.25), CFrame.new(pos), C(60, 40, 25), Enum.Material.Wood)
	return S.part(set, "TorchFlame", Vector3.new(0.4, 0.5, 0.4), CFrame.new(pos + Vector3.new(0, 1, 0)), col or C(255, 150, 60), Enum.Material.Neon)
end

function S.house(set, pos, size, col, roofCol)
	local m = Instance.new("Model"); m.Name = "House"; m.Parent = set
	local b = S.part(set, "HouseBody", size, CFrame.new(pos + Vector3.new(0, size.Y / 2, 0)), col or C(150, 145, 135), Enum.Material.Plaster); b.Parent = m
	local r = S.part(set, "HouseRoof", Vector3.new(size.X + 1, 1, size.Z + 1), CFrame.new(pos + Vector3.new(0, size.Y + 0.5, 0)), roofCol or C(60, 50, 50), Enum.Material.Slate); r.Parent = m
	local w = S.part(set, "HouseWindowFlame", Vector3.new(2, 2, 0.2), CFrame.new(pos + Vector3.new(0, size.Y * 0.6, size.Z / 2 + 0.05)), C(255, 220, 120), Enum.Material.Neon); w.Parent = m
	local d = S.part(set, "HouseDoor", Vector3.new(3, 6, 0.2), CFrame.new(pos + Vector3.new(size.X * 0.25, 3, size.Z / 2 + 0.05)), C(70, 45, 30), Enum.Material.Wood); d.Parent = m
	return m
end

function S.fence(set, a, b, col)
	local m = Instance.new("Model"); m.Name = "Fence"; m.Parent = set
	local dir = b - a
	local n = math.floor(dir.Magnitude / 1.5)
	for i = 0, n do
		local p = a + dir * (i / math.max(1, n))
		S.part(set, "Picket", Vector3.new(0.3, 3, 0.3), CFrame.new(p + Vector3.new(0, 1.5, 0)), col or C(90, 75, 60), Enum.Material.Wood).Parent = m
	end
	local mid = (a + b) / 2
	local rail = S.part(set, "Rail", Vector3.new(0.2, 0.3, dir.Magnitude), CFrame.lookAt(mid + Vector3.new(0, 2.3, 0), b + Vector3.new(0, 2.3, 0)), col or C(90, 75, 60), Enum.Material.Wood)
	rail.Parent = m
	return m
end

function S.tree(set, pos, h)
	h = h or 12
	S.part(set, "Trunk", Vector3.new(0.8, h, 0.8), CFrame.new(pos + Vector3.new(0, h / 2, 0)), C(50, 38, 30), Enum.Material.Wood)
	for i = 1, 4 do
		local a = i * 1.7
		S.part(set, "Branch", Vector3.new(0.3, h * 0.35, 0.3), CFrame.new(pos + Vector3.new(0, h * 0.75, 0)) * CFrame.Angles(math.cos(a) * 0.9, 0, math.sin(a) * 0.9) * CFrame.new(0, h * 0.17, 0), C(50, 38, 30), Enum.Material.Wood)
	end
end

-- chandelier / candle cluster: parts named CandleFlame get light from D.lightFlames
function S.chandelier(set, pos, n, r)
	n, r = n or 6, r or 1.6
	S.part(set, "ChandelierHub", Vector3.new(0.5, 0.5, 0.5), CFrame.new(pos), C(180, 140, 60), Enum.Material.Metal)
	for i = 1, n do
		local a = i / n * math.pi * 2
		S.part(set, "CandleFlame", Vector3.new(0.2, 0.3, 0.2), CFrame.new(pos + Vector3.new(math.cos(a) * r, -0.4, math.sin(a) * r)), C(255, 200, 110), Enum.Material.Neon)
	end
end

return S
]==]
m.Parent = par
return 'SetKit installed: ' .. #m.Source .. ' chars'
