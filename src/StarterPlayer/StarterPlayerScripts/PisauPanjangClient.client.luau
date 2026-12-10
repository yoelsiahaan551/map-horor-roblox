local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DEVELOPER_USER_ID = 4757974363
local pemain = Players.LocalPlayer
local folderRemotes = ReplicatedStorage:WaitForChild("HorrorRemotes")
local remotePukul = folderRemotes:WaitForChild("PukulPisauPanjang")

local terhubungTool = {}

local function pasangPantauPedang(tool)
	if pemain.UserId ~= DEVELOPER_USER_ID then return end
	if not tool or not tool:IsA("Tool") or tool.Name ~= "PisauPanjang" or terhubungTool[tool] then
		return
	end
	terhubungTool[tool] = true
	tool.Activated:Connect(function()
		local cam = workspace.CurrentCamera
		local kar = pemain.Character
		local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
		local arah = (cam and cam.CFrame.LookVector) or (hrp and hrp.CFrame.LookVector) or Vector3.new(0, 0, -1)
		remotePukul:FireServer(arah)
	end)
end

if pemain.UserId == DEVELOPER_USER_ID then
	local bp = pemain:WaitForChild("Backpack", 10)
	if bp then
		for _, ch in ipairs(bp:GetChildren()) do
			pasangPantauPedang(ch)
		end
		bp.ChildAdded:Connect(pasangPantauPedang)
	end
	local function pantauKar(kar)
		if not kar then return end
		for _, ch in ipairs(kar:GetChildren()) do
			pasangPantauPedang(ch)
		end
		kar.ChildAdded:Connect(pasangPantauPedang)
	end
	if pemain.Character then
		pantauKar(pemain.Character)
	end
	pemain.CharacterAdded:Connect(pantauKar)
end

remotePukul.OnClientEvent:Connect(function(aksi, data)
	if aksi ~= "terpental" or type(data) ~= "table" then
		return
	end
	local kar = pemain.Character
	local hum = kar and kar:FindFirstChildOfClass("Humanoid")
	local hrp = kar and kar:FindFirstChild("HumanoidRootPart")
	if not (kar and hum and hum.Health > 0 and hrp) then
		return
	end

	local arah = data.arah
	if typeof(arah) ~= "Vector3" or arah.Magnitude < 0.05 then
		return
	end
	local arahDatar = Vector3.new(arah.X, 0, arah.Z)
	if arahDatar.Magnitude < 0.05 then return end
	arahDatar = arahDatar.Unit

	local kecepatan = tonumber(data.kecepatan) or 47
	local durasi = tonumber(data.durasi) or 0.22

	local att = hrp:FindFirstChild("_AttDorongPisauClient")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "_AttDorongPisauClient"
		att.Parent = hrp
	end
	local oldLv = hrp:FindFirstChild("_DorongPisauClientLV")
	if oldLv then oldLv:Destroy() end

	local lv = Instance.new("LinearVelocity")
	lv.Name = "_DorongPisauClientLV"
	lv.Attachment0 = att
	lv.RelativeTo = Enum.ActuatorRelativeTo.World
	lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
	lv.MaxForce = 35000
	lv.VectorVelocity = arahDatar * kecepatan + Vector3.new(0, 12, 0)
	lv.Parent = hrp

	task.delay(durasi, function()
		if lv and lv.Parent then lv:Destroy() end
		if att and att.Parent then att:Destroy() end
	end)
end)