--[[ Roblox_Harness SFX recorder (run with execute_luau, datamodel Client, during Play, while video_capture is recording).
Plays Creator Store audio one after another with 1 s silent gaps so tools/sfx_cut.py can cut them apart.
Keep one recording under ~25 s (video_capture stops at 30 s). Order of LIST = order of names given to sfx_cut.py.
Search sounds first: search_asset(query, assetType "Audio", scope "creator_store"); prefer "ProSoundEffects" items.
]]
local LIST = {
	-- {assetId, secondsToKeep, startAt}
	{9116632786, 2.4, 0},   -- Metal Gate Slam 2 (SFX)
	{9113480915, 1.5, 0},   -- Body Fall Thud 2 (SFX)
}
local f = game.SoundService:FindFirstChild("HarnessSFX") or Instance.new("Folder")
f.Name = "HarnessSFX"; f.Parent = game.SoundService
local sounds = {}
for i, it in ipairs(LIST) do
	local s = Instance.new("Sound"); s.SoundId = "rbxassetid://" .. it[1]; s.Volume = 1; s.Parent = f
	sounds[i] = s
end
local t = 0
while t < 6 do local all = true; for _, s in ipairs(sounds) do if not s.IsLoaded then all = false end end; if all then break end; task.wait(0.2); t += 0.2 end
task.wait(0.8)
local out = {}
for i, it in ipairs(LIST) do
	local s = sounds[i]
	s.TimePosition = it[3] or 0; s:Play(); task.wait(math.min(it[2], s.TimeLength - (it[3] or 0))); s:Stop()
	table.insert(out, it[1] .. ":" .. string.format("%.1f", s.TimeLength))
	task.wait(1.0)
end
return table.concat(out, " ")
