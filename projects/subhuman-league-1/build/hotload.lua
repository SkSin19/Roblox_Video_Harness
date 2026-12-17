-- run on the Client during Play: reload A_heist from the local http server without restarting Play
local H = game:GetService("HttpService")
local src = H:GetAsync("http://127.0.0.1:8766/projects/subhuman-league-1/shots/A_heist.lua?" .. os.clock())
local m = Instance.new("ModuleScript"); m.Name = "A_heist"; m.Source = src; m.Parent = game.ReplicatedStorage.Shots
game.ReplicatedStorage.Shots.A_heist:Destroy(); m.Parent = game.ReplicatedStorage.Shots
return "hot " .. #src
