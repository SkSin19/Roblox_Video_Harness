local R = {}
local HEAD_SET = {Head = true}
local ARM = {R = {"RightUpperArm", "RightLowerArm", "RightHand"}, L = {"LeftUpperArm", "LeftLowerArm", "LeftHand"}}
local LEG = {R = {"RightUpperLeg", "RightLowerLeg", "RightFoot"}, L = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"}}

local function parts(m)
	local list = {}
	for _, d in ipairs(m:GetDescendants()) do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then table.insert(list, d) end
	end
	return list
end

local function attPos(part, attName)
	local a = part:FindFirstChild(attName)
	return a and a.CFrame or CFrame.new()
end

-- record the rest pose (call once, at scale 1, unposed)
function R.capture(m)
	local hrp = m.HumanoidRootPart
	m.PrimaryPart = hrp
	local minY = math.huge
	for _, p in ipairs(parts(m)) do
		p.Anchored = true
		p:SetAttribute("Rest", hrp.CFrame:ToObjectSpace(p.CFrame))
		minY = math.min(minY, p.Position.Y - p.Size.Y / 2)
		local grp = "body"
		local forced = p:GetAttribute("Bone")   -- costume parts: "head", "armR1".."armL3", "legR1".., "body", "cape"
		if forced == "cape" then m:SetAttribute("PivCape", (hrp.CFrame:ToObjectSpace(p.CFrame * CFrame.new(0, p.Size.Y / 2, 0))).Position) end
		if p.Name == "Head" or (p.Parent and (p.Parent:IsA("Accessory") or p.Parent.Name == "Beanie")) then grp = "head" end
		for side, names in pairs(ARM) do for i, n in ipairs(names) do if p.Name == n then grp = "arm" .. side .. i end end end
		for side, names in pairs(LEG) do for i, n in ipairs(names) do if p.Name == n then grp = "leg" .. side .. i end end end
		if forced then grp = forced end
		p:SetAttribute("Grp", grp)
	end
	m:SetAttribute("FootY", hrp.Position.Y - minY)
	local ut, lt = m.UpperTorso, m.LowerTorso
	local function rel(part, att) return (hrp.CFrame:ToObjectSpace(part.CFrame * attPos(part, att))).Position end
	m:SetAttribute("PivShoulderR", rel(ut, "RightShoulderRigAttachment"))
	m:SetAttribute("PivShoulderL", rel(ut, "LeftShoulderRigAttachment"))
	m:SetAttribute("PivElbowR", rel(m.RightUpperArm, "RightElbowRigAttachment"))
	m:SetAttribute("PivElbowL", rel(m.LeftUpperArm, "LeftElbowRigAttachment"))
	m:SetAttribute("PivHipR", rel(lt, "RightHipRigAttachment"))
	m:SetAttribute("PivHipL", rel(lt, "LeftHipRigAttachment"))
	m:SetAttribute("PivKneeR", rel(m.RightUpperLeg, "RightKneeRigAttachment"))
	m:SetAttribute("PivKneeL", rel(m.LeftUpperLeg, "LeftKneeRigAttachment"))
	m:SetAttribute("PivNeck", rel(ut, "NeckRigAttachment"))
	m:SetAttribute("PivWaist", rel(lt, "WaistRigAttachment"))
end

local function around(p, rot) return CFrame.new(p) * rot * CFrame.new(-p) end
local rad = math.rad

-- pose = {ra={fwd, out, elbow}, la=..., rl={fwd, knee}, ll=..., head={yaw, pitch, roll}, lean=deg, turn=deg}
function R.pose(m, pose)
	pose = pose or {}
	local hrp = m.HumanoidRootPart
	local s = m:GetScale()
	local rc = hrp.CFrame
	local function piv(n) return m:GetAttribute(n) end
	local waist = around(piv("PivWaist"), CFrame.Angles(rad(-(pose.lean or 0)), rad(pose.turn or 0), 0))
	local h = pose.head or {}
	local neck = around(piv("PivNeck"), CFrame.Angles(rad(h[2] or 0), rad(h[1] or 0), rad(h[3] or 0)))
	local T = {}
	for _, side in ipairs({"R", "L"}) do
		local sx = side == "R" and 1 or -1
		local a = pose[side == "R" and "ra" or "la"] or {}
		local sh = around(piv("PivShoulder" .. side), CFrame.Angles(rad(a[1] or 0), 0, rad((a[2] or 0) * sx)))
		local el = around(piv("PivElbow" .. side), CFrame.Angles(rad(a[3] or 0), 0, 0))
		T["arm" .. side .. 1] = waist * sh
		T["arm" .. side .. 2] = waist * sh * el
		T["arm" .. side .. 3] = waist * sh * el
		local l = pose[side == "R" and "rl" or "ll"] or {}
		local hip = around(piv("PivHip" .. side), CFrame.Angles(rad(l[1] or 0), 0, rad((l[3] or 0) * sx)))
		local kn = around(piv("PivKnee" .. side), CFrame.Angles(rad(-(l[2] or 0)), 0, 0))
		T["leg" .. side .. 1] = hip
		T["leg" .. side .. 2] = hip * kn
		T["leg" .. side .. 3] = hip * kn
	end
	T.head = waist * neck
	if piv("PivCape") then   -- pose.cape = swing back (deg), pose.capeSide = sideways flap (deg)
		T.cape = waist * around(piv("PivCape"), CFrame.Angles(rad(-(pose.cape or 0)), 0, rad(pose.capeSide or 0)))
	end
	for _, p in ipairs(parts(m)) do
		local rest = p:GetAttribute("Rest")
		if rest then
			local grp = p:GetAttribute("Grp")
			local t
			if grp == "body" then
				t = (p.Name == "LowerTorso") and CFrame.new() or waist
			else
				t = T[grp] or CFrame.new()
			end
			local cf = t * rest
			cf = cf - cf.Position + cf.Position * s
			p.CFrame = rc * cf
		end
	end
end

local FACES = {
	neutral = {},
	happy = {LeftLipCornerPuller = 0.7, RightLipCornerPuller = 0.7, LeftEyeUpperLidRaiser = 0.4, RightEyeUpperLidRaiser = 0.4},
	talk = {JawDrop = 0.4, LeftLipCornerPuller = 0.4, RightLipCornerPuller = 0.4, LeftEyeUpperLidRaiser = 0.4, RightEyeUpperLidRaiser = 0.4},
	shock = {JawDrop = 0.75, LeftEyeUpperLidRaiser = 1, RightEyeUpperLidRaiser = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftOuterBrowRaiser = 1, RightOuterBrowRaiser = 1},
	smug = {RightLipCornerPuller = 0.9, LeftEyeClosed = 0.45, RightEyeClosed = 0.45, LeftOuterBrowRaiser = 0.8},
	angry = {LeftBrowLowerer = 1, RightBrowLowerer = 1, JawDrop = 0.25, LeftLipStretcher = 0.6, RightLipStretcher = 0.6},
	sad = {LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftLipCornerDown = 0.8, RightLipCornerDown = 0.8},
	nervous = {LeftLipStretcher = 1, RightLipStretcher = 1, LeftInnerBrowRaiser = 1, RightInnerBrowRaiser = 1, LeftEyeUpperLidRaiser = 0.6, RightEyeUpperLidRaiser = 0.6},
	proud = {LeftLipCornerPuller = 1, RightLipCornerPuller = 1, LeftEyeClosed = 0.9, RightEyeClosed = 0.9, ChinRaiser = 0.5},
}
R.FACES = FACES
local ALL = {}
for _, f in pairs(FACES) do for k in pairs(f) do ALL[k] = true end end
function R.face(m, name)
	local fc = m.Head:FindFirstChildWhichIsA("FaceControls")
	if not fc then return end
	for k in pairs(ALL) do pcall(function() fc[k] = 0 end) end
	for k, v in pairs(FACES[name] or {}) do pcall(function() fc[k] = v end) end
end

-- place on ground at pos (y = ground height), facing yaw (180 = toward +Z camera)
function R.put(m, pos, yaw, scale, face, pose)
	m:ScaleTo(scale or 1)
	local s = m:GetScale()
	m.HumanoidRootPart.CFrame = CFrame.new(pos + Vector3.new(0, m:GetAttribute("FootY") * s, 0)) * CFrame.Angles(0, rad(yaw or 180), 0)
	R.pose(m, pose)
	if face then R.face(m, face) end
	return m
end
return R
