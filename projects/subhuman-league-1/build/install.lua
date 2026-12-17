-- run in Edit: reinstall Director + shot modules from the local http server (python -m http.server 8766 at harness root)
local H = game:GetService("HttpService")
local function get(p) return H:GetAsync("http://127.0.0.1:8766/" .. p .. "?" .. os.clock()) end
local function inst(name, parent, path) local m = parent:FindFirstChild(name) or Instance.new("ModuleScript"); m.Name = name; m.Source = get(path); m.Parent = parent; return #m.Source end
local rs = game.ReplicatedStorage
local f = rs:FindFirstChild("Shots") or Instance.new("Folder"); f.Name = "Shots"; f.Parent = rs
return inst("Dir", rs, "roblox/core/Director.lua") .. " " .. inst("A_heist", f, "projects/subhuman-league-1/shots/A_heist.lua")
