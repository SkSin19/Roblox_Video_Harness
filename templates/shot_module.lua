-- projects/<slug>/shots/A_<name>.lua: one module per location or sequence. See guidebooks/06_Animation_and_Camera.md
return function(D)
local sh, C = D.shots, D.C
local O = Vector3.new(0, 0, 0)          -- this location's origin (notes/world.md)

-- S01: <what the viewer sees, in one sentence>
sh.S01 = function(k)
	D.only({"SetName"})
	D.look("horror")
	local a = D.cast("Hero")
	D.face(a, "nervous")
	return function(t, dt)
		local pose = D.idle(t, 1)
		D.put(a, O + Vector3.new(0, 0.5, 0), 0, pose)
		D.camPath({p = {{0, O + Vector3.new(0, 3.4, 9)}, {k.dur, O + Vector3.new(0, 3.2, 7)}},
		           l = {{0, O + Vector3.new(0, 3.2, 0)}, {k.dur, O + Vector3.new(0, 3.2, 0)}},
		           f = {{0, 42}, {k.dur, 36}}}, t, 0.15)
	end
end
end
