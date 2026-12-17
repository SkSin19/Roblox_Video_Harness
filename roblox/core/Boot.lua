--[[ Roblox_Harness Boot (run with execute_luau, datamodel "Client", right after start_stop_play(true)).
Loads the Director and every shot module in ReplicatedStorage.Shots (or legacy ShotsA/B/C) into _G.D.
Helpers:
  _G.reload()                         re-require all shot modules (after a patch) into the same D
  _G.patch(moduleName, {{old,new}})   plain-text patch of the CLIENT copy + logged in _G.PATCHES
                                      (client copies vanish on stop: replay _G.PATCHES into Edit, see guidebook 08)
  _G.go(list)                         run shots {{id, seconds}, ...}; returns "ok <secs>" or the error
]]
local RS = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local D = require(RS:WaitForChild("Dir"):Clone())
_G.D = D
_G.PATCHES = _G.PATCHES or {}
local function shotModules()
	local list = {}
	local f = RS:FindFirstChild("Shots")
	if f then for _, m in ipairs(f:GetChildren()) do if m:IsA("ModuleScript") then table.insert(list, m) end end end
	for _, n in ipairs({"ShotsA", "ShotsB", "ShotsC"}) do local m = RS:FindFirstChild(n); if m then table.insert(list, m) end end
	table.sort(list, function(a, b) return a.Name < b.Name end)
	return list
end
function _G.reload()
	D.showAll()
	local loaded = {}
	for _, m in ipairs(shotModules()) do
		local ok, err = pcall(function() require(m:Clone())(D) end)
		table.insert(loaded, m.Name .. (ok and "" or (" ERROR " .. tostring(err))))
	end
	return table.concat(loaded, ", ")
end
function _G.patch(modName, pairsList)
	local m = RS:FindFirstChild(modName, true)
	assert(m, "no module " .. modName)
	local s = m.Source
	for _, p in ipairs(pairsList) do
		local a, b = s:find(p[1], 1, true)
		assert(a, "patch text not found in " .. modName .. ": " .. p[1]:sub(1, 60))
		s = s:sub(1, a - 1) .. p[2] .. s:sub(b + 1)
		table.insert(_G.PATCHES, {modName, p[1], p[2]})
	end
	m.Source = s
	return "patched"
end
function _G.patchesJSON() return HttpService:JSONEncode(_G.PATCHES) end
function _G.go(list, maxWait)
	D.err = nil; D.done = false
	task.spawn(function()
		local ok, e = pcall(D.run, list)
		if not ok then D.err = e; D.done = true end
	end)
	local t = 0
	while not D.done and t < (maxWait or 29) do task.wait(0.25); t += 0.25 end
	return (D.err and ("ERROR " .. tostring(D.err)) or "ok") .. " " .. t
end
local shots = _G.reload()
local n = 0
for _ in pairs(D.shots) do n += 1 end
return "Director ready: " .. n .. " shots from " .. shots
