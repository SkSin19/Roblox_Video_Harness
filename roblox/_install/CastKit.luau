-- install CastKit -> ServerStorage  (run with execute_luau, datamodel Edit)
local par = game:GetService('ServerStorage')
local m = par:FindFirstChild('CastKit') or Instance.new('ModuleScript')
m.Name = 'CastKit'
m.Source = [==[--[[ Roblox_Harness CastKit (Edit mode). ModuleScript in ServerStorage as "CastKit", next to "Rig".
Makes original blocky R15 characters with expressive (FaceControls) heads, ready for the Director.

  local K = require(game.ServerStorage.CastKit)
  K.make("Herbert", {
      skin = Color3.fromRGB(234, 184, 146),
      shirt = Color3.fromRGB(240, 240, 235), pants = Color3.fromRGB(60, 55, 50),   -- plain colours, or
      shirtId = 1234567, pantsId = 7654321,          -- uploaded Shirt/Pants template image ids (tools/clothes.py)
      accessories = {12345, 67890},                    -- catalog accessory ids (hair, hats, beards): free items only
      scale = 1, extra = false,                        -- extra=true -> used as crowd source by D.getExtra
  }, "Cast")

Rules: original characters only (no copyrighted or trademarked looks). Pick free catalog accessories.
After building or changing any character, call K.finish(model) (it runs Rig.capture at scale 1).
]]
local K = {}
local Players = game:GetService("Players")
local InsertService = game:GetService("InsertService")
local rigMod = script.Parent:FindFirstChild("Rig") or game:GetService("ReplicatedStorage"):FindFirstChild("Rig") or game:GetService("ServerStorage"):FindFirstChild("Rig")
assert(rigMod, "install Rig first (roblox/_install/Rig.luau)")
local R = require(rigMod)

local LIMBS = {"Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm",
	"RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"}

local function folder(name)
	local f = workspace:FindFirstChild(name)
	if not f then f = Instance.new("Folder"); f.Name = name; f.Parent = workspace end
	return f
end

function K.addAccessory(m, id)
	local ok, model = pcall(function() return InsertService:LoadAsset(id) end)
	if not ok or not model then warn("accessory " .. id .. " failed: " .. tostring(model)); return nil end
	local acc = model:FindFirstChildWhichIsA("Accessory", true)
	if acc then
		local hum = m:FindFirstChildOfClass("Humanoid")
		hum:AddAccessory(acc)
	end
	model:Destroy()
	return acc
end

function K.finish(m)
	m:ScaleTo(1)
	local hrp = m.HumanoidRootPart
	hrp.Anchored = true
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") then d.Anchored = true; d.CanCollide = false end
	end
	R.capture(m)
	return m
end

function K.make(name, spec, parentName)
	spec = spec or {}
	local desc = Instance.new("HumanoidDescription")
	local skin = spec.skin or Color3.fromRGB(234, 184, 146)
	desc.HeadColor, desc.LeftArmColor, desc.RightArmColor = skin, skin, skin
	desc.TorsoColor = spec.shirt or skin
	desc.LeftLegColor = spec.pants or Color3.fromRGB(50, 50, 60)
	desc.RightLegColor = desc.LeftLegColor
	if spec.shirtId then desc.Shirt = spec.shirtId end
	if spec.pantsId then desc.Pants = spec.pantsId end
	local m = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	m.Name = name
	-- plain colour clothes when no templates are given
	local bc = m:FindFirstChildOfClass("BodyColors")
	if bc then
		bc.HeadColor3, bc.LeftArmColor3, bc.RightArmColor3 = skin, spec.shirt or skin, spec.shirt or skin
		if spec.bareArms then bc.LeftArmColor3, bc.RightArmColor3 = skin, skin end
		bc.TorsoColor3 = spec.shirt or skin
		bc.LeftLegColor3, bc.RightLegColor3 = desc.LeftLegColor, desc.RightLegColor
	end
	for _, id in ipairs(spec.accessories or {}) do K.addAccessory(m, id) end
	local hum = m:FindFirstChildOfClass("Humanoid")
	if hum then hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None end
	m:PivotTo(CFrame.new(spec.at or Vector3.new(0, 3, 0)))
	m.Parent = folder(parentName or "Cast")
	if spec.extra then m:SetAttribute("Extra", true) end
	K.finish(m)
	if spec.scale and spec.scale ~= 1 then m:SetAttribute("DefaultScale", spec.scale) end
	return m
end

-- quick variety: n crowd members from palettes (all tagged Extra)
function K.crowd(prefix, n, palettes, parentName, accessoryPool)
	local rng = Random.new(7)
	local list = {}
	for i = 1, n do
		local p = palettes[(i - 1) % #palettes + 1]
		local acc = {}
		if accessoryPool and #accessoryPool > 0 then table.insert(acc, accessoryPool[rng:NextInteger(1, #accessoryPool)]) end
		list[i] = K.make(prefix .. i, {skin = p.skin, shirt = p.shirt, pants = p.pants, accessories = acc, extra = true,
			at = Vector3.new(i * 6, 3, 300)}, parentName)
	end
	return list
end

K.LIMBS = LIMBS
return K
]==]
m.Parent = par
return 'CastKit installed: ' .. #m.Source .. ' chars'
