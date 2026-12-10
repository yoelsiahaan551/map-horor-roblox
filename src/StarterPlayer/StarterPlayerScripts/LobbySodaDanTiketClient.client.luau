local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local pemain = Players.LocalPlayer
local progresMinum = {} -- [character] = 0..1
local progresLempar = {} -- [character] = 0..1

local function ambilBase(inst, prop, attr)
	local b = inst:GetAttribute(attr)
	if typeof(b) ~= "CFrame" then
		b = inst[prop]
		inst:SetAttribute(attr, b)
	end
	return b
end

local function terapkanAnimasiMinum(kar, alpha, alphaLempar)
	alphaLempar = alphaLempar or 0
	local ut = kar:FindFirstChild("UpperTorso")
	local rua = kar:FindFirstChild("RightUpperArm")
	local rla = kar:FindFirstChild("RightLowerArm")
	local head = kar:FindFirstChild("Head")
	local rSh = rua and rua:FindFirstChild("RightShoulder")
	local rEl = rla and rla:FindFirstChild("RightElbow")
	local neck = (head and head:FindFirstChild("Neck")) or (ut and ut:FindFirstChild("Neck"))

	-- Target pose R15 (absolut terhadap UpperTorso, membatalkan ToolNoneAnim +79° lewat Transform:Inverse()):
	-- Minum: lengan naik 64° lalu putar ke dalam 68° + tekuk siku 84° -> kaleng tepat di depan mulut!
	local rotHead = CFrame.Angles(math.rad(14 * alpha), 0, 0)
	local targetShMinum = CFrame.Angles(math.rad(76), 0, 0) * CFrame.Angles(0, math.rad(68), 0)
	local targetElMinum = CFrame.Angles(math.rad(90), 0, 0)
	local targetShLempar = CFrame.Angles(math.rad(102), 0, 0) * CFrame.Angles(0, math.rad(12), 0)
	local targetElLempar = CFrame.Angles(math.rad(18), 0, 0)

	local rShAtt = ut and ut:FindFirstChild("RightShoulderRigAttachment")
	local rElAtt = rua and rua:FindFirstChild("RightElbowRigAttachment")
	local neckAtt = ut and ut:FindFirstChild("NeckRigAttachment")
	local aktifAnim = (alpha > 0.01) or (alphaLempar > 0.01)

	local function hitungTarget(baseCF, transformCF, rotMinum, rotLempar)
		local invT = transformCF:Inverse()
		local cf = baseCF
		if alpha > 0.005 then
			local dst = baseCF * rotMinum * invT
			cf = cf:Lerp(dst, math.clamp(alpha, 0, 1))
		end
		if alphaLempar > 0.005 then
			local dstL = baseCF * rotLempar * invT
			cf = cf:Lerp(dstL, math.clamp(alphaLempar, 0, 1))
		end
		return cf
	end

	if rSh and rSh:IsA("AnimationConstraint") and rShAtt and rShAtt:IsA("Attachment") then
		local base = ambilBase(rShAtt, "CFrame", "BaseCFMinum")
		rShAtt.CFrame = aktifAnim and hitungTarget(base, rSh.Transform, targetShMinum, targetShLempar) or base
	elseif rSh and rSh:IsA("Motor6D") then
		local base = ambilBase(rSh, "C0", "BaseC0Minum")
		rSh.C0 = aktifAnim and hitungTarget(base, rSh.Transform, targetShMinum, targetShLempar) or base
	end

	if rEl and rEl:IsA("AnimationConstraint") and rElAtt and rElAtt:IsA("Attachment") then
		local base = ambilBase(rElAtt, "CFrame", "BaseCFMinum")
		rElAtt.CFrame = aktifAnim and hitungTarget(base, rEl.Transform, targetElMinum, targetElLempar) or base
	elseif rEl and rEl:IsA("Motor6D") then
		local base = ambilBase(rEl, "C0", "BaseC0Minum")
		rEl.C0 = aktifAnim and hitungTarget(base, rEl.Transform, targetElMinum, targetElLempar) or base
	end

	if neckAtt and neckAtt:IsA("Attachment") then
		neckAtt.CFrame = ambilBase(neckAtt, "CFrame", "BaseCFMinum") * rotHead
	elseif neck and neck:IsA("Motor6D") then
		neck.C0 = ambilBase(neck, "C0", "BaseC0Minum") * rotHead
	end

	-- Fallback R6
	local torso = kar:FindFirstChild("Torso")
	if torso then
		local rs6 = torso:FindFirstChild("Right Shoulder")
		if rs6 and rs6:IsA("Motor6D") then
			local base = ambilBase(rs6, "C0", "BaseC0Minum")
			if aktifAnim then
				rs6.CurrentAngle = 0
				rs6.DesiredAngle = 0
				rs6.MaxVelocity = 0
				local offMulut = CFrame.new(-0.18 * alpha, 0.06 * alpha, -0.14 * alpha)
				local yaw6 = math.rad(44 * alpha + 10 * alphaLempar)
				local pitch6 = math.rad(86 * alpha + 94 * alphaLempar)
				rs6.C0 = base * offMulut * CFrame.Angles(0, yaw6, 0) * CFrame.Angles(0, 0, pitch6) * rs6.Transform:Inverse()
			else
				rs6.MaxVelocity = 0.15
				rs6.C0 = base
			end
		end
		local neck6 = torso:FindFirstChild("Neck")
		if neck6 and neck6:IsA("Motor6D") then
			neck6.C0 = ambilBase(neck6, "C0", "BaseC0Minum") * CFrame.Angles(math.rad(14 * alpha), 0, 0)
		end
	end
end

RunService.Stepped:Connect(function(_, dt)
	for _, plr in ipairs(Players:GetPlayers()) do
		local kar = plr.Character
		if kar and kar.Parent then
			local aktif = kar:GetAttribute("SedangMinumSoda") == true
			local lempar = kar:GetAttribute("SedangLemparSoda") == true
			local cur = progresMinum[kar] or 0
			local curL = progresLempar[kar] or 0
			local tgt = aktif and 1 or 0
			local tgtL = lempar and 1 or 0
			if aktif or lempar or cur > 0.005 or curL > 0.005 then
				cur = cur + (tgt - cur) * math.min(1, dt * 11)
				curL = curL + (tgtL - curL) * math.min(1, dt * 18)
				if not aktif and cur <= 0.005 then cur = 0 end
				if not lempar and curL <= 0.005 then curL = 0 end
				progresMinum[kar] = cur
				progresLempar[kar] = curL
				terapkanAnimasiMinum(kar, cur, curL)
			end
		end
	end
end)

